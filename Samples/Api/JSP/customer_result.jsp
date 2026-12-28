<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ include file="paynowbiz_api.jspf" %><%
/*
 * 페이나우비즈 API V2 샘플 - 거래처(고객) 관리 (customer)
 */
request.setCharacterEncoding("UTF-8");

// 요청 평문 (JSON)
// 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
String json = "{"
    + "\"reqid\":\"" + paynowbizReqid() + "\","
    + "\"certkey\":\"" + PAYNOWBIZ_CERTKEY + "\","
    + "\"app2appyn\":\"" + request.getParameter("app2appyn") + "\","
    + "\"list\":[{"
    + "\"userid\":\"" + request.getParameter("userid") + "\","
    + "\"custcode\":\"" + request.getParameter("custcode") + "\","
    + "\"custphone\":\"" + request.getParameter("custphone") + "\","
    + "\"custname\":\"" + request.getParameter("custname") + "\","
    + "\"useyn\":\"" + request.getParameter("useyn") + "\","
    + "\"custaddress1\":\"" + request.getParameter("custaddress1") + "\","
    + "\"custaddress2\":\"" + request.getParameter("custaddress2") + "\","
    + "\"custzip\":\"" + request.getParameter("custzip") + "\","
    + "\"businessno\":\"" + request.getParameter("businessno") + "\","
    + "\"custfax\":\"" + request.getParameter("custfax") + "\","
    + "\"custemail\":\"" + request.getParameter("custemail") + "\","
    + "\"chgcustphone\":\"" + request.getParameter("chgcustphone") + "\","
    + "\"bigo\":\"" + request.getParameter("bigo") + "\""
    + "}]"
    + "}";

// data 암호화(JWE) 후 API 호출
String result = paynowbizApi("customer", json);

// 응답 (JSON)
// 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
// 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
out.print(result);
%>