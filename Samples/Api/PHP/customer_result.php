<?php
/*
 * 페이나우비즈 API V2 샘플 - 거래처(고객) 관리 (customer)
 */
require_once "./paynowbiz_api.php";

// 요청 평문 (JSON)
$param = array(
	"reqid" => paynowbiz_reqid(),
	"certkey" => PAYNOWBIZ_CERTKEY,
	"app2appyn" => $_POST["app2appyn"],
	"list" => array(array(
		"userid" => $_POST["userid"],
		"custcode" => $_POST["custcode"],
		"custphone" => $_POST["custphone"],
		"custname" => $_POST["custname"],
		"useyn" => $_POST["useyn"],
		"custaddress1" => $_POST["custaddress1"],
		"custaddress2" => $_POST["custaddress2"],
		"custzip" => $_POST["custzip"],
		"businessno" => $_POST["businessno"],
		"custfax" => $_POST["custfax"],
		"custemail" => $_POST["custemail"],
		"chgcustphone" => $_POST["chgcustphone"],
		"bigo" => $_POST["bigo"]
	))
);

// data 암호화(JWE) 후 API 호출
$result = paynowbiz_api("customer", json_encode($param));

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
// 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
header("Content-Type: application/json; charset=utf-8");
echo $result;
