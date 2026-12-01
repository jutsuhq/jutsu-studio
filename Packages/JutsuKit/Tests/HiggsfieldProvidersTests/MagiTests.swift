import Foundation
import HiggsfieldAPI
import HiggsfieldMCP
import HiggsfieldTestSupport
import JutsuCore
import Testing

@testable import HiggsfieldProviders

extension Network {
    /// MAGI-2 on the account only: `magi_2` against its `models_explore get` in the catalog snapshot of 2026-12-01.
    /// Higgsfield's REST catalog has no MAGI model.
    @Suite struct Magi {
        static func magi() throws -> VideoModel { try #require(VideoModel(rawValue: "magi2")) }

        static func clip(
            images: Int = 0, prompt: String = "a fox in the snow", seconds: TimeInterval = 12,
            aspectRatio: AspectRatio? = .portrait
        ) throws -> JobSpec {
            JobSpec(
                mode: .motionTransfer, model: try magi(), source: nil,
                references: Array(repeating: LocalImage(fileURL: URL(fileURLWithPath: "/tmp/ref.png")), count: images),
                prompt: prompt, resolution: .p1080, length: seconds, aspectRatio: aspectRatio)
        }

        static func frames(_ count: Int, seconds: TimeInterval = 8) throws -> JobSpec {
            var spec = try clip(images: count, seconds: seconds)
            spec.referencesAreFrames = true
            return spec
        }

        static func onSource(seconds: TimeInterval = 8, images: Int = 1) throws -> JobSpec {
            JobSpec(
                mode: .motionTransfer, model: try magi(),
                source: SourceClip(
                    fileURL: URL(fileURLWithPath: "/tmp/in.mp4"), duration: 60,
                    pixelSize: PixelSize(width: 1280, height: 720), range: 0...seconds),
                references: Array(repeating: LocalImage(fileURL: URL(fileURLWithPath: "/tmp/ref.png")), count: images),
                prompt: "make it rain", resolution: .p1080)
        }

        @Test func itIsAnAccountOnly1080pModelWithAudio() throws {
            let model = try Self.magi()
            #expect(model.title == "MAGI-2" && model.family == "MAGI")
            #expect(model.modes == [.motionTransfer] && model.resolutions == [.p1080])
            #expect(model.fitted(.p720) == .p1080)
            #expect(model.makesClipsWithoutSource && model.declares(.frames) && model.declares(.generatedAudio))
            #expect(!model.runsWithAPIKey && AccountModel.runs(model))
            #expect(throws: ProviderError.self) {
                try APIModel(try Self.clip(), inputs: RemoteInputs(video: nil, images: []))
            }
        }

        /// No `mode`: a prompt alone and references in the nearest frame, frames as `start_image` and
        /// `end_image`, a source as `video_references` with no frame. Sound is made without a source; a source keeps
        /// its own by default.
        @Test func theAccountSendsEachJob() async throws {
            let (provider, stub) = Provider.provider(tools: Provider.fullSet) { _, _ in
                ["results": [["id": "job-1"]]]
            }
            let jobs: [(JobSpec, RemoteInputs)] = [
                (try Self.clip(seconds: 30), RemoteInputs(video: nil, images: [])),
                (try Self.clip(images: 1, aspectRatio: .cinema), RemoteInputs(video: nil, images: [Kling4.start])),
                (try Self.frames(2), RemoteInputs(video: nil, images: [Kling4.start, Kling4.end])),
                (try Self.onSource(seconds: 14), RemoteInputs(video: Kling4.video, images: [Kling4.start])),
            ]
            for (spec, inputs) in jobs {
                _ = try await provider.submit(spec, inputs: inputs, idempotencyKey: UUID())
            }
            let calls = Provider.calls(stub).filter { $0["name"] == "generate_video" }
            let params = calls.compactMap { $0["arguments"]?["params"]?.objectValue }
            #expect(params.count == jobs.count)
            for call in calls {
                let found = try CatalogSnapshot.violations(ofParams: call["arguments"]?["params"] ?? .null)
                #expect(found.isEmpty, "\(found)")
            }
            #expect(params.allSatisfy { $0["model"] == "magi_2" && $0["mode"] == nil && $0["resolution"] == "1080p" })
            #expect(params.map { $0["generate_audio"] } == [true, true, true, false])
            #expect(params.map { $0["duration"] } == [30, 12, 8, 14])
            #expect(params.map { $0["aspect_ratio"] } == ["9:16", "21:9", "9:16", nil])
            #expect(params[1]["medias"] == [["role": "image_references", "value": "image-1"]])
            #expect(
                params[2]["medias"] == [
                    ["role": "start_image", "value": "image-1"], ["role": "end_image", "value": "image-2"],
                ])
            #expect(
                params[3]["medias"] == [
                    ["role": "video_references", "value": "video-1"], ["role": "image_references", "value": "image-1"],
                ])
        }

        /// 4–30 s and up to ten images; a prompt always.
        @Test func validationKeepsToTheSchema() throws {
            #expect(Validation.check(try Self.clip(seconds: 30)).isEmpty)
            #expect(Validation.check(try Self.clip(seconds: 31)).contains(.durationTooLong(31)))
            #expect(Validation.check(try Self.clip(seconds: 3)).contains(.durationTooShort(3)))
            #expect(Validation.check(try Self.clip(images: 10)).isEmpty)
            #expect(Validation.check(try Self.clip(images: 11)).contains(.tooManyReferences(maximum: 10)))
            #expect(Validation.check(try Self.clip(prompt: "")) == [.promptRequired])
            #expect(Validation.check(try Self.frames(2)).isEmpty)
        }
    }
}
