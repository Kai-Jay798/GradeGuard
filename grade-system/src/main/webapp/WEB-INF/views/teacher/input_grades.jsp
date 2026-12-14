<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>录入成绩 - ${course.courseName}</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:900px;margin:20px auto;padding:0 20px;">
<h2>📝 录入成绩: ${course.courseName} (${course.courseNo})</h2>
<p style="color:#666;">学期: ${course.semester} | 学分: ${course.credit} | 学生数: ${students.size()}</p>
<form method="POST" action="${pageContext.request.contextPath}/teacher/grades/input/${course.courseId}">
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-top:16px;">
<tr style="background:#f1f3f4;"><th style="padding:10px;text-align:left;">学号</th><th style="text-align:left;">姓名</th><th style="text-align:left;">班级</th><th style="text-align:left;">成绩</th><th style="text-align:left;">等级</th></tr>
<c:forEach items="${students}" var="s" varStatus="status">
<tr style="border-bottom:1px solid #eee;">
<td style="padding:10px;"><input type="hidden" name="studentIds" value="${s.studentId}">${s.studentNo}</td>
<td>${s.name}</td><td>${s.className}</td>
<td><input type="number" name="scores" value="${existingScores[s.studentId]}" min="0" max="100" step="0.5" style="width:80px;padding:6px;border:1px solid #ddd;border-radius:6px;"></td>
<td style="font-size:0.85em;color:#666;">
<c:choose>
<c:when test="${existingScores[s.studentId] >= 90}"><span style="color:#137333;">优秀</span></c:when>
<c:when test="${existingScores[s.studentId] >= 80}"><span style="color:#1a73e8;">良好</span></c:when>
<c:when test="${existingScores[s.studentId] >= 70}"><span style="color:#e37400;">中等</span></c:when>
<c:when test="${existingScores[s.studentId] >= 60}"><span style="color:#c5221f;">及格</span></c:when>
<c:when test="${existingScores[s.studentId] != null && existingScores[s.studentId] < 60}"><span style="color:#c5221f;font-weight:bold;">不及格</span></c:when>
<c:otherwise><span style="color:#999;">未录入</span></c:otherwise>
</c:choose></td>
</tr></c:forEach></table>
<c:if test="${empty students}"><p style="text-align:center;color:#999;padding:40px;">该学院暂无学生</p></c:if>
<div style="margin-top:16px;">
<button type="submit" style="padding:10px 30px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;font-size:1em;">💾 保存成绩</button>
<a href="${pageContext.request.contextPath}/teacher/courses" style="padding:10px 20px;color:#666;text-decoration:none;">返回</a>
</div></form></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
