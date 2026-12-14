<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>课程管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:1000px;margin:20px auto;padding:0 20px;">
<h2>📚 课程管理</h2>
<button onclick="showForm()" style="padding:8px 16px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;margin-bottom:12px;">+ 添加课程</button>
<div id="addForm" style="display:none;background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-bottom:16px;">
<h3>添加课程</h3>
<form method="POST" action="${pageContext.request.contextPath}/admin/course/save">
<input name="courseName" placeholder="课程名称" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="courseNo" placeholder="课程编号" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<input name="credit" placeholder="学分" type="number" step="0.5" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;width:80px;">
<input name="hours" placeholder="学时" type="number" style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;width:80px;">
<input name="semester" placeholder="学期(如2025-2026-1)" required style="padding:6px;border:1px solid #ddd;border-radius:4px;margin:3px;">
<select name="teacherId" style="padding:6px;border:1px solid #ddd;border-radius:4px;">
<option value="">选择教师</option><c:forEach items="${teachers}" var="t"><option value="${t.teacherId}">${t.name}</option></c:forEach></select>
<select name="collegeId" style="padding:6px;border:1px solid #ddd;border-radius:4px;">
<option value="">选择学院</option><c:forEach items="${colleges}" var="c"><option value="${c.collegeId}">${c.collegeName}</option></c:forEach></select>
<button type="submit" style="padding:6px 16px;background:#34a853;color:#fff;border:none;border-radius:4px;">保存</button>
<button type="button" onclick="hideForm()" style="padding:6px 16px;background:#999;color:#fff;border:none;border-radius:4px;">取消</button></form></div>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:8px;">编号</th><th>课程名称</th><th>学分</th><th>学期</th><th>教师</th><th>学院</th><th>操作</th></tr>
<c:forEach items="${courses}" var="c">
<tr style="border-bottom:1px solid #eee;"><td style="padding:8px;">${c.courseNo}</td><td>${c.courseName}</td><td>${c.credit}</td><td>${c.semester}</td><td>${c.teacherName}</td><td>${c.collegeName}</td>
<td><a href="${pageContext.request.contextPath}/admin/course/delete/${c.courseId}" style="color:#c5221f;font-size:0.85em;" onclick="return confirm('确认删除？')">删除</a></td></tr></c:forEach></table>
</div><script>function showForm(){document.getElementById('addForm').style.display='block';}function hideForm(){document.getElementById('addForm').style.display='none';}</script>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
