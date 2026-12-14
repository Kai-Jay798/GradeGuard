<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>班级管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:900px;margin:20px auto;padding:0 20px;">
<h2>👥 班级管理</h2>
<form method="POST" action="${pageContext.request.contextPath}/admin/class/save" style="background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-bottom:16px;display:flex;gap:8px;">
<input name="className" placeholder="班级名称" required style="flex:1;padding:8px;border:1px solid #ddd;border-radius:4px;">
<input name="gradeYear" placeholder="入学年份" type="number" value="2023" style="padding:8px;border:1px solid #ddd;border-radius:4px;width:100px;">
<select name="majorId" style="padding:8px;border:1px solid #ddd;border-radius:4px;"><c:forEach items="${majors}" var="m"><option value="${m.majorId}">${m.majorName}(${m.collegeName})</option></c:forEach></select>
<button type="submit" style="padding:8px 20px;background:#1a73e8;color:#fff;border:none;border-radius:4px;">添加</button></form>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:10px;">ID</th><th>班级</th><th>专业</th><th>学院</th><th>入学年份</th><th>操作</th></tr>
<c:forEach items="${classes}" var="c"><tr style="border-bottom:1px solid #eee;"><td style="padding:10px;">${c.classId}</td><td>${c.className}</td><td>${c.majorName}</td><td>${c.collegeName}</td><td>${c.gradeYear}</td>
<td><a href="${pageContext.request.contextPath}/admin/class/delete/${c.classId}" onclick="return confirm('确认删除？')" style="color:#c5221f;">删除</a></td></tr></c:forEach></table>
<a href="${pageContext.request.contextPath}/admin/dashboard" style="display:inline-block;margin-top:16px;color:#1a73e8;">← 返回</a></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
