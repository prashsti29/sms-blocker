import IdentityLookup

// Edit these keyword lists without changing the filtering structure below.
private let senderRules = ["IITREM-S", "CP-IITREM-S", "CP-IITREM", "IITREM", "IITR", "ROORKEE"]
private let bodyRules = [
    "iit roorkee",
    "CGPA",
    "Semester",
    "24113100",
    "iitr.ac.in",
    "iitr.ernet.in",
    "indian institute of technology roorkee",
    "roorkee",
    "ACADEMIC AFFAIRS OFFICE",
    "CEE",
    "Dean of Academic Affairs"
]

// Defense-in-depth body indicators are derived from the editable bodyRules above.
private let compactBodyRules = [
    "iitroorkee",
    "iitracin",
    "iiternetin",
    "iitrernetin",
    "CGPA",
    "semester",
    "24113100",
    "iitracin",
    "indianinstituteoftechnologyroorkee",
    "roorkee",
    "deanofacademicaffairs"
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

        // Layer 1: sender-like tokens and normal alphanumeric normalized sender.
        if let matched = senderRules.first(where: { sender.contains($0) }) {
            rule = "sender:\(matched)"
            action = .junk

        // Layer 2: direct body substring match.
        } else if let matched = bodyRules.first(where: { body.contains($0) }) {
            rule = "body:\(matched)"
            action = .junk

        // Layer 3: compact/punctuation-obfuscated body match.
        } else if let matched = compactBodyRules.first(where: { compactBody.contains($0) }) {
            rule = "body-normalized:\(matched)"
            action = .junk

        // Layer 4: Unicode/whitespace/case-normalized body match from compact rules.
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
