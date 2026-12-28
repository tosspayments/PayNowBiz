<?php
/*
 * 페이나우비즈 API V2 샘플 - 지점 관리 (branch)
 */
require_once "./paynowbiz_api.php";

// 요청 평문 (JSON)
$param = array(
	"reqid" => paynowbiz_reqid(),
	"certkey" => PAYNOWBIZ_CERTKEY,
	"app2appyn" => $_POST["app2appyn"],
	"list" => array(array(
		"branchid" => $_POST["branchid"],
		"branchnm" => $_POST["branchnm"],
		"userphone" => $_POST["userphone"],
		"usernm" => $_POST["usernm"],
		"validyn" => $_POST["validyn"],
		"userpw" => $_POST["userpw"],
		"branchaddress1" => $_POST["branchaddress1"],
		"branchaddress2" => $_POST["branchaddress2"],
		"branchzip" => $_POST["branchzip"],
		"branchtel" => $_POST["branchtel"]
	))
);

// data 암호화(JWE) 후 API 호출
$result = paynowbiz_api("branch", json_encode($param));

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
// 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
header("Content-Type: application/json; charset=utf-8");
echo $result;
