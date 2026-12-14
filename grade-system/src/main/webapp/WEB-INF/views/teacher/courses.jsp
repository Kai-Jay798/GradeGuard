<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>我的课程</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:1000px;margin:20px auto;padding:0 20px;">
<h2>📚 我的课程</h2>
<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px;margin-top:16px;">
<c:forEach items="${courses}" var="c">
<div style="background:#fff;padding:20px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<h3 style="margin:0 0 8px 0;">${c.courseName}</h3>
<p style="color:#666;margin:4px 0;">编号: ${c.courseNo} | 学分: ${c.credit}</p>
<p style="color:#666;margin:4px 0;">学期: ${c.semester} | 学时: ${c.hours}</p>
<div style="margin-top:12px;display:flex;gap:8px;">
<a href="${pageContext.request.contextPath}/teacher/grades/input/${c.courseId}" style="padding:6px 14px;background:#1a73e8;color:#fff;border-radius:6px;text-decoration:none;font-size:0.9em;">录入成绩</a>
<a href="${pageContext.request.contextPath}/teacher/grades/view/${c.courseId}" style="padding:6px 14px;background:#34a853;color:#fff;border-radius:6px;text-decoration:none;font-size:0.9em;">查看成绩</a>
<a href="${pageContext.request.contextPath}/teacher/stats/${c.courseId}" style="padding:6px 14px;background:#f9ab00;color:#fff;border-radius:6px;text-decoration:none;font-size:0.9em;">统计</a>
</div></div>
</c:forEach></div>
<c:if test="${empty courses}"><p style="text-align:center;color:#999;padding:40px;">暂无课程</p></c:if>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
