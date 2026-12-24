import SwiftUI

/// 개인정보처리방침. 약속이라서 엄마 말투로 쓰지 않는다.
struct PrivacyPolicyView: View {
    private let sections: [(title: LocalizedStringResource, text: LocalizedStringResource)] = [
        (
            "1. 모으는 정보",
            "엄마의 잔소리는 개인정보를 모으지 않습니다. 회원 가입과 로그인이 없고, 광고나 사용 기록 분석 도구도 쓰지 않습니다."
        ),
        (
            "2. 기기에 저장하는 정보",
            """
            호칭, 각오 한마디, 습관과 할 일, 완료 기록, 일기, 주간 평가 등급을 이 기기 안에만 저장합니다. \
            개발자를 포함해 누구에게도 보내지 않습니다. 기기 백업을 켜 두었다면 백업에 함께 담길 수 있습니다.
            """
        ),
        ("3. 알림", "잔소리 알림은 이 기기가 직접 예약합니다. 서버를 거치지 않습니다."),
        (
            "4. 정보 지우기",
            "설정의 데이터 초기화를 누르거나 앱을 삭제하면 기기에 저장한 정보가 모두 지워집니다. 지운 정보는 되돌릴 수 없습니다."
        ),
        ("5. 적용", "2.0.0 버전부터 적용합니다. 내용이 바뀌면 앱 업데이트와 함께 이 화면에서 알립니다."),
        ("6. 문의", "문의 메일을 보내면, 메일 주소와 내용은 답변하는 데에만 씁니다.")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(AppInfo.contactEmail == nil ? sections.dropLast() : sections[...], id: \.title.key) { section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.title)
                            .font(.app(.bodyStrong))
                            .foregroundStyle(.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text(section.text)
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
