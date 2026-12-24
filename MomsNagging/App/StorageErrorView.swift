import SwiftUI

/// 저장된 기록을 열지 못했을 때 보여준다.
struct StorageErrorView: View {
    var body: some View {
        ContentUnavailableView {
            Text("기록을 여는 데 문제가 생겼단다.")
                .font(.app(.heading))
        } description: {
            Text("앱을 완전히 닫았다가 다시 켜 보렴. 저장 공간이 부족한지도 확인해 보렴.")
                .font(.app(.body))
        }
        .background(.surface)
    }
}

#Preview {
    StorageErrorView()
}
