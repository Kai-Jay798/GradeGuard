<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>我的成绩 - 成绩管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4"></script>
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:1000px;margin:20px auto;padding:0 20px;">
<div class="no-print" style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
	<h2 style="margin:0;">📊 我的成绩</h2>
	<button class="btn-print" onclick="window.print()">🖨️ 打印成绩单</button>
	</div>
	<div class="print-only" style="text-align:center;margin-bottom:16px;">
	<h2>学生成绩单</h2>
	<p>学号: ${student.studentNo} | 姓名: ${student.name} | 班级: ${student.className} | 专业: ${student.majorName}</p>
	</div>

<!-- GPA 概览卡片 -->
<div style="display:flex;gap:16px;margin:16px 0;">
<c:set var="totalGPA" value="0"/><c:set var="count" value="0"/>
<c:forEach items="${grades}" var="g"><c:set var="totalGPA" value="${totalGPA + g.gpa}"/><c:set var="count" value="${count + 1}"/></c:forEach>
<div style="background:#e8f0fe;padding:16px 24px;border-radius:8px;flex:1;text-align:center;">
<div style="font-size:2em;font-weight:bold;color:#1a73e8;">${count > 0 ? String.format("%.2f", totalGPA / count) : '0.00'}</div>
<div style="color:#666;font-size:0.9em;">平均GPA</div></div>
<div style="background:#e6f4ea;padding:16px 24px;border-radius:8px;flex:1;text-align:center;">
<div style="font-size:2em;font-weight:bold;color:#137333;">${count}</div>
<div style="color:#666;font-size:0.9em;">已修课程</div></div>
<div style="background:#fce8e6;padding:16px 24px;border-radius:8px;flex:1;text-align:center;">
<c:set var="failed" value="0"/><c:forEach items="${grades}" var="g"><c:if test="${g.score < 60}"><c:set var="failed" value="${failed + 1}"/></c:if></c:forEach>
<div style="font-size:2em;font-weight:bold;color:#c5221f;">${failed}</div>
<div style="color:#666;font-size:0.9em;">不及格</div></div>
</div>

<!-- 学期筛选 -->
<form method="GET" style="margin-bottom:16px;">
<select name="semester" style="padding:8px;border-radius:6px;border:1px solid #ddd;" onchange="this.form.submit()">
<option value="">全部学期</option>
<c:forEach items="${semesters}" var="sem">
<option value="${sem}" ${param.semester==sem?'selected':''}>${sem}</option>
</c:forEach></select></form>

<!-- 成绩表格 -->
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:10px;text-align:left;">课程编号</th><th style="text-align:left;">课程名称</th><th style="text-align:left;">学分</th><th style="text-align:left;">成绩</th><th style="text-align:left;">等级</th><th style="text-align:left;">GPA</th><th style="text-align:left;">学期</th></tr>
<c:forEach items="${grades}" var="g">
<tr style="border-bottom:1px solid #eee;${g.score < 60 ? 'background:#fff5f5;' : ''}">
<td style="padding:10px;">${g.courseNo}</td><td>${g.courseName}</td><td>${g.credit}</td>
<td style="font-weight:bold;color:${g.score >= 90 ? '#137333' : g.score >= 80 ? '#1a73e8' : g.score >= 60 ? '#e37400' : '#c5221f'};">${g.score}</td>
<td><span style="padding:2px 8px;border-radius:12px;font-size:0.85em;background:${g.score >= 90 ? '#e6f4ea' : g.score >= 80 ? '#e8f0fe' : g.score >= 70 ? '#fef7e0' : g.score >= 60 ? '#fce8e6' : '#fce8e6'};color:${g.score >= 90 ? '#137333' : g.score >= 80 ? '#1a73e8' : g.score >= 70 ? '#e37400' : g.score >= 60 ? '#c5221f' : '#c5221f'};">${g.gradeLevel}</span></td>
<td>${g.gpa}</td><td style="font-size:0.85em;color:#666;">${g.semester}</td></tr>
</c:forEach></table>
<c:if test="${empty grades}"><p style="text-align:center;color:#999;padding:40px;">暂无成绩记录</p></c:if>

<!-- GPA走势图 -->
<div style="margin-top:24px;background:#fff;padding:20px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<h3>GPA分布</h3><canvas id="gpaChart" height="80"></canvas></div>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
<script>
var levels={},scores={};
<c:forEach items="${grades}" var="g">levels['${g.gradeLevel}']=(levels['${g.gradeLevel}']||0)+1;</c:forEach>
new Chart(document.getElementById('gpaChart'),{type:'bar',data:{labels:Object.keys(levels),datasets:[{label:'人数',data:Object.values(levels),backgroundColor:['#137333','#1a73e8','#e37400','#c5221f','#999']}]}});
</script>
</body></html>
