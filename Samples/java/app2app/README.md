# 페이나우비즈 앱투앱·웹투앱 샘플 (Java (JSP))

[앱투앱·웹투앱 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/a2a/samples.html) 문서의 Java (JSP) 샘플입니다.

## 받기

- [paynowbiz-java-app2app.zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/java/app2app/paynowbiz-java-app2app.zip)

## 파일

```text
paynowbiz-java-app2app/WEB-INF/paynowbiz_app.jspf
paynowbiz-java-app2app/pay.html
paynowbiz-java-app2app/pay.jsp
```

## 적용

1. Tomcat 등 서블릿 컨테이너의 웹 애플리케이션 경로에 올립니다.
2. 설정 : `WEB-INF/paynowbiz_app.jspf`의 `PAYNOWBIZ_MERTID`, `PAYNOWBIZ_CERTKEY`. 이 파일은 외부에서 열리지 않도록 반드시 웹 애플리케이션 루트의 `WEB-INF` 아래에 두세요. 하위 폴더에 올리면 이 파일을 루트의 `WEB-INF`로 옮겨야 합니다.
   - certkey는 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
3. 자세한 내용은 [문서](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/a2a/samples.html)를 참고하세요.
