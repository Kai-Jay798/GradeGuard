<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>专业管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:800px;margin:20px auto;padding:0 20px;">
<h2>📋 专业管理</h2>
<form method="POST" action="${pageContext.request.contextPath}/admin/major/save" style="background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-bottom:16px;display:flex;gap:8px;">
<input name="majorName" placeholder="专业名称" required style="flex:1;padding:8px;border:1px solid #ddd;border-radius:4px;">
<select name="collegeId" style="padding:8px;border:1px solid #ddd;border-radius:4px;"><c:forEach items="${colleges}" var="c"><option value="${c.collegeId}">${c.collegeName}</option></c:forEach></select>
<button type="submit" style="padding:8px 20px;background:#1a73e8;color:#fff;border:none;border-radius:4px;">添加</button></form>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:10px;">ID</th><th>专业名称</th><th>学院</th><th>操作</th></tr>
<c:forEach items="${majors}" var="m"><tr style="border-bottom:1px solid #eee;"><td style="padding:10px;">${m.majorId}</td><td>${m.majorName}</td><td>${m.collegeName}</td>
<td><a href="${pageContext.request.contextPath}/admin/major/delete/${m.majorId}" onclick="return confirm('确认删除？')" style="color:#c5221f;">删除</a></td></tr></c:forEach></table>
<a href="${pageContext.request.contextPath}/admin/dashboard" style="display:inline-block;margin-top:16px;color:#1a73e8;">← 返回</a></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
