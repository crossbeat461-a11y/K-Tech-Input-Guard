import Foundation

enum AppMetadata {
    static let labHomeURL = URL(string: "https://k-techlab.com/")!
    static let releasesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/releases")!
    static let latestReleaseURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/releases/latest")!
    static let issuesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/issues")!

    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
}