<?php
/*
 * 페이나우비즈 API V2 샘플 - 상품 관리 (goods)
 */
require_once "./paynowbiz_api.php";

// 요청 평문 (JSON)
$param = array(
	"reqid" => paynowbiz_reqid(),
	"certkey" => PAYNOWBIZ_CERTKEY,
	"list" => array(array(
		"no" => $_POST["no"],
		"name" => $_POST["name"],
		"price" => $_POST["price"],
		"visible" => $_POST["visible"],
		"taxfree" => $_POST["taxfree"],
		"group1" => $_POST["group1"],
		"group2" => $_POST["group2"],
		"group3" => $_POST["group3"],
		"medictype" => $_POST["medictype"]
	))
);

// data 암호화(JWE) 후 API 호출
$result = paynowbiz_api("goods", json_encode($param));

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
// 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
header("Content-Type: application/json; charset=utf-8");
echo $result;
