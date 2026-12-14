<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>学生成绩发布系统 - 登录</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
<style>
.login-bg { min-height: 100vh; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
.login-card { border-radius: 16px; border: none; }
.nav-pills .nav-link.active { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
.form-control:focus { border-color: #667eea; box-shadow: 0 0 0 0.2rem rgba(102,126,234,0.25); }
</style>
</head>
<body>
<div class="login-bg d-flex align-items-center">
<div class="container">
<div class="row justify-content-center">
<div class="col-md-5 col-lg-4">
<div class="card login-card shadow-lg">
<div class="card-body p-4">
<div class="text-center mb-4">
<h3 class="fw-bold text-primary-emphasis"><i class="bi bi-bar-chart-fill"></i> 学生成绩发布系统</h3>
<p class="text-muted small">Student Grade Publishing System</p>
</div>

<c:if test="${not empty error}"><div class="alert alert-warning py-2 text-center">${error}</div></c:if>
<c:if test="${not empty success}"><div class="alert alert-success py-2 text-center">${success}</div></c:if>

<!-- 角色切换 -->
<ul class="nav nav-pills nav-justified mb-4" id="loginTabs">
  <li class="nav-item"><button class="nav-link active" data-role="student" onclick="switchTab('student')">学生</button></li>
  <li class="nav-item"><button class="nav-link" data-role="teacher" onclick="switchTab('teacher')">教师</button></li>
  <li class="nav-item"><button class="nav-link" data-role="admin" onclick="switchTab('admin')">管理员</button></li>
</ul>

<!-- 学生登录 -->
<form id="studentForm" action="${pageContext.request.contextPath}/login" method="POST">
<input type="hidden" name="role" value="student">
<div class="mb-3"><input type="text" name="username" class="form-control" placeholder="学号" required></div>
<div class="mb-3"><input type="password" name="password" class="form-control" placeholder="密码" required></div>
<button type="submit" class="btn btn-primary w-100 py-2">登 录</button>
</form>

<!-- 教师登录 -->
<form id="teacherForm" action="${pageContext.request.contextPath}/login" method="POST" style="display:none;">
<input type="hidden" name="role" value="teacher">
<div class="mb-3"><input type="text" name="username" class="form-control" placeholder="教师工号" required></div>
<div class="mb-3"><input type="password" name="password" class="form-control" placeholder="密码" required></div>
<button type="submit" class="btn btn-primary w-100 py-2">登 录</button>
</form>

<!-- 管理员登录 -->
<form id="adminForm" action="${pageContext.request.contextPath}/login" method="POST" style="display:none;">
<input type="hidden" name="role" value="admin">
<div class="mb-3"><input type="text" name="username" class="form-control" placeholder="管理员账号" required></div>
<div class="mb-3"><input type="password" name="password" class="form-control" placeholder="密码" required></div>
<button type="submit" class="btn btn-primary w-100 py-2">登 录</button>
</form>

</div></div></div></div></div></div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
function switchTab(role){
  document.querySelectorAll('#loginTabs .nav-link').forEach(function(btn,i){
    var roles = ['student','teacher','admin'];
    btn.classList.toggle('active', roles[i]===role);
  });
  document.getElementById('studentForm').style.display = role==='student' ? 'block' : 'none';
  document.getElementById('teacherForm').style.display = role==='teacher' ? 'block' : 'none';
  document.getElementById('adminForm').style.display = role==='admin' ? 'block' : 'none';
}
</script>
</body>
</html>
