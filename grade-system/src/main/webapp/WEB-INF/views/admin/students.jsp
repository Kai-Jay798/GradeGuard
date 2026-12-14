<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>学生管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:1200px;margin:20px auto;padding:0 20px;">
<h2>🎓 学生管理</h2>
<button onclick="showForm()" style="padding:8px 16px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;margin-bottom:12px;">+ 添加学生</button>
<div id="addForm" style="display:none;background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-bottom:16px;">
<h3>添加学生</h3>
<form method="POST" action="${pageContext.request.contextPath}/admin/student/save">
<input name="studentNo" placeholder="学号" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="name" placeholder="姓名" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<select name="gender" style="padding:6px;border:1px solid #ddd;border-radius:4px;"><option value="M">男</option><option value="F">女</option></select>
<select name="classId" style="padding:6px;border:1px solid #ddd;border-radius:4px;">
<c:forEach items="${classes}" var="c"><option value="${c.classId}">${c.className}(${c.majorName})</option></c:forEach></select>
<input name="phone" placeholder="手机" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="email" placeholder="邮箱" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<button type="submit" style="padding:6px 16px;background:#34a853;color:#fff;border:none;border-radius:4px;cursor:pointer;">保存</button>
<button type="button" onclick="hideForm()" style="padding:6px 16px;background:#999;color:#fff;border:none;border-radius:4px;cursor:pointer;">取消</button>
</form></div>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:8px;">学号</th><th>姓名</th><th>性别</th><th>班级</th><th>专业</th><th>学院</th><th>操作</th></tr>
<c:forEach items="${students}" var="s">
<tr style="border-bottom:1px solid #eee;">
<td style="padding:8px;">${s.studentNo}</td><td>${s.name}</td><td>${s.gender=='M'?'男':'女'}</td>
<td>${s.className}</td><td>${s.majorName}</td><td>${s.collegeName}</td>
<td>
<a href="${pageContext.request.contextPath}/admin/student/reset-pwd/${s.studentId}" style="color:#1a73e8;font-size:0.85em;margin-right:8px;" onclick="return confirm('确认重置密码？')">重置密码</a>
<a href="${pageContext.request.contextPath}/admin/student/delete/${s.studentId}" style="color:#c5221f;font-size:0.85em;" onclick="return confirm('确认删除？')">删除</a></td></tr></c:forEach></table>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
<script>function showForm(){document.getElementById('addForm').style.display='block';}function hideForm(){document.getElementById('addForm').style.display='none';}</script>
</body></html>
