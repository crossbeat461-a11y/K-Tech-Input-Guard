import SwiftUI

struct AboutView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        VStack(spacing: 14) {
            Image("MenuBarIcon")
                .resizable()
                .frame(width: 64, height: 64)
                .cornerRadius(12)
            Text("K-Tech Input Guard")
                .font(.headline)
            Text(L10n.t("about.version", AppMetadata.shortVersion))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Link(L10n.t("about.home"), destination: AppMetadata.labHomeURL)
                Link(L10n.t("about.releases"), destination: AppMetadata.releasesURL)
                Link(L10n.t("about.issues"), destination: AppMetadata.issuesURL)
            }
            .font(.callout)
        }
        .padding(24)
        .frame(width: 360, height: 240)
        .id(settings.language)
    }
}