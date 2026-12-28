# 페이나우비즈 가맹점 API V2 샘플 (PHP)

[가맹점 API V2 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html) 문서의 PHP 샘플입니다.

## 받기

- [paynowbiz-php-api.zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/php/api/paynowbiz-php-api.zip)

## 파일

```text
paynowbiz-php-api/branch_req.html
paynowbiz-php-api/branch_result.php
paynowbiz-php-api/cancel_req.html
paynowbiz-php-api/cancel_result.php
paynowbiz-php-api/customer_req.html
paynowbiz-php-api/customer_result.php
paynowbiz-php-api/goods_req.html
paynowbiz-php-api/goods_result.php
paynowbiz-php-api/index.html
paynowbiz-php-api/member_req.html
paynowbiz-php-api/member_result.php
paynowbiz-php-api/partcancel_req.html
paynowbiz-php-api/partcancel_result.php
paynowbiz-php-api/payments_req.html
paynowbiz-php-api/payments_result.php
paynowbiz-php-api/paynowbiz_api.php
paynowbiz-php-api/settlements_req.html
paynowbiz-php-api/settlements_result.php
paynowbiz-php-api/shopoid_cancel_req.html
paynowbiz-php-api/shopoid_cancel_result.php
```

## 적용

1. 웹 서버(Apache, Nginx + PHP-FPM 등)의 문서 경로에 올립니다.
2. 설정 : `paynowbiz_api.php`의 `PAYNOWBIZ_MERTID`, `PAYNOWBIZ_CERTKEY`
   - certkey는 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
3. 자세한 내용은 [문서](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html)를 참고하세요.
