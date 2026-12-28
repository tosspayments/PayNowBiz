# 노티 수신 샘플

노티 수신 페이지 샘플은 4개 언어로 제공합니다. 언어와 관계없이 처리 흐름과 응답 규칙은 같습니다.

## 샘플 파일 구성

| 언어 | 파일 | 실행 환경 |
|---|---|---|
| PHP | `PHP/PaynowBiz_Noti_sample_v1.1.0.php` | PHP 5.6 이상 |
| JSP | `JSP/PaynowBiz_Noti_sample_v1.1.0.jsp` | Java 7 이상, JSP 2.1 이상 |
| ASP.NET | `ASP.net/PaynowBiz_Noti.aspx`, `ASP.net/PaynowBiz_Noti.aspx.cs` | .NET Framework 2.0 이상 |
| Classic ASP | `ASP/PaynowBiz_Noti_sample_v1.1.0.asp` | IIS, .NET Framework 3.5(2.0 포함) 기능 설치 |

모든 파일은 UTF-8로 저장되어 있습니다.

## 처리 흐름

```text
1. 접속 IP 확인     → 노티 전송 IP가 아니면 "접근IP {접속IP} 는 토스페이먼츠 노티전송 IP가 아닙니다" 출력 후 종료
2. 파라미터 수신    → EUC-KR 값을 UTF-8(유니코드)로 변환
3. 검증값 확인      → hashdata3 (전환 기간에는 hashdata3가 없으면 hashdata2)
4. 결과 처리        → 검증 성공 시 상점 DB 처리
5. 응답             → 정상 처리 시 "OK"
```

## 적용 방법

1. 샘플 파일을 노티 수신 페이지 경로에 둡니다.
2. `LGD_MERTKEY` 값을 페이나우비즈 상점관리자에서 확인한 mertkey로 바꿉니다.
3. "결제(취소) 성공 결과 상점 처리(DB) 부분" 주석 위치에 가맹점 처리 로직을 넣습니다. 같은 노티가 여러 번 올 수 있으므로 `transaction` 기준으로 중복 처리를 막아 주세요.
4. 노티 수신 페이지 URL을 토스페이먼츠에 등록합니다. [노티 수신 서비스 개요](overview.md#노티-수신-페이지-등록)를 참고하세요.

## EUC-KR → UTF-8 변환

노티 파라미터는 모두 EUC-KR로 전송됩니다. 샘플은 파라미터를 읽는 시점에 UTF-8(유니코드)로 변환하므로, `respmsg`, `productinfo`, `financename` 같은 한글 값을 UTF-8 DB·로그에 그대로 저장할 수 있습니다.

| 언어 | 변환 구문 |
|---|---|
| PHP | `foreach ($_POST as $key => $value) { $_POST[$key] = iconv("CP949", "UTF-8", $value); }` |
| JSP | `request.setCharacterEncoding("MS949");` (첫 `getParameter()` 호출 전) |
| ASP.NET | `Request.ContentEncoding = Encoding.GetEncoding(949);` (첫 `Request.Form` 접근 전) |
| Classic ASP | `Response.CodePage = 949`로 읽은 뒤 `Response.CodePage = 65001`, `Response.CharSet = "utf-8"`로 전환 |

- CP949(MS949)는 EUC-KR을 포함하는 확장 문자셋입니다. EUC-KR에 없는 한글(예: 똠, 햏)도 깨지지 않도록 CP949로 변환합니다.
- hashdata3 원문 필드(거래번호, 상점아이디, 주문번호, 금액 등)는 영문·숫자이므로 변환해도 검증 결과는 같습니다.
- 가맹점 DB·파일이 EUC-KR이라면 변환 구문을 빼고 기존 방식대로 저장하세요.

## 언어별 주의사항

응답 본문은 `OK` 두 글자만 있어야 합니다. 샘플은 아래 사항을 반영해 두었으니, 가맹점 코드로 옮길 때도 유지하세요.

### PHP

- `display_errors`를 끄고 있습니다. 경고나 오류 메시지가 화면에 출력되면 `OK` 응답이 깨집니다.
- `$_POST` 값은 EUC-KR 바이트 그대로 들어오므로, 파라미터를 읽기 전에 모든 값을 `iconv("CP949", "UTF-8", ...)`로 변환합니다.
- `<?php` 앞이나 `?>` 뒤에 공백·빈 줄을 두지 마세요.

### JSP

- `trimDirectiveWhitespaces="true"`로 지시어 뒤 줄바꿈이 응답에 붙지 않게 했습니다.
- `out.println`이 아니라 `out.print`를 사용합니다. `println`은 `OK` 뒤에 줄바꿈을 붙입니다.
- 파라미터를 읽기 전에 `request.setCharacterEncoding("MS949")`를 호출합니다. 이후 `getParameter()` 값은 유니코드 문자열이므로 UTF-8 DB에 그대로 저장할 수 있습니다.

### ASP.NET

- `PaynowBiz_Noti.aspx` 파일은 끝에 줄바꿈이 없습니다. 줄바꿈이 있으면 `OK` 뒤에 붙어 출력됩니다.
- `Request.Form`을 읽기 전에 `Request.ContentEncoding`을 949(CP949)로 지정하고, 응답은 `Response.ContentEncoding = Encoding.UTF8`로 출력합니다.

### Classic ASP

- HMAC-SHA256 계산에 .NET Framework의 COM 개체(`System.Security.Cryptography.HMACSHA256`)를 사용합니다. 서버에 .NET Framework 3.5 기능이 설치되어 있어야 합니다.
- `Response.CodePage = 949`로 EUC-KR 파라미터를 읽은 뒤, `Response.CodePage = 65001`, `Response.CharSet = "utf-8"`로 전환해 이후 처리·출력을 UTF-8로 합니다. 한글이 깨지면 `Session.CodePage = 949`도 함께 지정하세요.
- UTF-8 DB에 저장할 때는 DB 연결(드라이버) 설정도 UTF-8인지 확인하세요.

## 응답 메시지

| 상황 | 출력 |
|---|---|
| 노티 전송 IP가 아님 | `접근IP {접속IP} 는 토스페이먼츠 노티전송 IP가 아닙니다` |
| 검증 실패 | `노티 수신 페이지 hashdata 검증에 실패하였습니다.` |
| 상점 처리 성공 (결제 성공·실패 모두) | `OK` |

결제가 실패한 노티(`respcode`가 `0000`이 아님)도 가맹점이 정상적으로 기록했다면 `OK`를 응답합니다.
