import SwiftUI

/// 개인정보처리방침. 약속이라서 엄마 말투로 쓰지 않는다.
struct PrivacyPolicyView: View {
    private let sections = PrivacyPolicy.sections(
        contactEmail: AppInfo.contactEmail, effectiveDate: AppInfo.privacyEffectiveDate
    )

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("엄마의 잔소리는 이용자의 개인정보를 수집하지 않습니다.")
                    .font(.app(.bodyStrong))
                    .foregroundStyle(.textPrimary)
                ForEach(sections.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(verbatim: "\(index + 1). \(String(localized: sections[index].title))")
                            .font(.app(.bodyStrong))
                            .foregroundStyle(.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text(sections[index].text)
                            .font(.app(.body))
                            .foregroundStyle(.textSecondary)
                            .lineSpacing(5)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .background(.surface)
        .screenTitle("개인정보처리방침")
        .toolbarVisibility(.hidden, for: .tabBar)
    }
}

enum PrivacyPolicy {
    struct Section {
        let title: LocalizedStringResource
        let text: LocalizedStringResource
    }

    /// 문의 메일 주소나 시행일을 아직 정하지 않았으면 그 항목을 뺀다.
    static func sections(contactEmail: String?, effectiveDate: String?) -> [Section] {
        var sections = [
            Section(
                title: "수집하는 개인정보",
                text: "없습니다. 회원 가입 없이 이용할 수 있으며, 앱에 적은 내용은 외부로 전송되지 않습니다."
            ),
            Section(
                title: "휴대폰에 저장되는 내용",
                text: """
                호칭, 각오 한마디, 습관과 할 일, 완료 기록, 일기, 주간 평가는 이용자의 휴대폰에만 저장됩니다. \
                휴대폰 백업을 사용하면 백업에 포함될 수 있습니다.
                """
            ),
            Section(
                title: "제3자 제공 및 처리 위탁",
                text: "개인정보를 다른 사람이나 회사에 제공하거나 맡기지 않습니다."
            ),
            Section(
                title: "보관과 삭제",
                text: """
                저장된 내용은 이용자가 지울 때까지 휴대폰에 보관됩니다. \
                설정의 '데이터 초기화'를 누르거나 앱을 삭제하면 모두 지워지며, 되돌릴 수 없습니다.
                """
            )
        ]
        if let contactEmail {
            sections.append(Section(
                title: "문의",
                text: "개인정보에 관한 문의는 \(contactEmail)으로 보내 주세요. 받은 메일 주소와 내용은 답변에만 사용합니다."
            ))
        }
        if let effectiveDate {
            sections.append(Section(
                title: "시행일",
                text: "이 방침은 \(effectiveDate)부터 적용됩니다. 내용이 바뀌면 앱에서 알려 드립니다."
            ))
        }
        return sections
    }
}
