<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>管理后台 - 成绩管理系统</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4"></script>
</head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div class="container mt-4">
<div class="d-flex flex-wrap gap-2 align-items-center justify-content-between mb-3">
  <h3 class="mb-0"><i class="bi bi-speedometer2"></i> 系统概览</h3>
  <div class="d-flex flex-wrap gap-2">
    <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/admin/account-archive">账号变更存档</a>
    <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/admin/access-logs/security">安全概览</a>
    <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/admin/access-logs/statistics">日志统计</a>
    <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin/access-logs">访问日志</a>
  </div>
</div>

<!-- 统计卡片 -->
<div class="row g-3 mb-4">
<div class="col-md-3 col-6"><div class="card bg-primary bg-opacity-10 border-primary"><div class="card-body text-center py-3">
<div class="fs-3 fw-bold text-primary">${stats.studentCount}</div><div class="text-muted small">学生数</div></div></div></div>
<div class="col-md-3 col-6"><div class="card bg-success bg-opacity-10 border-success"><div class="card-body text-center py-3">
<div class="fs-3 fw-bold text-success">${stats.teacherCount}</div><div class="text-muted small">教师数</div></div></div></div>
<div class="col-md-3 col-6"><div class="card bg-warning bg-opacity-10 border-warning"><div class="card-body text-center py-3">
<div class="fs-3 fw-bold text-warning">${stats.courseCount}</div><div class="text-muted small">课程数</div></div></div></div>
<div class="col-md-3 col-6"><div class="card bg-danger bg-opacity-10 border-danger"><div class="card-body text-center py-3">
<div class="fs-3 fw-bold text-danger">${stats.gradeCount}</div><div class="text-muted small">成绩记录</div></div></div></div>
</div>

<!-- 快捷入口 -->
<div class="row g-2 mb-4">
<div class="col"><a href="${pageContext.request.contextPath}/admin/colleges" class="btn btn-outline-primary w-100 py-2"><i class="bi bi-building"></i> 学院管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/majors" class="btn btn-outline-success w-100 py-2"><i class="bi bi-list-ul"></i> 专业管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/classes" class="btn btn-outline-warning w-100 py-2"><i class="bi bi-people"></i> 班级管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/students" class="btn btn-outline-danger w-100 py-2"><i class="bi bi-mortarboard"></i> 学生管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/teachers" class="btn btn-outline-info w-100 py-2"><i class="bi bi-person-workspace"></i> 教师管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/courses" class="btn btn-outline-dark w-100 py-2"><i class="bi bi-book"></i> 课程管理</a></div>
<div class="col"><a href="${pageContext.request.contextPath}/admin/gradeConfig" class="btn btn-outline-secondary w-100 py-2"><i class="bi bi-gear"></i> 成绩参数</a></div>
</div>

<!-- 图表区 -->
<div class="row g-3">
  <div class="col-md-6">
    <div class="card shadow-sm"><div class="card-body"><h5 class="card-title">各院系学生分布与平均分</h5>
    <canvas id="collegeChart" height="200"></canvas></div></div>
  </div>
  <div class="col-md-6">
    <div class="card shadow-sm"><div class="card-body"><h5 class="card-title">各专业成绩统计</h5>
    <canvas id="majorChart" height="200"></canvas></div></div>
  </div>
</div>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
<script>
fetch('${pageContext.request.contextPath}/stats/api/college-stats?semester=2025-2026-1').then(r=>r.json()).then(d=>{
  new Chart(document.getElementById('collegeChart'),{
    type:'bar',data:{labels:d.map(function(x){return x.college_name;}),
    datasets:[{label:'学生数',data:d.map(function(x){return x.student_count;}),backgroundColor:'rgba(66,133,244,0.7)'},
              {label:'平均分',data:d.map(function(x){return x.avg_score;}),backgroundColor:'rgba(52,168,83,0.7)'}]}
  });
});
fetch('${pageContext.request.contextPath}/stats/api/major-stats?semester=2025-2026-1').then(r=>r.json()).then(d=>{
  if(d && d.length > 0) {
    new Chart(document.getElementById('majorChart'),{
      type:'bar',data:{labels:d.map(function(x){return x.major_name;}),
      datasets:[{label:'平均分',data:d.map(function(x){return x.avg_score;}),backgroundColor:'rgba(234,67,53,0.7)'},
                {label:'及格率(%)',data:d.map(function(x){return x.pass_rate;}),backgroundColor:'rgba(251,188,4,0.7)'}]}
    });
  }
});
</script>
</body></html>
