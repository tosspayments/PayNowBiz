# 페이나우비즈 보안 강화 연동 가이드

토스페이먼츠는 페이나우비즈 결제의 보안 강화를 위해 2026년 12월부터 2027년 5월까지 단계적으로 연동 방식을 변경합니다.
이 저장소에는 가맹점이 연동 소스를 수정할 때 필요한 상세 가이드와 예제 코드를 정리했습니다.

## 적용 일정

| 작업 | 대상 | 적용 기한 | 상세 가이드 |
|---|---|---|---|
| 페이나우비즈 앱 신규 버전 업데이트 | 페이나우비즈 앱을 사용하는 모든 가맹점 | 2027년 1월 말 | 안내 메일 참고 |
| ① nonce·timestamp 추가, hmac 생성 방식 변경 | APP(Web) to APP 연동 가맹점 | **2027년 2월 말** | [app-to-app-hmac-nonce.md](docs/app-to-app-hmac-nonce.md) |
| ② data 암호화 방식 변경 | APP(Web) to APP 연동 가맹점 | 2027년 4월 말 | [app-to-app-encryption.md](docs/app-to-app-encryption.md) (2027년 1월 공개 예정) |
| ③ API(v1) 요청 data 암호화 방식 변경 | 페이나우비즈 API(v1) 연동 가맹점 | 2027년 4월 말 | [api-v1-encryption.md](docs/api-v1-encryption.md) (2027년 1월 공개 예정) |
| ④ 노티 hashdata 검증 방식 변경 | 노티(결과 통보) 수신 가맹점 | 2027년 5월 말 | [noti-hashdata.md](docs/noti-hashdata.md) (2027년 1월 공개 예정) |

## 연동 방식별 해당 작업

| 연동 방식 | 앱 업데이트 | ① | ② | ③ | ④ |
|---|:---:|:---:|:---:|:---:|:---:|
| 페이나우비즈 앱만 사용 (APP 단독) | ● | | | | |
| APP(Web) to APP 연동 (`paynow://`, `paynowauth://` 호출) | ● | ● | ● | | |
| 페이나우비즈 API(v1) 연동 | | | | ● | |
| 노티(결과 통보) 수신 | | | | | ● |

여러 방식을 함께 사용하는 경우 해당하는 작업을 모두 적용해야 합니다. 예를 들어 APP(Web) to APP 연동과 노티 수신을 함께 사용하면 앱 업데이트, ①, ②, ④가 해당합니다.

## 저장소 구성

```
docs/
  app-to-app-hmac-nonce.md    ① nonce·timestamp 추가, hmac 생성 방식 변경 (APP(Web) to APP)
  app-to-app-encryption.md    ② data 암호화 방식 변경 (APP(Web) to APP)
  api-v1-encryption.md        ③ API(v1) 요청 data 암호화 방식 변경
  noti-hashdata.md            ④ 노티 hashdata 검증 방식 변경
examples/
  app-to-app-hmac/            ① hmac·nonce·timestamp 생성 예제 (Java, PHP, Python, Node.js)
spec/
  paynowbiz-app-to-app-guide-hmac-nonce-timestamp.pdf   APP(Web) to APP 연동 규격서
```

## 문의

- 이메일: techsupport@tosspayments.com

## 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-12-14 | 최초 작성 (① 상세 가이드, ②③④ 사전 안내) |
| 2026-12-15 | ②③ apikey 불필요 문구 보완, RSA-OAEP 규격은 1월 안내로 명시, ③ API 도메인 변경 예정 추가 |
