# 페이나우비즈 앱투앱(웹투앱) 샘플 v2.0

가맹점 앱·웹에서 페이나우비즈 앱을 호출하는 샘플입니다.

- **data** : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화합니다. 암호화키(apikey)는 쓰지 않습니다.
- **hmac** : certkey를 키로 HMAC-SHA256을 계산합니다. URL별 원문 끝에 nonce, timestamp를 붙입니다.
- **nonce, timestamp** : data 안에 넣습니다. 앱을 호출할 때마다(재시도 포함) 새로 만듭니다.

## 구성

호출 URL에는 certkey로 만든 값이 들어가므로 **가맹점 서버**에서 만듭니다. 앱과 웹 화면은 서버에서 URL을 받아 페이나우비즈 앱을 호출합니다.

```text
가맹점 앱·웹 화면 ──(결제 정보)──▶ 가맹점 서버 pay ──(앱 호출 URL)──▶ 가맹점 앱·웹 화면 ──▶ 페이나우비즈 앱
                                   (certkey, JWE, hmac)
```

| 폴더 | 구분 | 파일 | 실행 환경 |
|---|---|---|---|
| `PHP` | 서버 | `paynowbiz_app.php`, `pay.php`, `pay.html` | PHP 7.1 이상, openssl |
| `JSP` | 서버 | `paynowbiz_app.jspf`, `pay.jsp`, `pay.html` | JDK 8u161 이상 |
| `ASP.net` | 서버 | `App_Code/PaynowBizApp.cs`, `pay.aspx`, `pay.html`, `web.config` | .NET Framework 4.7 이상 |
| `ASP` | 서버 | `paynowbiz_app.asp`, `pay.asp`, `pay.html` | IIS, .NET Framework 3.5 기능 |
| `Node.js` | 서버 | `paynowbiz_app.js`, `server.js`, `pay.html` | Node.js 16 이상 (추가 패키지 없음) |
| `Python` | 서버 | `paynowbiz_app.py`, `server.py`, `pay.html` | Python 3.7 이상, `cryptography` |
| `Android-Java` | 앱 | `MainActivity.java`, `AndroidManifest.xml` | minSdk 21 이상 |
| `Android-Kotlin` | 앱 | `MainActivity.kt`, `AndroidManifest.xml` | minSdk 21 이상 |
| `iOS-Swift` | 앱 | `PaynowBizLauncher.swift`, `ContentView.swift`, `Info.plist.xml` | iOS 14 이상 |

`pay.html`은 웹 브라우저용 요청 화면입니다. 서버 샘플마다 들어 있습니다.

## 서버 샘플

1. 공통 파일(`paynowbiz_app.*`)에 상점 ID(mertid)와 certkey를 넣습니다.
2. 웹 서버에 올리고 `pay.html`을 엽니다. Node.js는 `node server.js`, Python은 `pip install -r requirements.txt` 후 `python server.py`로 실행합니다.
3. 결제유형을 고르고 "URL 만들기"로 호출 URL을 확인하거나, 모바일 브라우저에서 "앱 호출"을 누릅니다.

서버의 `pay` 페이지는 아래 값을 POST로 받아 앱 호출 URL(텍스트)을 돌려줍니다.

| 항목 | 값 |
|---|---|
| `method` | `normal` 일반결제(`payment`), `simple` 간편결제(`paymentSimple`), `cancel` 간편취소(`paymentCancel`), `transaction` 거래내역(`transaction`) |
| `auth` | `auth` 인증 앱(`paynowauth://`), `unauth` 미인증 앱(`paynow://`) |
| `type` | `WEB` 또는 `APP` |
| `reqtype` | `JSON` 또는 `PARAM` |
| 그 밖의 항목 | `subid`, `name`, `oid`, `amount`, `callbackurl` 등 결제유형별 항목. `version`, `certkey`, `nonce`, `timestamp`는 서버에서 넣습니다. |

## 앱 샘플 (Android, iOS)

1. `PAY_URL`(iOS는 `payUrl`)을 가맹점 서버의 `pay` 주소로 바꿉니다.
2. `AndroidManifest.xml`, `Info.plist.xml`의 설정을 가맹점 앱에 합칩니다.
   - Android 11 이상은 `<queries>`에 `paynowauth`, `paynow` 스킴을 선언해야 앱을 호출할 수 있습니다.
   - iOS는 `LSApplicationQueriesSchemes`에 `paynowauth`, `paynow`를 넣어야 `canOpenURL`로 설치 여부를 확인할 수 있습니다.
3. 결제 결과 받기
   - Android : `callbackurl=Y`로 요청하면 페이나우비즈 앱이 종료되면서 가맹점 앱으로 돌아오고, 결과를 Intent로 돌려줍니다. 샘플은 `startActivityForResult`로 호출하고 `onActivityResult`에서 결과를 읽습니다.
   - iOS : 호출한 앱으로 돌아가는 기능이 없으므로 `callbackurl`에 가맹점 앱 스킴(샘플은 `myshop://paynowbiz/callback`)을 넣고, `CFBundleURLTypes`에 등록합니다. 결과는 `onOpenURL`에서 읽습니다.
   - 웹투앱(`type=WEB`) : `callbackurl`에 `http://`, `https://` URL을 넣으면 결과를 그 URL로 POST합니다. 앱이 종료된 뒤 웹 화면은 이동하지 않습니다.

## 일반결제와 간편결제

| 기능 | 일반결제 (`payment`) | 간편결제 (`paymentSimple`) |
|---|---|---|
| 거래처 선택 | 가능 | 없음 |
| 금액 수정 (`amount_modify`) | 가능 | 불가 |
| 현금 결제, 현금영수증 발급 | 지원 | 미지원 |
| 분할결제 | 지원 | 미지원 |
| 상품 선택 화면 (`displaytype=1`) | 사용 가능 | 미지원 |
| 면세, 부분면세 설정 | 가능 | 미지원 |
| 주문번호 중복 체크 (`oid` 기준) | 없음 | 지원 |
| 앱에서 결제 취소 (`paymentCancel`) | 미지원 (취소 API 사용) | 지원 |

## hmac 원문

| URL | 원문 |
|---|---|
| `paymentSimple` 간편결제 | `mertid` + `subid` + `amount` + `oid` + `nonce` + `timestamp` |
| `paymentCancel` 간편취소 | `mertid` + `subid` + `tid` + `oid` + `nonce` + `timestamp` |
| `payment` 일반결제, `transaction` 거래내역 | `subid` + `nonce` + `timestamp` |

## 참고

- `partner_search_type`은 `partnercd`, `partnernm`과 함께 URL 파라미터로 보냅니다.
- `reqtype=PARAM`은 `key=value`를 `&`로 이어 붙이므로 값에 `&`, `=`가 들어가면 안 됩니다. 이런 값이 있으면 `JSON`을 쓰세요.
- 같은 nonce로 24시간 안에 다시 요청하면 거절됩니다. timestamp가 페이나우비즈 서버 시각과 10분 넘게 차이 나도 거절됩니다.
