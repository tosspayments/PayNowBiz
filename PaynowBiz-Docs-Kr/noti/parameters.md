# 노티 파라미터

노티 종류별로 전송되는 파라미터입니다. 값은 EUC-KR로 URL 인코딩되어 전송됩니다.

| 노티 | 구분 방법 |
|---|---|
| [승인](#approval) | `cancelDate`가 없습니다. |
| [취소](#cancel) | `cancelDate`가 있습니다. |
| [예약취소](#reserved-cancel) | `cancelDate`가 있습니다. 당일 취소가 불가해 예약된 취소가 배치로 완료된 시점에 전송됩니다. |
| [부분취소](#partial-cancel) | `cancelDate`와 `partical_amount`가 있습니다. |

> 파라미터 이름 `partical_reason`, `partical_amount`는 철자가 `partial`이 아니라 `partical`입니다. 전송되는 이름 그대로 사용하세요.

<a id="approval"></a>

## 승인

| 파라미터 | 설명 | 예시 | 길이(byte) |
|---|---|---|---|
| `msgtype` | 전문객체타입 (카드 인증·승인 응답 : `GMC`) | `GMC` | 10 |
| `paytype` | 결제수단. [결제수단 코드](../common/codes.md) 참고 | `SC0010` | 20 |
| `transaction` | 토스페이먼츠 거래번호 | `KGCC02018072010093150683` | 30 |
| `mid` | 상점아이디 | `KGCC004off` | 20 |
| `oid` | 페이나우비즈 주문번호. [주문번호 안내](notes.md#oid) 참고 | `KGC180720100927497` | 64 |
| `amount` | 결제금액 | `1000` | 20 |
| `respmsg` | 응답메시지 | `결제성공` | 160 |
| `respcode` | 응답코드. `0000`은 성공, 그 외는 실패 | `0000` | 10 |
| `paydate` | 결제일시 (yyyyMMddHHmmss) | `20180720100931` | 20 |
| `buyer` | 구매자 | `AUTH` | 30 |
| `productinfo` | 상품명 | `신발` | 200 |
| `buyerssn` | 구매자 주민번호 (암호화) | | 20 |
| `buyerid` | 구매자 ID | `KC2_sbline` | 30 |
| `buyeraddress` | 구매자 주소 | | 200 |
| `buyerphone` | 구매자 전화번호 | | 20 |
| `buyeremail` | 구매자 이메일 | | 120 |
| `receiver` | 수취인 | | 30 |
| `receiverphone` | 수취인 전화번호 | | 20 |
| `deliveryinfo` | 배송정보 | | 100 |
| `producttype` | 상품구분 | | 100 |
| `productcode` | 상품코드 | | 10 |
| `useescrow` | 에스크로 사용 여부 | | 10 |
| `usafe_poli_no` | | | 10 |
| `cash_receipt_use` | 현금영수증 발급 종류 | `소득공제`, `지출증빙` | |
| `currency` | 결제 화폐 코드 | `410` | 3 |
| `financecode` | 금융기관(카드사) 코드 | `41100` | 10 |
| `financename` | 금융기관(카드사) 이름 | `신한카드` | 20 |
| `authnumber` | 승인번호 (신용카드 승인번호, 현금영수증 승인번호) | `33030049` | 10 |
| `cardnumber` | 카드번호 (마스킹) | `451842******6709` | 20 |
| `cardexp` | 카드 유효기간 (마스킹) | `****` | 4 |
| `cardperiod` | 할부개월수 | `0` | 2 |
| `nointerestflag` | 무이자할부 여부 (`0` : 일반, `1` : 무이자) | `0` | 2 |
| `exchangerate` | 환율 | `1` | 10 |
| `transamount` | 거래금액 | `1000` | 20 |
| `customparam` | 기타 정보. 아래 [customparam](#customparam) 참고 | | 1000 |
| `hashdata` | 기존 검증값. transaction + mid + oid + paydate + mertkey의 MD5 해시 | `5edc6191a4ef572a0b11782958210597` | 200 |
| `hashdata2` | 기존 검증값. transaction + mid + oid + paydate + respcode + amount + mertkey의 MD5 해시 | `56dbff7ecb33c15f315397a5e6046c82` | 200 |
| `hashdata3` | **검증값.** HMAC-SHA256 결과의 소문자 16진수. [hashdata3 검증](hashdata.md) 참고 | `171fd7e5c7c935f5855ec9366e5c3923027e23672528bbbd421b0d05c302f241` | 64 |

<a id="customparam"></a>

### customparam

결제 요청 시 넘긴 예약필드 값과 스마트팜 고객 정보가 `^`로 구분되어 전달됩니다.

```text
customparam=reserve1=0000144120^reserve2=...^reserve3=111^reserve4=1100^reserve5=2031^tradecode=0000144120^tradename=엘지약국
```

| 항목 | 설명 |
|---|---|
| `reserve1` ~ `reserve5` | 결제 요청 시 넘긴 예약필드(`reserved1` ~ `reserved5`) 값 |
| `tradecode` | 고객코드. 스마트팜 기능(고객관리)을 이용하고 인증 앱으로 결제한 경우에만 전달됩니다. |
| `tradename` | 고객명. 조건은 `tradecode`와 같습니다. |
| `custcode` | 고객코드. 스마트팜 기능을 이용하고 미인증 앱(키인)으로 결제한 경우 `tradecode` 대신 전달됩니다. |

<a id="cancel"></a>

## 취소

| 파라미터 | 설명 | 예시 | 길이(byte) |
|---|---|---|---|
| `msgtype` | 전문객체타입 (앱투앱 취소 : `GMC`, 상점관리자 취소 : `MMC`) | `MMC` | 10 |
| `paytype` | 결제수단. [결제수단 코드](../common/codes.md) 참고 | `SC0010` | 20 |
| `transaction` | 토스페이먼츠 거래번호 | `KGCC02018072010093150683` | 30 |
| `mid` | 상점아이디 | `KGCC004off` | 20 |
| `respmsg` | 응답메시지 | `취소성공` | 160 |
| `respcode` | 응답코드. `0000`은 취소 성공, 그 외는 취소 실패 | `0000` | 10 |
| `oid` | 페이나우비즈 주문번호. [주문번호 안내](notes.md#oid) 참고 | `KGC180720100927497` | 64 |
| `hashdata` | 기존 검증값. transaction + mid + oid + paytype + mertkey의 MD5 해시 | `5edc6191a4ef572a0b11782958210597` | 200 |
| `hashdata2` | 기존 검증값. transaction + mid + oid + paytype + respcode + mertkey의 MD5 해시 | `56dbff7ecb33c15f315397a5e6046c82` | 200 |
| `hashdata3` | **검증값.** [hashdata3 검증](hashdata.md) 참고 | `82a6836fd025f0b7757b2da5bc7ec0087c5986cc4804625dd86e79c4e3f42eeb` | 64 |
| `reserved3` | 결제 시 사용된 sfano 값 | `KGC12345678` | 20 |
| `cancelDate` | 취소일시 (yyyyMMddHHmmss) | `20190702094557` | 20 |

<a id="reserved-cancel"></a>

## 예약취소

당일 취소가 불가해 예약된 취소가 배치로 완료된 시점에 전송됩니다. 파라미터는 [취소](#cancel)와 같고, `msgtype`은 `MMC`, `paytype`은 `SC0010`(신용카드) 또는 `SC0030`(퀵계좌이체)입니다.

<a id="partial-cancel"></a>

## 부분취소

[취소](#cancel) 파라미터에 아래 두 항목이 더해집니다. `msgtype`은 `MMC`, `paytype`은 `SC0010` 또는 `SC0030`입니다.

| 파라미터 | 설명 | 예시 | 길이(byte) |
|---|---|---|---|
| `partical_reason` | 부분취소 사유 | `테스트 사유` | 200 |
| `partical_amount` | 부분취소 금액 | `1500` | 20 |

부분취소 노티의 `hashdata3`는 원문 끝에 `partical_amount`가 붙습니다. 기존 `hashdata`, `hashdata2`는 취소와 같은 방식입니다.
