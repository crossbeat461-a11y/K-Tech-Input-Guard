import SwiftUI

struct HelpView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(L10n.t("help.body"))
                    .font(.body)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
            }
            .navigationTitle(L10n.t("help.window_title"))
        }
        .id(settings.language)
    }
}