<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>个人信息</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:600px;margin:20px auto;padding:0 20px;">
<h2>个人信息</h2>
<div style="background:#fff;padding:24px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<table style="width:100%;">
<tr><td style="padding:8px;color:#666;width:100px;">工号</td><td>${teacher.username}</td></tr>
<tr><td style="padding:8px;color:#666;">姓名</td><td>${teacher.name}</td></tr>
<tr><td style="padding:8px;color:#666;">职称</td><td>${teacher.title}</td></tr>
<tr><td style="padding:8px;color:#666;">学院</td><td>${teacher.collegeName}</td></tr>
<tr><td style="padding:8px;color:#666;">手机</td><td>${teacher.phone}</td></tr></table>
<h3 style="margin-top:20px;">编辑信息</h3>
<form method="POST"><div style="margin-bottom:10px;"><label>手机</label><input name="phone" value="${teacher.phone}" style="width:100%;padding:8px;border:1px solid #ddd;border-radius:6px;"></div>
<button type="submit" style="padding:8px 20px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;">保存</button></form></div></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
