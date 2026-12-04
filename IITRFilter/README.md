# SMS Blocker

An iOS 16+ SMS Identity Lookup Message Filter Extension. Any sender or message body containing a configured hardcoded keyword is sent to Junk.

## Important iOS limitation

A Message Filter Extension can classify an SMS, but it cannot guarantee that the carrier or iOS will prevent a message from being received or displayed. Apple controls the final filtering behavior. This app works fully offline and cannot physically block a sender or delete a message.

If iOS does not invoke the filter, no app can change that behavior. Enable the extension under **Settings > Apps > Messages > Unknown & Spam > Text Message Filter** (wording varies by iOS version).

## Setup

1. Configure the bundle IDs and App Group in `project.yml` and the entitlement files.
2. Register the app bundle ID, app-extension bundle ID, and App Group with your Apple Developer account.
3. Push to GitHub and run the **Build IPA** workflow, or download the unsigned/ad-hoc artifact.

## Keyword lists

Editable arrays are at the top of `FilterExt/MessageFilterExtension.swift`:

- `senderRules` — hardcoded sender names or prefixes sent to Junk.
- `bodyRules` — hardcoded message text sent to Junk.

The extension first normalizes sender and message text, then checks these keyword lists in order.
