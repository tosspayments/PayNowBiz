# 페이나우비즈 연동 샘플

언어별 폴더 아래 기능별 폴더가 있고, 기능별 폴더마다 zip 파일이 하나씩 있습니다.

```text
Samples/
└── <언어>/
    └── <기능>/
        ├── README.md
        └── paynowbiz-<언어>-<기능>.zip
```

| 기능 | 폴더 | 문서 |
|---|---|---|
| 노티 수신 | `noti` | [노티 수신 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/noti/samples.html) |
| 가맹점 API V2 | `api` | [가맹점 API V2 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/api/samples.html) |
| 앱투앱·웹투앱 | `app2app` | [앱투앱·웹투앱 샘플](https://tosspayments.github.io/PayNowBiz/PaynowBiz-Docs-Kr/a2a/samples.html) |

| 언어 | 폴더 | 노티 수신 | 가맹점 API | 앱투앱·웹투앱 |
|---|---|---|---|---|
| PHP | `php` | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/php/noti/paynowbiz-php-noti.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/php/api/paynowbiz-php-api.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/php/app2app/paynowbiz-php-app2app.zip) |
| Java (JSP) | `java` | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/java/noti/paynowbiz-java-noti.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/java/api/paynowbiz-java-api.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/java/app2app/paynowbiz-java-app2app.zip) |
| ASP.NET (C#) | `dotnet` | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/dotnet/noti/paynowbiz-dotnet-noti.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/dotnet/api/paynowbiz-dotnet-api.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/dotnet/app2app/paynowbiz-dotnet-app2app.zip) |
| Classic ASP | `asp` | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/asp/noti/paynowbiz-asp-noti.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/asp/api/paynowbiz-asp-api.zip) | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/asp/app2app/paynowbiz-asp-app2app.zip) |
| Node.js | `nodejs` | - | - | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/nodejs/app2app/paynowbiz-nodejs-app2app.zip) |
| Python | `python` | - | - | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/python/app2app/paynowbiz-python-app2app.zip) |
| Android · Java | `android-java` | - | - | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/android-java/app2app/paynowbiz-android-java-app2app.zip) |
| Android · Kotlin | `android-kotlin` | - | - | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/android-kotlin/app2app/paynowbiz-android-kotlin-app2app.zip) |
| iOS · Swift | `ios-swift` | - | - | [zip](https://github.com/tosspayments/PayNowBiz/raw/main/Samples/ios-swift/app2app/paynowbiz-ios-swift-app2app.zip) |

샘플의 상점 ID, certkey, mertkey는 비어 있습니다. 실제 값은 가맹점 서버 파일에만 넣고 저장소에 올리지 마세요.

- mertkey : [토스페이먼츠 개발자센터](https://developers.tosspayments.com)에서 확인할 수 있습니다.
- certkey, apikey : 토스페이먼츠 고객센터 또는 영업담당자를 통해 확인할 수 있습니다.
