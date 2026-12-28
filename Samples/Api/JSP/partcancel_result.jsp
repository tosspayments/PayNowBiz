<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ include file="paynowbiz_api.jspf" %><%
/*
 * 페이나우비즈 API V2 샘플 - 부분취소 (partCancel)
 */
request.setCharacterEncoding("UTF-8");

// 요청 평문 (JSON)
// 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
String json = "{"
    + "\"reqid\":\"" + paynowbizReqid() + "\","
    + "\"certkey\":\"" + PAYNOWBIZ_CERTKEY + "\","
    + "\"type\":\"" + request.getParameter("type") + "\","
    + "\"cancelamount\":\"" + request.getParameter("cancelamount") + "\","
    + "\"cancelreason\":\"" + request.getParameter("cancelreason") + "\","
    + "\"oid\":\"" + request.getParameter("oid") + "\","
    + "\"shop_oid\":\"" + request.getParameter("shop_oid") + "\","
    + "\"tid\":\"" + request.getParameter("tid") + "\""
    + "}";

// data 암호화(JWE) 후 API 호출
String result = paynowbizApi("partCancel", json);

// 응답 (JSON)
// 취소 성공은 result.status가 200이고 result.result.code가 0000인 경우입니다.
// 취소 요청에 이미 쓴 reqid를 다시 보내면 거절됩니다. (취소가 실패한 요청의 reqid는 다시 쓸 수 있습니다)
out.print(result);
%>