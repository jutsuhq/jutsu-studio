<div align="center">

![Jutsu Studio](docs/assets/hero-banner.png)

**Jutsu Studio is the open-source Higgsfield desktop app and AI video generator for Mac. Unofficial.** It is free, for macOS 14+ on Apple silicon and Intel; Higgsfield itself has no standalone desktop app. It runs 14 Higgsfield video models, including Genjutsu, Seedance 2.5 and Kling 4.0, and saves every result to your disk. Is there a Higgsfield Mac app? Not an official one: see [Higgsfield Mac app](https://jutsustudio.com/blog/higgsfield-mac-app/) for every option, with prices for one clip.

AI agents can use it too: the app bundles a `jutsu` MCP server and a [Claude Code skill](skills/jutsu-studio/SKILL.md), so Claude Code, Codex or Cursor can generate Higgsfield videos and images through it, with the price checked before each job and a daily budget you set.

[![Download for macOS](https://img.shields.io/badge/Download-macOS-8b5cf6?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/jutsuhq/jutsu-studio/releases/latest)

`brew install jutsuhq/tap/jutsu-studio`

[![GitHub stars](https://img.shields.io/github/stars/jutsuhq/jutsu-studio?style=social)](https://github.com/jutsuhq/jutsu-studio/stargazers)

⭐ If Jutsu Studio saves you time on Higgsfield, a star helps other people find it.

[Quick start](#quick-start) · [Features](docs/features.md) · [Website](https://jutsustudio.com/) · [Higgsfield prices](https://jutsustudio.com/higgsfield-pricing/)

[![License: MIT](https://img.shields.io/badge/License-MIT-8b5cf6.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS-000000?logo=apple&logoColor=white)](#quick-start)
[![Built with SwiftUI](https://img.shields.io/badge/built%20with-SwiftUI-F05138?logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](#contributing)
[![Unofficial](https://img.shields.io/badge/unofficial-not%20affiliated%20with%20Higgsfield-e879f9)](#disclaimer)

</div>

---

## At a glance

| | |
|---|---|
| Platform | macOS 14 Sonoma or later, Apple silicon and Intel. Signed DMG, 25 MB (0.2.6) |
| Requirements | A Higgsfield account (plan credits) or a Higgsfield API key (pay as you go). Generation runs on Higgsfield's servers, not on your Mac |
| License | MIT |
| Price | The app is free and adds no markup. Higgsfield bills your own account at its prices: Genjutsu by API key is $0.318 a second at 480p, $0.681 at 720p and $1.632 at 1080p (list price, 2026-10-13) |
| Models | 18: Genjutsu, Genjutsu Lite, Seedance 2.5, Kling 4.0, Kling 4.0 Flash, Kling 3.0 Motion Control, Kling O3 Edit, Kling O3 video reference, Kling 2.6 Motion Control, Wan 3.0, Wan 3.0 Prime, Wan 2.7, Cinema Studio 4.0, MiniMax H3, MiniMax H3 Max, Gemini Omni Flash 1.2, MAGI-2, Higgsfield Intone. Some need an account, some an API key: [features](docs/features.md#models-and-modes) |
| Input and output | A 4–30 s range of any video; only that range is uploaded and billed. Results land in `~/Movies/Jutsu Studio/Videos`; export as ProRes 422 or H.264 |
| Install | `brew install jutsuhq/tap/jutsu-studio` |
| Download | [Latest release](https://github.com/jutsuhq/jutsu-studio/releases/latest) |
| Website | [jutsustudio.com](https://jutsustudio.com/) |

## Compared with the Higgsfield web app

| | Jutsu Studio | Higgsfield web app |
|---|---|---|
| Runs as | A native Mac app | A browser tab, on any OS |
| Price | Higgsfield's own prices, no markup | Higgsfield's prices |
| Results | Downloaded to your disk with source, prompt and cost; the library opens offline | Higgsfield's links expire |
| Source | MIT, on GitHub | Closed |

What Jutsu Studio does not do: run on Windows or Linux (that is [Jutsu Studio for Windows and Linux](https://github.com/jutsuhq/higgsfield-desktop)) or on iPhone (that is [Jutsu for iPhone](https://github.com/jutsuhq/jutsu-studio-ios)), or generate video on your Mac. Every generation runs
on Higgsfield's servers and is billed to your Higgsfield account; only smoothing, slow motion, upscaling and subtitles
run on the Mac, for free. It is not made or endorsed by Higgsfield.

## Demo

![Jutsu Studio demo: a source video and a location reference go in, the job runs in the queue, the result opens next to the source, then two results are compared side by side](docs/assets/demo.gif)

*Motion transfer with a location reference: drop the clip, add the image, write the prompt, generate. The queue shows each step, the result opens next to the source with a draggable before/after divider, and Compare plays two takes of the same clip side by side. [Full 53-second demo (MP4)](docs/assets/demo.mp4)*

## Why Jutsu Studio

Higgsfield's web app is made for one generation at a time in a browser tab. Jutsu Studio is a native Mac app made for working through a project: many clips, many takes, and a library you keep.

- **Your files, on your disk.** Every result is downloaded to `~/Movies/Jutsu Studio/Videos` as soon as it's ready, with its source, references, prompt and cost. Higgsfield's links expire; your library doesn't, and it opens offline.
- **Any video, straight from Finder.** Drop a MOV, HEVC or ProRes file, or paste a link. The app transcodes and trims it on your Mac and uploads only the range you pick, so you never pay for seconds you cut.
- **Close the window, not the work.** Queue as many jobs as you like. They keep running in the background, show in the menu bar, notify you when they're done, and pick up again after a restart or a dropped connection, without ever paying twice.
- **Built for many takes.** Cut several ranges from one clip in one go, make cheap 480p drafts before the final, compare takes side by side, and keep a character, preset and prompt as a template.
- **The price before the click.** Every button shows what the job costs, and an optional daily cap guards your budget.
- **Straight into your editor.** One click exports ProRes 422 or H.264 for Premiere Pro, DaVinci Resolve or Final Cut Pro, with take names that sort in order.
- **Nothing in between.** No Jutsu server, no account of ours, no markup, no telemetry. The app talks to Higgsfield directly with your API key or your Higgsfield sign-in and keeps the credentials in the macOS Keychain.

## What it does

- **Genjutsu:** motion transfer, object swap and restyle of any video.
- **Seedance 2.5:** motion transfer, a clip from a prompt and images alone, start and end frames, and Edit or Extend of an existing video.
- **Kling 4.0:** a clip from a prompt, start and end frames or references, and Edit of an existing video.
- **Kling 4.0 Flash:** the cheaper 720p sibling of Kling 4.0, up to 20 s, from a prompt, a start frame or references, and Edit; good for drafts.
- **Gemini Omni Flash 1.2** (on a Higgsfield account): native audio at 360p to 4K, a clip from a prompt, start and end frames or references, and Edit or Extend of an existing video.
- **MAGI-2** (on a Higgsfield account): native audio at 1080p, 4–30 s from a prompt, start and end frames or references, or with a source video.
- **Higgsfield Intone** (on a Higgsfield account): a talking head, one or two people from your images saying your speech recording.
- **Kling 3.0 Motion Control** and, with an API key, **Kling O3** video reference.
- **Kling O3 Edit**, **Wan 3.0** and **Wan 3.0 Prime**, and **Cinema Studio 4.0**; with an API key also **Kling 2.6 Motion Control** and **Wan 2.7**.
- **On a Higgsfield account:** Upscale, Reframe, Remove Background, Dub and Change Voice for a result; the Motion Library; your reference elements; your plan's unlimited generations.

**[See every feature →](docs/features.md)**

## Quick start

**1. Install** with [Homebrew](https://brew.sh):

```bash
brew install jutsuhq/tap/jutsu-studio
```

or grab `Jutsu-Studio-<version>.dmg` from the [latest release](https://github.com/jutsuhq/jutsu-studio/releases/latest), open it and drag Jutsu Studio to Applications. *(macOS 14 Sonoma or later, Apple silicon and Intel.)*

**2. Connect Higgsfield.** Either **Connect your Higgsfield account** to spend your plan's credits (OAuth in your browser through Higgsfield's MCP server; the app never sees your password), or paste an API key from the [Higgsfield console](https://console.higgsfield.ai) to pay as you go. Tokens and keys live in your macOS Keychain. Generations are billed to **your own Higgsfield account**; Jutsu Studio is free and takes no cut.

**3. Drop a video.** Pick a 4–30 s range, add a character image (or choose a restyle preset), check the price tag and hit **Draft 480p**. A couple of minutes later the result is in your library and in `~/Movies/Jutsu Studio/Videos`.

## Privacy & safety

- No backend, no accounts of ours, no telemetry. The app talks straight to `api.higgsfield.ai` / `mcp.higgsfield.ai` with your key or sign-in, and to `github.com` for updates.
- Bring your own account: no key ships with the app. Your own API key or sign-in tokens are stored only in the macOS Keychain; logs redact credentials and signed URLs.
- Generation runs on Higgsfield's servers, not on your Mac. The source video, any reference images and the prompt are uploaded to Higgsfield for each job, and the results are downloaded back.
- Your library, history and settings stay on your machine (a local SwiftData store and your Movies folder).
- Open source under MIT, so you can audit every line yourself.
- Found a vulnerability? Report it privately as described in [SECURITY.md](SECURITY.md).

## Guides

- [Is there a Higgsfield desktop app?](https://jutsustudio.com/blog/higgsfield-desktop-app/): the official options and where an unofficial Mac app fits
- [Higgsfield credits explained](https://jutsustudio.com/blog/higgsfield-credits-explained/): what a credit buys on each model and plan
- [Higgsfield API vs MCP vs CLI](https://jutsustudio.com/blog/higgsfield-api-mcp-cli/): which one to use and how each is billed
- [Higgsfield price table and calculator](https://jutsustudio.com/higgsfield-pricing/): per-second rates for every video model
- [All guides](https://jutsustudio.com/blog/)

## Related

Other open-source projects from [Jutsu Studio](https://jutsustudio.com/):

- [Jutsu for iPhone](https://github.com/jutsuhq/jutsu-studio-ios): the open-source Higgsfield app for iPhone and iPad · [jutsustudio.com/ios](https://jutsustudio.com/ios/)
- [Swapjutsu](https://github.com/jutsuhq/swapjutsu-seedance-character-swap): free character swap for Mac, no watermark · [jutsustudio.com/swapjutsu](https://jutsustudio.com/swapjutsu/)
- [Kawarimi](https://github.com/jutsuhq/kawarimi-local-character-swap): free local AI character swap for Windows and Linux, no cloud · [jutsustudio.com/kawarimi](https://jutsustudio.com/kawarimi/)
- [Content Factory](https://github.com/jutsuhq/content-factory): open-source faceless video generator for Shorts, TikTok and Reels · [jutsustudio.com/content-factory](https://jutsustudio.com/content-factory/)
- [EdgeTAM Core ML](https://github.com/jutsuhq/edgetam-coreml): EdgeTAM video object tracking in Core ML, on the Apple Neural Engine
- [edgetam-onnx](https://github.com/jutsuhq/edgetam-onnx): the same tracker in Rust on ONNX Runtime CUDA, for Windows and Linux
- [Higgsfield Gateway](https://github.com/jutsuhq/higgsfield-gateway): a budget-capped Higgsfield API gateway on Cloudflare Workers · [jutsustudio.com/blog/higgsfield-api-production](https://jutsustudio.com/blog/higgsfield-api-production/)
- [Seedance 2.5 Prompt Skill](https://github.com/jutsuhq/higgsfield-seedance-prompt-skill): a Claude skill that writes Seedance 2.5 prompts for Higgsfield · [jutsustudio.com/blog/seedance-prompt-skill](https://jutsustudio.com/blog/seedance-prompt-skill/)
- [AI video API prices](https://github.com/jutsuhq/video-api-prices): what one second of AI video costs at 30+ providers, updated daily · [jutsustudio.com/video-api-pricing](https://jutsustudio.com/video-api-pricing/)
- [Open Source Higgsfield](https://github.com/jutsuhq/open-source-higgsfield): every #OpenSourceHiggsfield challenge project, by category · [jutsustudio.com/open-source-higgsfield](https://jutsustudio.com/open-source-higgsfield/)
- [awesome-higgsfield](https://github.com/jutsuhq/awesome-higgsfield): tools, SDKs, agent skills and apps for Higgsfield

## Contributing

Issues and PRs are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) for setup, lint and code rules and [ARCHITECTURE.md](ARCHITECTURE.md) for how the app is put together, and keep the app's principles: bring-your-own-account, local-first, never surprise with cost.

## Disclaimer

Jutsu Studio is an **unofficial, community-built tool**. It is not affiliated with, endorsed by, or connected to Higgsfield AI in any way. Higgsfield, Genjutsu, Seedance, Kling and other model names are trademarks of their respective owners. All generation costs are billed to your own Higgsfield account at list prices.

## Credits

- [Barlow Condensed](https://github.com/jpt/barlow) by The Barlow Project Authors, used unmodified under the [SIL Open Font License 1.1](JutsuStudio/Resources/Fonts/OFL.txt).
- [Sparkle](https://sparkle-project.org) for Software Update, under the [MIT License](JutsuStudio/Resources/Licenses/Sparkle.txt).
- [FluidAudio](https://github.com/FluidInference/FluidAudio) runs Parakeet Ultra, under the [Apache License 2.0](JutsuStudio/Resources/Licenses/FluidAudio.txt).
- The [Parakeet Ultra](https://huggingface.co/FluidInference/parakeet-ultra-coreml) speech model, downloaded only when you ask in Settings: NVIDIA Parakeet TDT 0.6B v3, post-trained by moondream, Core ML build by FluidInference, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## License

[MIT](LICENSE) © Jutsu Studio contributors
