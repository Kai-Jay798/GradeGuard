<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>教师管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:1000px;margin:20px auto;padding:0 20px;">
<h2>👨‍🏫 教师管理</h2>
<button onclick="showForm()" style="padding:8px 16px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;margin-bottom:12px;">+ 添加教师</button>
<div id="addForm" style="display:none;background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-bottom:16px;">
<h3>添加教师</h3>
<form method="POST" action="${pageContext.request.contextPath}/admin/teacher/save">
<input name="username" placeholder="工号" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="name" placeholder="姓名" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="password" type="text" placeholder="密码" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="title" placeholder="职称" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<select name="collegeId" style="padding:6px;border:1px solid #ddd;border-radius:4px;">
<option value="">选择学院</option><c:forEach items="${colleges}" var="c"><option value="${c.collegeId}">${c.collegeName}</option></c:forEach></select>
<input name="phone" placeholder="手机" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<button type="submit" style="padding:6px 16px;background:#34a853;color:#fff;border:none;border-radius:4px;">保存</button>
<button type="button" onclick="hideForm()" style="padding:6px 16px;background:#999;color:#fff;border:none;border-radius:4px;">取消</button></form></div>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:8px;">工号</th><th>姓名</th><th>职称</th><th>学院</th><th>手机</th><th>操作</th></tr>
<c:forEach items="${teachers}" var="t">
<tr style="border-bottom:1px solid #eee;"><td style="padding:8px;">${t.username}</td><td>${t.name}</td><td>${t.title}</td><td>${t.collegeName}</td><td>${t.phone}</td>
<td>
<a href="${pageContext.request.contextPath}/admin/teacher/reset-pwd/${t.teacherId}" style="color:#1a73e8;font-size:0.85em;margin-right:8px;" onclick="return confirm('确认重置密码？')">重置密码</a>
<a href="${pageContext.request.contextPath}/admin/teacher/delete/${t.teacherId}" style="color:#c5221f;font-size:0.85em;" onclick="return confirm('确认删除？')">删除</a></td></tr></c:forEach></table>
</div><script>function showForm(){document.getElementById('addForm').style.display='block';}function hideForm(){document.getElementById('addForm').style.display='none';}</script>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
