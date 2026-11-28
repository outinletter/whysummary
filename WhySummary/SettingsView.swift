import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var key = Keychain.load(account: "anthropic")
    @AppStorage("model") private var model = "claude-sonnet-5-5"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("sk-ant-…", text: $key)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Anthropic API 키")
                } footer: {
                    Text("키는 이 기기의 키체인에만 저장됩니다. 분석할 글은 Anthropic API로 전송됩니다.")
                }
                Section("모델") {
                    TextField("모델", text: $model)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .navigationTitle("설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        Keychain.save(key.trimmingCharacters(in: .whitespacesAndNewlines), account: "anthropic")
                        dismiss()
                    }
                }
            }
        }
    }
}
