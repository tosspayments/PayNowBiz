<?php
/*
 * 페이나우비즈 API V2 샘플 - 정산내역 조회 (settlements)
 */
require_once "./paynowbiz_api.php";

// 요청 평문 (JSON)
$param = array(
	"reqid" => paynowbiz_reqid(),
	"certkey" => PAYNOWBIZ_CERTKEY,
	"startdt" => $_POST["startdt"],
	"enddt" => $_POST["enddt"],
	"oid" => $_POST["oid"],
	"tid" => $_POST["tid"],
	"userid" => $_POST["userid"],
	"shop_oid" => $_POST["shop_oid"]
);

// data 암호화(JWE) 후 API 호출
$result = paynowbiz_api("settlements", json_encode($param));

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200이면 result.result에 내역이 배열로 옵니다.
// 한 번에 180일, 1만 건까지 조회합니다.
header("Content-Type: application/json; charset=utf-8");
echo $result;
