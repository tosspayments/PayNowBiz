<%@ Language="VBScript" CodePage="65001" %><!-- #include file="paynowbiz_api.asp" --><%
'
' 페이나우비즈 API V2 샘플 - 부분취소 (partCancel)
'
Dim json, result

' 요청 평문 (JSON)
' 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 이스케이프해서 넣으세요.
json = "{" _
    & """reqid"":""" & PNB_Reqid() & """," _
    & """certkey"":""" & PAYNOWBIZ_CERTKEY & """," _
    & """type"":""" & Request.Form("type") & """," _
    & """cancelamount"":""" & Request.Form("cancelamount") & """," _
    & """cancelreason"":""" & Request.Form("cancelreason") & """," _
    & """oid"":""" & Request.Form("oid") & """," _
    & """shop_oid"":""" & Request.Form("shop_oid") & """," _
    & """tid"":""" & Request.Form("tid") & """" _
    & "}"

' data 암호화(JWE) 후 API 호출
result = PaynowBizApi("partCancel", json)

' 응답 (JSON)
' 취소 성공은 result.status가 200이고 result.result.code가 0000인 경우입니다.
' 취소 요청에 이미 쓴 reqid를 다시 보내면 거절됩니다. (취소가 실패한 요청의 reqid는 다시 쓸 수 있습니다)
Response.ContentType = "application/json"
Response.CharSet = "utf-8"
Response.Write result
%>