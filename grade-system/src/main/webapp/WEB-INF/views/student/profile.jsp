<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="UTF-8"><title>个人信息</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:600px;margin:20px auto;padding:0 20px;">
<h2>个人信息</h2>
<div style="background:#fff;padding:24px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<table style="width:100%;"><tr><td style="padding:8px;color:#666;width:100px;">学号</td><td>${student.studentNo}</td></tr>
<tr><td style="padding:8px;color:#666;">姓名</td><td>${student.name}</td></tr>
<tr><td style="padding:8px;color:#666;">性别</td><td>${student.gender=='M'?'男':'女'}</td></tr>
<tr><td style="padding:8px;color:#666;">班级</td><td>${student.className}</td></tr>
<tr><td style="padding:8px;color:#666;">专业</td><td>${student.majorName}</td></tr>
<tr><td style="padding:8px;color:#666;">学院</td><td>${student.collegeName}</td></tr></table>
<h3 style="margin-top:24px;">编辑联系方式</h3>
<form method="POST"><div style="margin-bottom:10px;"><label>手机</label><input name="phone" value="${student.phone}" style="width:100%;padding:8px;border:1px solid #ddd;border-radius:6px;"></div>
<div style="margin-bottom:10px;"><label>邮箱</label><input name="email" value="${student.email}" style="width:100%;padding:8px;border:1px solid #ddd;border-radius:6px;"></div>
<button type="submit" style="padding:8px 20px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;">保存</button></form>
</div></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
