# 페이나우비즈 연동 가이드

페이나우비즈(PaynowBiz) 연동에 필요한 규격과 샘플을 안내합니다.

## 시작하기

- [노티 수신 서비스 개요](noti/overview.md) — 노티 수신의 흐름, 통신 방식, 재전송 정책, 등록 방법
- [방화벽 및 IP 정보](noti/network.md) — 노티 전송 IP와 방화벽 설정

## 노티 수신

- [노티 파라미터](noti/parameters.md) — 승인, 취소, 예약취소, 부분취소 노티의 파라미터
- [hashdata3 검증](noti/hashdata.md) — HMAC-SHA256 검증값 계산과 검증 방법
- [노티 수신 샘플](noti/samples.md) — PHP, JSP, ASP.NET, Classic ASP 샘플 구성과 설정
- [현금결제와 주문번호](noti/notes.md) — 현금결제·현금영수증 노티, 주문번호(oid) 안내

## 공통 규격

- [결제 관련 코드](common/codes.md) — 결제수단 코드

## 문의

- 이메일 : techsupport@tosspayments.com

## 변경 이력

| 버전 | 날짜 | 내용 |
|---|---|---|
| 3.0.0 | 2026-12-28 | 노티 검증값 hashdata3(HMAC-SHA256) 추가, 노티 전송 IP 확인 추가, Classic ASP 샘플 추가, 웹 문서로 전환 |
| 2.0.2 | - | 기존 문서(PayNowBiz 노티 수신 가이드) |
