//
// 페이나우비즈 앱투앱 샘플 화면 (SwiftUI, iOS 14 이상)
//

import SwiftUI

@main
struct PaynowBizSampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var log = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button("페이나우비즈 결제") { pay() }
            Text(log).font(.footnote)
            Spacer()
        }
        .padding()
        // 결제 결과 (callbackurl로 앱이 다시 열림)
        .onOpenURL { url in
            if let result = PaynowBizLauncher.parseCallback(url) {
                log = "결제 결과\n" + result.map { "\($0.key) = \($0.value)" }.sorted().joined(separator: "\n")
            }
        }
    }

    private func pay() {
        let params: [(String, String)] = [
            ("method", "normal"),          // normal 일반결제, simple 간편결제, cancel 간편취소, transaction 거래내역
            ("auth", "auth"),              // auth 인증 앱(paynowauth), unauth 미인증 앱(paynow)
            ("type", "APP"),
            ("reqtype", "JSON"),
            ("amount_modify", "N"),
            ("subid", "ABC001"),
            ("name", "홍길동"),
            ("autoreg", "Y"),
            ("oid", "ORDER\(Int(Date().timeIntervalSince1970 * 1000))"),
            ("amount", "1000"),
            ("productinfo", "상품명"),
            ("callbackurl", PaynowBizLauncher.callbackUrl),
        ]
        PaynowBizLauncher.requestAppUrl(params: params) { result in
            switch result {
            case .success(let url):
                PaynowBizLauncher.launch(url) { opened in
                    if !opened { log = "페이나우비즈 앱이 설치되어 있지 않아 App Store로 이동합니다." }
                }
            case .failure(let error):
                log = "URL 요청 실패: \(error)"
            }
        }
    }
}
