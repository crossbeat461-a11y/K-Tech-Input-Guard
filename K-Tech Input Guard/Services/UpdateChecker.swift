import Foundation

enum UpdateChecker {
    struct Result {
        let latestTag: String
        let url: URL
    }

    enum Status {
        case updateAvailable(Result)
        case upToDate
        case failed
    }

    static func check() async -> Status {
        guard let url = URL(string: "https://api.github.com/repos/crossbeat461-a11y/K-Tech-Input-Guard/releases/latest") else {
            return .failed
        }
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("K-Tech-Input-Guard", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                return .failed
            }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = json["tag_name"] as? String,
                  let html = json["html_url"] as? String,
                  let releaseURL = URL(string: html) else {
                return .failed
            }
            let latest = tag.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            let current = AppMetadata.shortVersion
            if isNewer(latest: latest, than: current) {
                return .updateAvailable(Result(latestTag: tag, url: releaseURL))
            }
            return .upToDate
        } catch {
            return .failed
        }
    }

    private static func isNewer(latest: String, than current: String) -> Bool {
        latest.compare(current, options: .numeric) == .orderedDescending
    }
}