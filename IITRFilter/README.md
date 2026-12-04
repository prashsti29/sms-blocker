# SMS Blocker

An iOS 16+ SMS filtering app built with Swift, SwiftUI, and Apple’s Identity Lookup framework. It checks incoming message sender IDs and message bodies against configured keywords and classifies matching messages as Junk.

## Build process

The IPA is built automatically on GitHub Actions using a macOS runner:

1. `project.yml` generates the Xcode project with XcodeGen.
2. Xcode builds the app and message-filter extension for iOS.
3. The workflow applies ad-hoc signing to the app and extension.
4. The files are packaged into `Payload` and zipped as an `.ipa` artifact.

The build workflow runs from `.github/workflows/build.yml` on pushes or manual trigger.

## How filtering works

The extension normalizes sender text to uppercase and body text to lowercase, removes accents, and also removes punctuation and spaces for compact body matching. If a sender or body rule matches, it returns `.junk`; otherwise, it returns `.none`.

The extension stores the timestamp, sender, and matched rule in App Group storage. The host app displays the newest 50 entries without storing message bodies.

## Customization

To customize filtering for a user or organization, edit only these code blocks in `FilterExt/MessageFilterExtension.swift`:

- `senderRules` — sender IDs or prefixes to classify as Junk.
- `bodyRules` — message words or phrases to classify as Junk.
- `compactBodyRules` — normalized versions of body keywords for checking punctuation or spacing variants.

To change the app identity, update the bundle IDs and App Group values consistently in:

- `project.yml`
- `App/App.entitlements`
- `FilterExt/FilterExt.entitlements`
- `App/IITRFilterApp.swift`
- `FilterExt/MessageFilterExtension.swift`

Enable the message filter from **Settings → Apps → Messages → Unknown & Spam → Text Message Filter** after installation.
