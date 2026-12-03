# IITRFilter

An iOS 16+ SMS Identity Lookup Message Filter Extension that returns `.junk` for configured IITR sender and message patterns, and `.none` for an explicit safelist.

## Important iOS limitation

A Message Filter Extension can classify an SMS, but it cannot guarantee that the carrier, iOS, or notifications will never expose the message. Apple controls delivery and filtering behavior. This app provides no network service and cannot physically block a sender. Its defense-in-depth checks are classification layers inside the extension; if iOS does not invoke the filter for a message, no app can change that. Enable the extension under **Settings > Apps > Messages > Unknown & Spam > Text Message Filter** (wording varies by iOS version).

## Setup

1. Bundle IDs and App Group are set to `com.sms-blocker.iitr`, `com.sms-blocker.iitr.filter`, `com.sms-blocker.iitr.filter.ext`, and `group.com.sms-blocker.iitr.filter`. Register these exact IDs and the App Group in your Apple Developer account.
2. Push to GitHub and run the **Build IPA** workflow, or download the unsigned/ad-hoc artifact.

## Keyword lists

Editable arrays are at the top of `FilterExt/MessageFilterExtension.swift`:

- `senderRules`
- `bodyRules`
- `neverFilter`

The sender safelist is checked before sender and body rules.
