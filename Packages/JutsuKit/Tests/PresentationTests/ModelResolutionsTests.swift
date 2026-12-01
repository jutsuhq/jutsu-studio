import Foundation
import JutsuCore
import Testing

@testable import Presentation

/// The resolution picker follows the selected model's resolutions (`models.json`), and a job on a model with no
/// published rate shows "Price unknown" instead of a number.
@Suite struct ModelResolutionsTests {
    static let wan27 = VideoModel(rawValue: "wan27Reference")
    static let wan30 = VideoModel(rawValue: "wan30Reference")
    static let cinema = VideoModel(rawValue: "cinemaStudio4")
    static let klingO3Edit = VideoModel(rawValue: "klingO3VideoEdit")

    static let apiKey: CreateContext = {
        var context = CreateFixture.apiKey
        context.capabilities = Capabilities(
            modes: Set(Mode.allCases), models: Set(VideoModel.allCases), resolutions: Set(Resolution.allCases),
            costUnit: .usd, maxConcurrency: nil)
        return context
    }()

    /// `apiKey` with the bundled pricing changed: no bundled tariff is unpriced any more, and the only range left
    /// (Kling O3 at 480p) is one the form never makes, since Kling's quality picks 720p or 1080p.
    static func apiKeyChanging(
        unpriced: Set<Pricing.TariffKey> = [], upperBounds: Set<Pricing.TariffKey> = []
    ) throws -> CreateContext {
        let bundled = try Pricing.bundled()
        var rates = bundled.rates
        for key in unpriced { rates[key.tariff]?[key.resolution] = nil }
        var context = apiKey
        context.pricing = try Pricing(
            rates: rates, unpriced: unpriced, upperBounds: bundled.upperBounds.union(upperBounds))
        return context
    }

    static let klingO3EditProTariff = Pricing.TariffKey("kling-video/o3/video-edit", .p1080)

    static func form(_ model: VideoModel?, resolution: Resolution) throws -> CreateForm {
        var form = CreateFixture.ready(resolution)
        form.model = try #require(model)
        form.prompt = "she spins"
        return form
    }

    /// Wan 2.7 offers 720p and 1080p; a form kept at 480p shows and makes 720p, and the form keeps its 480p for the
    /// models that have it.
    @Test func thePickerOffersTheModelsResolutions() throws {
        var form = try Self.form(Self.wan27, resolution: .p480)
        #expect(form.resolutionOptions == [.p720, .p1080])
        #expect(form.pickedResolution == .p720)
        #expect(form.makeSpecs(isDraft: false).map(\.resolution) == [.p720])
        #expect(form.resolution == .p480)

        form.pickedResolution = .p1080
        #expect(form.makeSpecs(isDraft: false).map(\.resolution) == [.p1080])
        form.model = .genjutsu
        #expect(form.resolutionOptions == Resolution.standard)
        #expect(form.pickedResolution == .p1080)
    }

    /// Gemini Omni Flash 1.2 renders at 360p, 720p, 1080p and 4K; with the source it takes 3–10 s, and Edit, whose
    /// output follows the clip, 3–15 s.
    @Test func geminiOffers360pTo4KAndAShorterWindowWithASource() throws {
        var form = try Self.form(VideoModel(rawValue: "geminiOmniFlash12"), resolution: .p1080)
        #expect(form.resolutionOptions == [.p360, .p720, .p1080, .k4])
        form.pickedResolution = .k4
        #expect(form.makeSpecs(isDraft: false).map(\.resolution) == [.k4])
        #expect(form.limits.duration == 3...10)
        form.mode = .edit
        #expect(form.limits.duration == 3...15)
    }

    /// Cinema Studio stops at 720p, so 1080p comes down to it.
    @Test func aResolutionAboveTheModelsComesDown() throws {
        let form = try Self.form(Self.cinema, resolution: .p1080)
        #expect(form.resolutionOptions == [.p480, .p720])
        #expect(form.makeSpecs(isDraft: false).map(\.resolution) == [.p720])
    }

    /// The models that render at 480p, 720p and 1080p keep the form's exactly as before.
    @Test func theOtherModelsKeepEveryResolution() {
        let own = [
            "kling40", "kling40Flash", "wan27Reference", "cinemaStudio4", "minimaxH3Reference", "minimaxH3MaxReference",
            "geminiOmniFlash12", "magi2",
        ]
        for model in VideoModel.allCases where !own.contains(model.rawValue) {
            #expect(model.resolutions == Resolution.standard, "\(model.rawValue)")
            for resolution in Resolution.standard { #expect(model.fitted(resolution) == resolution) }
        }
    }

    /// Wan 2.7 is priced per resolution; the list price follows the resolution the job is made at.
    @Test func wan27IsPricedAtItsOwnResolution() throws {
        try CostText.$locale.withValue(.enUS) {
            let form = try Self.form(Self.wan27, resolution: .p480)
            #expect(form.rateText(in: Self.apiKey) == "$0.075 / s")
            #expect(form.blocker(isDraft: false, in: Self.apiKey) == nil)
        }
    }

    /// With Kling O3 Edit's Pro rate listed as unpriced: the price reads as unknown, never as $0, and under a cap the
    /// submit asks first.
    @Test func anUnpricedModelSaysThePriceIsUnknown() throws {
        let context = try Self.apiKeyChanging(unpriced: [Self.klingO3EditProTariff])
        try CostText.$locale.withValue(.enUS) {
            let form = try Self.klingO3EditPro()
            let cost = context.cost(for: form.makeSpecs(isDraft: false))
            #expect(cost == .unknownUSD)
            #expect(form.rateText(in: context) == nil)
            #expect(form.priceText(isDraft: false, in: context) == PostOperationText.priceUnknown)
            let line = try #require(form.costLine(in: context))
            #expect(line.text == "15 s · Price unknown")
            #expect(line.detail == "Higgsfield quotes it once the files are uploaded · failed runs are free")

            var capped = context
            capped.cap = SpendCap(amount: 50, unit: .usd)
            guard case .confirm(_, let confirmation) = form.submitDecision(isDraft: false, in: capped) else {
                Issue.record("expected a confirmation")
                return
            }
            #expect(confirmation.title == "Price not known yet")
            #expect(form.submitDecision(isDraft: false, in: context) == .start(form.makeSpecs(isDraft: false)))
        }
    }

    /// One unknown price makes the whole sum unknown rather than the sum of the known part.
    @Test func aSumWithAnUnknownPartIsUnknown() throws {
        var known = try Self.form(Self.wan27, resolution: .p720).makeSpecs(isDraft: false)
        let unknown = try Self.klingO3EditPro().makeSpecs(isDraft: false)
        known += unknown
        #expect(try Self.apiKeyChanging(unpriced: [Self.klingO3EditProTariff]).cost(for: known) == .unknownUSD)
    }

    static func klingO3EditPro() throws -> CreateForm {
        var form = try Self.form(Self.klingO3Edit, resolution: .p1080)
        form.mode = .edit
        return form
    }

    /// Wan 3.0's list price per second (open.higgsfield.ai, 2026-11-14): with the source clip, its "with video
    /// reference" rate, $0.1493 a second at 720p.
    @Test func wan30HasItsPublishedRate() throws {
        try CostText.$locale.withValue(.enUS) {
            let form = try Self.form(Self.wan30, resolution: .p720)
            #expect(form.rateText(in: Self.apiKey) == "$0.149 / s")
            let line = try #require(form.costLine(in: Self.apiKey))
            #expect(line.text == "15 s = $2.24")
            #expect(line.detail == "Estimate · failed runs are free")
        }
    }

    /// MiniMax H3 renders at 2K only, at $0.13 a generated second (open.higgsfield.ai/pricing, 2026-10-15, before
    /// the 50% discount), whatever the form's resolution.
    @Test func miniMaxH3IsPricedAt2K() throws {
        try CostText.$locale.withValue(.enUS) {
            let form = try Self.form(VideoModel(rawValue: "minimaxH3Reference"), resolution: .p480)
            #expect(form.resolutionOptions == [.k2] && form.pickedResolution == .k2)
            #expect(form.makeSpecs(isDraft: false).map(\.resolution) == [.k2])
            #expect(form.rateText(in: Self.apiKey) == "$0.130 / s")
            let line = try #require(form.costLine(in: Self.apiKey))
            #expect(line.text == "15 s = $1.95")
            #expect(line.detail == "Estimate · failed runs are free")
        }
    }

    /// With Kling O3 Edit's Pro rate ($0.1263) marked as the top of a range: the price is said as "up to" it, until
    /// Higgsfield quotes the uploaded files.
    @Test func aRangeIsShownAsUpToItsTop() throws {
        let context = try Self.apiKeyChanging(upperBounds: [Self.klingO3EditProTariff])
        try CostText.$locale.withValue(.enUS) {
            let form = try Self.klingO3EditPro()
            let cost = context.cost(for: form.makeSpecs(isDraft: false))
            #expect(cost == .usd(Decimal(string: "1.8945") ?? 0, isEstimate: true))
            // Rounded up, so an "up to" price never reads lower than the rate.
            #expect(form.rateText(in: context) == "up to $0.127 / s")
            let line = try #require(form.costLine(in: context))
            #expect(line.text == "15 s = up to $1.90")
            #expect(line.detail == "Top of Higgsfield's published range, quoted after upload · failed runs are free")
        }
    }
}
