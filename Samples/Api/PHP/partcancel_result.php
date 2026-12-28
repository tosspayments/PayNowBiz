<?php
/*
 * 페이나우비즈 API V2 샘플 - 부분취소 (partCancel)
 */
require_once "./paynowbiz_api.php";

// 요청 평문 (JSON)
$param = array(
	"reqid" => paynowbiz_reqid(),
	"certkey" => PAYNOWBIZ_CERTKEY,
	"type" => $_POST["type"],
	"cancelamount" => $_POST["cancelamount"],
	"cancelreason" => $_POST["cancelreason"],
	"oid" => $_POST["oid"],
	"shop_oid" => $_POST["shop_oid"],
	"tid" => $_POST["tid"]
);

// data 암호화(JWE) 후 API 호출
$result = paynowbiz_api("partCancel", json_encode($param));

// 응답 (JSON)
// 취소 성공은 result.status가 200이고 result.result.code가 0000인 경우입니다.
// 취소 요청에 이미 쓴 reqid를 다시 보내면 거절됩니다. (취소가 실패한 요청의 reqid는 다시 쓸 수 있습니다)
header("Content-Type: application/json; charset=utf-8");
echo $result;
