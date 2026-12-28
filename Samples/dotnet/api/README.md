# 페이나우비즈 가맹점 API V2 샘플 (ASP.NET (C#))

[가맹점 API V2 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html) 문서의 ASP.NET (C#) 샘플입니다.

## 받기

- [paynowbiz-dotnet-api.zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/dotnet/api/paynowbiz-dotnet-api.zip)

## 파일

```text
paynowbiz-dotnet-api/App_Code/PaynowBizApi.cs
paynowbiz-dotnet-api/branch_req.html
paynowbiz-dotnet-api/branch_result.aspx
paynowbiz-dotnet-api/cancel_req.html
paynowbiz-dotnet-api/cancel_result.aspx
paynowbiz-dotnet-api/customer_req.html
paynowbiz-dotnet-api/customer_result.aspx
paynowbiz-dotnet-api/goods_req.html
paynowbiz-dotnet-api/goods_result.aspx
paynowbiz-dotnet-api/index.html
paynowbiz-dotnet-api/member_req.html
paynowbiz-dotnet-api/member_result.aspx
paynowbiz-dotnet-api/partcancel_req.html
paynowbiz-dotnet-api/partcancel_result.aspx
paynowbiz-dotnet-api/payments_req.html
paynowbiz-dotnet-api/payments_result.aspx
paynowbiz-dotnet-api/settlements_req.html
paynowbiz-dotnet-api/settlements_result.aspx
paynowbiz-dotnet-api/shopoid_cancel_req.html
paynowbiz-dotnet-api/shopoid_cancel_result.aspx
paynowbiz-dotnet-api/web.config
```

## 적용

1. IIS 웹 사이트(웹 사이트 프로젝트)로 올립니다. `App_Code`는 자동으로 컴파일됩니다.
2. 설정 : `App_Code/PaynowBizApi.cs`의 `MERTID`, `CERTKEY`
   - certkey는 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
3. 자세한 내용은 [문서](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html)를 참고하세요.
