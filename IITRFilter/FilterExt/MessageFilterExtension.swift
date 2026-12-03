import IdentityLookup

// Edit these keyword lists without changing the filtering structure below.
private let senderRules = ["IITREM", "IITR", "ROORKEE"]
private let bodyRules = [
    "iit roorkee",
    "iitr.ac.in",
    "iitr.ernet.in",
    "indian institute of technology roorkee",
    "roorkee"
]
private let neverFilter = ["HDFCBK", "SBIINB", "SBIUPI", "ICICIB", "AXISBK", "OTP"]

// Defense-in-depth body indicators are derived from the editable bodyRules above.
private let compactBodyRules = [
    "iitroorkee",
    "iitracin",
    "iiternetin",
    "iitrernetin",
    "indianinstituteoftechnologyroorkee",
    "roorkee"
]

private let appGroup = "group.com.sms-blocker.iitr.filter"

final class MessageFilterExtension: ILMessageFilterExtension {}

extension MessageFilterExtension: ILMessageFilterQueryHandling {
    func handle(_ queryRequest: ILMessageFilterQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterQueryResponse) -> Void) {
        let rawSender = queryRequest.sender ?? ""
        let rawBody = queryRequest.messageBody ?? ""

        let sender = normalizeSender(rawSender)
        let body = normalizeBody(rawBody)
        let compactBody = compactAlphanumerics(body)

        var rule = "none"
        var action = ILMessageFilterAction.none

        // Layer 1: sender safelist always wins.
        if let safe = neverFilter.first(where: { sender.contains($0) }) {
            rule = "safelist:\(safe)"

        // Layer 2: exact sender-like tokens and normal alphanumeric normalized sender.
        } else if let matched = senderRules.first(where: { sender.contains($0) }) {
            rule = "sender:\(matched)"
            action = .junk

        // Layer 3: direct body substring match.
        } else if let matched = bodyRules.first(where: { body.contains($0) }) {
            rule = "body:\(matched)"
            action = .junk

        // Layer 4: compact/punctuation-obfuscated body match.
        } else if let matched = compactBodyRules.first(where: { compactBody.contains($0) }) {
            rule = "body-normalized:\(matched)"
            action = .junk

        // Layer 5: Unicode/whitespace/case-normalized body match from compact rules.
        } else if compactBody.contains("iit") && compactBody.contains("roorkee") {
            rule = "body-crosscheck:iit+roorkee"
            action = .junk
        }

        log("\(Date()) | \(rawSender) | \(rule)")

        let response = ILMessageFilterQueryResponse()
        response.action = action
        completion(response)
    }

    private func normalizeSender(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .uppercased()
    }

    private func normalizeBody(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
    }

    private func compactAlphanumerics(_ text: String) -> String {
        text.unicodeScalars
            .filter { CharacterSet.alphanumerics.contains($0) }
            .map { Character(String($0)) }
            .reduce(into: String()) { $0.append($1) }
    }

    private func log(_ line: String) {
        guard let d = UserDefaults(suiteName: appGroup) else { return }
        var entries = d.stringArray(forKey: "log") ?? []
        entries.insert(line, at: 0)
        d.set(Array(entries.prefix(50)), forKey: "log")
    }
}
