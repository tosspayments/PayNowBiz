<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ include file="paynowbiz_api.jspf" %><%
/*
 * 페이나우비즈 API V2 샘플 - 정산내역 조회 (settlements)
 */
request.setCharacterEncoding("UTF-8");

// 요청 평문 (JSON)
// 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
String json = "{"
    + "\"reqid\":\"" + paynowbizReqid() + "\","
    + "\"certkey\":\"" + PAYNOWBIZ_CERTKEY + "\","
    + "\"startdt\":\"" + request.getParameter("startdt") + "\","
    + "\"enddt\":\"" + request.getParameter("enddt") + "\","
    + "\"oid\":\"" + request.getParameter("oid") + "\","
    + "\"tid\":\"" + request.getParameter("tid") + "\","
    + "\"userid\":\"" + request.getParameter("userid") + "\","
    + "\"shop_oid\":\"" + request.getParameter("shop_oid") + "\""
    + "}";

// data 암호화(JWE) 후 API 호출
String result = paynowbizApi("settlements", json);

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200이면 result.result에 내역이 배열로 옵니다.
// 한 번에 180일, 1만 건까지 조회합니다.
out.print(result);
%>