<%@ page contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ include file="paynowbiz_app.jspf" %><%
/*
 * 페이나우비즈 앱투앱(웹투앱) 샘플 - 앱 호출 URL 만들기
 * pay.html에서 받은 값으로 호출 URL을 만들어 돌려줍니다.
 */
request.setCharacterEncoding("UTF-8");

out.print(paynowbizAppUrl(request.getParameterMap()));
%>