//
// 페이나우비즈 앱투앱 샘플 (iOS · Swift)
//
//  1. 가맹점 서버(PHP·JSP·ASP.NET·Classic ASP·Node.js·Python 샘플의 pay 페이지)에 결제 정보를 보내
//     앱 호출 URL을 받습니다.
//  2. 받은 URL로 페이나우비즈 앱을 호출합니다.
//  3. 결제가 끝나면 callbackurl(가맹점 앱 스킴)로 결과가 돌아옵니다.
//
//  - data 암호화와 hmac에는 certkey가 필요합니다. certkey는 비밀값이므로 앱에 넣지 않고,
//    호출 URL은 가맹점 서버에서 만듭니다.
//  - nonce는 한 번만 쓸 수 있으므로 앱을 호출할 때마다 서버에서 URL을 새로 받으세요.
//  - iOS 14 이상. 추가 라이브러리는 필요 없습니다.
//

import Foundation
import UIKit

enum PaynowBizError: Error {
    case server(String)
    case notInstalled
}

final class PaynowBizLauncher {

    // 가맹점 서버의 앱 호출 URL 생성 주소 (예: PHP 샘플의 pay.php)
    static let payUrl = URL(string: "https://merchant.example.com/paynowbiz/pay.php")!

    // 결제 결과를 돌려받을 가맹점 앱 스킴 (Info.plist의 CFBundleURLSchemes와 같아야 합니다)
    // iOS에는 호출한 앱으로 돌아가는 기능이 없으므로, callbackurl에 가맹점 앱 스킴을 넣어야
    // 페이나우비즈 앱이 결제 후 가맹점 앱을 열고 결과를 전달합니다.
    static let callbackUrl = "myshop://paynowbiz/callback"

    // 1. 가맹점 서버에서 앱 호출 URL 받기
    static func requestAppUrl(params: [(String, String)], completion: @escaping (Result<URL, Error>) -> Void) {
        var request = URLRequest(url: payUrl)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = formEncode(params).data(using: .utf8)
        request.timeoutInterval = 10

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                    return
                }
                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                let text = String(data: data ?? Data(), encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard status == 200,
                      text.hasPrefix("paynowauth://") || text.hasPrefix("paynow://"),
                      let url = URL(string: text) else {
                    completion(.failure(PaynowBizError.server("HTTP \(status) \(text)")))
                    return
                }
                completion(.success(url))
            }
        }.resume()
    }

    // 2. 페이나우비즈 앱 호출
    static func launch(_ url: URL, completion: @escaping (Bool) -> Void) {
        // canOpenURL을 쓰려면 Info.plist의 LSApplicationQueriesSchemes에 paynowauth, paynow를 넣어야 합니다.
        guard UIApplication.shared.canOpenURL(url) else {
            // 페이나우비즈 앱 미설치 : App Store로 이동 (인증 앱 id1261678163, 미인증 앱 id640949462)
            let appStore = url.scheme == "paynowauth"
                ? "https://apps.apple.com/kr/app/id1261678163"
                : "https://apps.apple.com/kr/app/id640949462"
            UIApplication.shared.open(URL(string: appStore)!, options: [:], completionHandler: nil)
            completion(false)
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: completion)
    }

    // 3. 결제 결과 받기 (callbackUrl로 앱이 다시 열림)
    //    결과 파라미터(respcd, respmsg, oid, paynowbiz_oid, tid, amount ...)가 전달되는 형식은
    //    페이나우비즈 연동 가이드의 응답 항목을 확인하세요.
    static func parseCallback(_ url: URL) -> [String: String]? {
        guard url.scheme == "myshop", url.host == "paynowbiz",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else {
            return nil
        }
        var result: [String: String] = [:]
        for item in items {
            result[item.name] = item.value ?? ""
        }
        return result
    }

    // application/x-www-form-urlencoded 본문 (영문·숫자와 - . _ ~ 외에는 모두 퍼센트 인코딩)
    private static func formEncode(_ params: [(String, String)]) -> String {
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        return params.map { pair in
            (pair.0.addingPercentEncoding(withAllowedCharacters: allowed) ?? "") + "=" +
            (pair.1.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")
        }.joined(separator: "&")
    }
}
