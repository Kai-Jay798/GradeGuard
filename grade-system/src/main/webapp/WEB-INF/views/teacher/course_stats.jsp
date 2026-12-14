<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>成绩统计 - ${course.courseName}</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4"></script></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:900px;margin:20px auto;padding:0 20px;">
<h2>📊 ${course.courseName} - 成绩统计</h2>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-top:16px;">
<div style="background:#fff;padding:20px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<h3>成绩分布</h3><canvas id="distChart" height="200"></canvas></div>
<div style="background:#fff;padding:20px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<h3>分数段</h3><canvas id="scoreChart" height="200"></canvas></div>
</div>
<div style="background:#fff;padding:20px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);margin-top:20px;">
<h3>统计概览</h3>
<p>平均分: <b>${stats.avgScore}</b> | 最高分: <b>${stats.maxScore}</b> | 最低分: <b>${stats.minScore}</b> | 及格率: <b>${stats.passRate}%</b></p>
</div>
<a href="${pageContext.request.contextPath}/teacher/courses" style="display:inline-block;margin-top:16px;color:#1a73e8;">← 返回</a></div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
<script>
fetch('${pageContext.request.contextPath}/stats/api/distribution/${course.courseId}').then(r=>r.json()).then(d=>{
    var labels = d.map(function(x){return x.grade_level;});
    var data = d.map(function(x){return x.count;});
    new Chart(document.getElementById('distChart'),{type:'pie',data:{labels:labels,datasets:[{data:data,backgroundColor:['#137333','#1a73e8','#e37400','#f9ab00','#c5221f','#999']}]}});
});
fetch('${pageContext.request.contextPath}/stats/api/score-distribution/${course.courseId}').then(r=>r.json()).then(d=>{
    var scoreLabels = ['优秀(≥90)','良好(80-89)','中等(70-79)','及格(60-69)','不及格(<60)'];
    var scoreData = [d.excellent||0, d.good||0, d.medium||0, d.pass||0, d.fail||0];
    new Chart(document.getElementById('scoreChart'),{type:'bar',data:{labels:scoreLabels,datasets:[{label:'人数',data:scoreData,backgroundColor:['#137333','#1a73e8','#e37400','#f9ab00','#c5221f']}]}});
});
</script>
</body></html>
