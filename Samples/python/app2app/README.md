# 페이나우비즈 앱투앱·웹투앱 샘플 (Python)

[앱투앱·웹투앱 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/a2a/samples.html) 문서의 Python 샘플입니다.

## 받기

- [paynowbiz-python-app2app.zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/python/app2app/paynowbiz-python-app2app.zip)

## 파일

```text
paynowbiz-python-app2app/pay.html
paynowbiz-python-app2app/paynowbiz_app.py
paynowbiz-python-app2app/requirements.txt
paynowbiz-python-app2app/server.py
```

## 적용

1. `pip install -r requirements.txt` 후 `python server.py`로 실행하고 `http://127.0.0.1:8000/pay.html`을 엽니다.
2. 설정 : `paynowbiz_app.py`의 `MERTID`, `CERTKEY`
   - certkey는 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
3. 자세한 내용은 [문서](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/a2a/samples.html)를 참고하세요.
