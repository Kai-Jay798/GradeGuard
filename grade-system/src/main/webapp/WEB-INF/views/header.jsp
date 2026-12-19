<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:if test="${not requestScope.localAssetsOnly}">
<!-- Bootstrap 5 CSS CDN -->
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<!-- Bootstrap Icons CDN -->
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</c:if>
<nav class="navbar navbar-expand-lg navbar-dark bg-primary sticky-top shadow">
  <div class="container">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/login">
      <i class="bi bi-bar-chart-fill"></i> 成绩管理系统
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="navbarNav">
      <ul class="navbar-nav me-auto">
        <c:if test="${sessionScope.ROLE == 'student'}">
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/student/grades">我的成绩</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/student/profile">个人信息</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/student/password">修改密码</a></li>
        </c:if>
        <c:if test="${sessionScope.ROLE == 'teacher'}">
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/teacher/courses">我的课程</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/teacher/profile">个人信息</a></li>
        </c:if>
        <c:if test="${sessionScope.ROLE == 'admin'}">
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">首页</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/students">学生</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/teachers">教师</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/courses">课程</a></li>
          <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/gradeConfig">设置</a></li>

        </c:if>
      </ul>
      <c:if test="${not empty sessionScope.LOGIN_USER}">
        <span class="navbar-text me-3">
          <i class="bi bi-person-circle"></i> ${sessionScope.LOGIN_USER.name}
          <c:if test="${sessionScope.ROLE=='student'}"> (${sessionScope.LOGIN_USER.studentNo})</c:if>
        </span>
        <a class="btn btn-outline-light btn-sm" href="${pageContext.request.contextPath}/logout">退出</a>
      </c:if>
    </div>
  </div>
</nav>
<c:if test="${not empty msg}"><div class="alert alert-success text-center rounded-0 mb-0 py-2">${msg}</div></c:if>
<c:if test="${not empty success}"><div class="alert alert-success text-center rounded-0 mb-0 py-2">${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger text-center rounded-0 mb-0 py-2">${error}</div></c:if>
