<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>成绩查看 - ${course.courseName}</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:900px;margin:20px auto;padding:0 20px;">
<h2>📋 ${course.courseName} - 成绩列表</h2>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-top:16px;">
<tr style="background:#f1f3f4;"><th style="padding:10px;">学号</th><th>姓名</th><th>班级</th><th>成绩</th><th>等级</th><th>GPA</th></tr>
<c:forEach items="${gradeList}" var="g">
<tr style="border-bottom:1px solid #eee;${g.score<60?'background:#fff5f5;':''}">
<td style="padding:10px;">${g.studentNo}</td><td>${g.studentName}</td><td>${g.className}</td>
<td style="font-weight:bold;">${g.score}</td><td>${g.gradeLevel}</td><td>${g.gpa}</td></tr></c:forEach></table>
<a href="${pageContext.request.contextPath}/teacher/courses" style="display:inline-block;margin-top:16px;color:#1a73e8;">← 返回课程列表</a>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
