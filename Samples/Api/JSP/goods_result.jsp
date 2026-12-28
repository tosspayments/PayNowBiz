<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ include file="paynowbiz_api.jspf" %><%
/*
 * 페이나우비즈 API V2 샘플 - 상품 관리 (goods)
 */
request.setCharacterEncoding("UTF-8");

// 요청 평문 (JSON)
// 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
String json = "{"
    + "\"reqid\":\"" + paynowbizReqid() + "\","
    + "\"certkey\":\"" + PAYNOWBIZ_CERTKEY + "\","
    + "\"list\":[{"
    + "\"no\":\"" + request.getParameter("no") + "\","
    + "\"name\":\"" + request.getParameter("name") + "\","
    + "\"price\":\"" + request.getParameter("price") + "\","
    + "\"visible\":\"" + request.getParameter("visible") + "\","
    + "\"taxfree\":\"" + request.getParameter("taxfree") + "\","
    + "\"group1\":\"" + request.getParameter("group1") + "\","
    + "\"group2\":\"" + request.getParameter("group2") + "\","
    + "\"group3\":\"" + request.getParameter("group3") + "\","
    + "\"medictype\":\"" + request.getParameter("medictype") + "\""
    + "}]"
    + "}";

// data 암호화(JWE) 후 API 호출
String result = paynowbizApi("goods", json);

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
// 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
out.print(result);
%>