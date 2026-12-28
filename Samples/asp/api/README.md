# 페이나우비즈 가맹점 API V2 샘플 (Classic ASP)

[가맹점 API V2 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html) 문서의 Classic ASP 샘플입니다.

## 받기

- [paynowbiz-asp-api.zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/asp/api/paynowbiz-asp-api.zip)

## 파일

```text
paynowbiz-asp-api/branch_req.html
paynowbiz-asp-api/branch_result.asp
paynowbiz-asp-api/cancel_req.html
paynowbiz-asp-api/cancel_result.asp
paynowbiz-asp-api/customer_req.html
paynowbiz-asp-api/customer_result.asp
paynowbiz-asp-api/goods_req.html
paynowbiz-asp-api/goods_result.asp
paynowbiz-asp-api/index.html
paynowbiz-asp-api/member_req.html
paynowbiz-asp-api/member_result.asp
paynowbiz-asp-api/partcancel_req.html
paynowbiz-asp-api/partcancel_result.asp
paynowbiz-asp-api/payments_req.html
paynowbiz-asp-api/payments_result.asp
paynowbiz-asp-api/paynowbiz_api.asp
paynowbiz-asp-api/settlements_req.html
paynowbiz-asp-api/settlements_result.asp
paynowbiz-asp-api/shopoid_cancel_req.html
paynowbiz-asp-api/shopoid_cancel_result.asp
```

## 적용

1. IIS에 올리고 Classic ASP를 사용하도록 설정합니다.
2. 설정 : `paynowbiz_api.asp`의 `PAYNOWBIZ_MERTID`, `PAYNOWBIZ_CERTKEY`
   - certkey는 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
3. 자세한 내용은 [문서](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html)를 참고하세요.
