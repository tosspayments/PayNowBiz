<?php
/*
 * 페이나우비즈 앱투앱(웹투앱) 샘플 - 앱 호출 URL 만들기
 * pay.html에서 받은 값으로 호출 URL을 만들어 돌려줍니다.
 */
require_once "./paynowbiz_app.php";

header("Content-Type: text/plain; charset=utf-8");
echo paynowbiz_app_url($_POST);
