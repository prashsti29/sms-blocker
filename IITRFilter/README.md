# IITRFilter

An iOS 16+ SMS Identity Lookup Message Filter Extension that returns `.junk` for configured IITR sender and message patterns, and `.none` for an explicit safelist.

## Important iOS limitation

A Message Filter Extension can classify an SMS, but it cannot guarantee that the carrier, iOS, or notifications will never expose the message. Apple controls delivery and filtering behavior. This app provides no network service and cannot physically block a sender. Its defense-in-depth checks are classification layers inside the extension; if iOS does not invoke the filter for a message, no app can change that. Enable the extension under **Settings > Apps > Messages > Unknown & Spam > Text Message Filter** (wording varies by iOS version).

## Setup

1. Replace every `com.yourname.iitr` and `group.com.yourname.iitr.filter` string with a unique reverse-DNS prefix you control.
2. Register the app and app-extension bundle IDs and app group in Apple Developer account, then enable App Groups for both targets.
3. Push to GitHub and run the **Build IPA** workflow, or download the unsigned/ad-hoc artifact.

## Keyword lists

Editable arrays are at the top of `FilterExt/MessageFilterExtension.swift`:

- `senderRules`
- `bodyRules`
- `neverFilter`

The sender safelist is checked before sender and body rules.
