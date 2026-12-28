<%@ Language="VBScript" CodePage="65001" %><!-- #include file="paynowbiz_api.asp" --><%
'
' 페이나우비즈 API V2 샘플 - 상품 관리 (goods)
'
Dim json, result

' 요청 평문 (JSON)
' 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 이스케이프해서 넣으세요.
json = "{" _
    & """reqid"":""" & PNB_Reqid() & """," _
    & """certkey"":""" & PAYNOWBIZ_CERTKEY & """," _
    & """list"":[{" _
    & """no"":""" & Request.Form("no") & """," _
    & """name"":""" & Request.Form("name") & """," _
    & """price"":""" & Request.Form("price") & """," _
    & """visible"":""" & Request.Form("visible") & """," _
    & """taxfree"":""" & Request.Form("taxfree") & """," _
    & """group1"":""" & Request.Form("group1") & """," _
    & """group2"":""" & Request.Form("group2") & """," _
    & """group3"":""" & Request.Form("group3") & """," _
    & """medictype"":""" & Request.Form("medictype") & """" _
    & "}]" _
    & "}"

' data 암호화(JWE) 후 API 호출
result = PaynowBizApi("goods", json)

' 응답 (JSON)
' 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
' 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
Response.ContentType = "application/json"
Response.CharSet = "utf-8"
Response.Write result
%>