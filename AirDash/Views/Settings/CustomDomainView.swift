import SwiftUI

struct CustomDomainView: View {
    @State private var hostText: String = APIConfig.host == APIConfig.defaultHost ? "" : APIConfig.host
    @State private var showResetAlert = false

    var body: some View {
        List {
            Section {
                TextField(APIConfig.defaultHost, text: $hostText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .onChange(of: hostText) { _, newValue in
                        APIConfig.host = newValue
                    }
            } header: {
                Text("settings.custom_domain.header")
            } footer: {
                Text("settings.custom_domain.footer")
            }

            if APIConfig.isCustomHost {
                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.uturn.backward")
                                .font(.system(size: 20, weight: .regular))
                                .foregroundStyle(.red)
                            Text("settings.custom_domain.reset")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        }
        .navigationTitle("settings.custom_domain.title")
        .navigationBarTitleDisplayMode(.inline)
        .alert("settings.custom_domain.reset_confirm", isPresented: $showResetAlert) {
            Button("settings.custom_domain.reset", role: .destructive) {
                hostText = ""
                APIConfig.host = ""
            }
            Button("cancel", role: .cancel) {}
        }
    }
}
