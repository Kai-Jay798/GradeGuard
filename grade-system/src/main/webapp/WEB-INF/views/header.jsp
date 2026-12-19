<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:set var="role" value="${sessionScope.ROLE}"/>
<c:set var="root" value="${pageContext.request.contextPath}/${role}"/>
<c:set var="path" value="${fn:substringAfter(requestScope['javax.servlet.forward.request_uri'], root)}"/>
<c:choose>
  <c:when test="${role == 'admin'}">
    <c:set var="links" value="${[['dashboard','首页']]}"/>
    <c:set var="groups" value="${[
      ['教学管理', [['students','学生管理'], ['teachers','教师管理'], ['courses','课程管理'], ['gradeConfig','成绩参数设置']]],
      ['院系管理', [['colleges','学院管理'], ['majors','专业管理'], ['classes','班级管理']]],
      ['日志审计', [['access-logs/security','安全概览'], ['access-logs','访问日志'], ['access-logs/statistics','日志统计'], ['account-archive','账号变更存档']]],
      ['智能分析', [['access-logs/analysis/history','AI 分析记录'], ['access-logs/analysis/evaluation','AI 评测']]]
    ]}"/>
    <c:choose>
      <c:when test="${fn:startsWith(path, '/access-logs/analysis/history/')}">
        <c:set var="path" value="/access-logs/analysis/history"/>
      </c:when>
      <c:when test="${path == '/access-logs/analysis' or path == '/access-logs/timeline' or path.matches('/access-logs/[0-9]+')}">
        <c:set var="path" value="/access-logs"/>
      </c:when>
    </c:choose>
  </c:when>
  <c:when test="${role == 'teacher'}">
    <c:set var="links" value="${[['courses','我的课程'], ['profile','个人信息'], ['password','修改密码']]}"/>
    <c:if test="${fn:startsWith(path, '/grades/') or fn:startsWith(path, '/stats/')}">
      <c:set var="path" value="/courses"/>
    </c:if>
  </c:when>
  <c:otherwise>
    <c:set var="links" value="${[['grades','我的成绩'], ['profile','个人信息'], ['password','修改密码']]}"/>
  </c:otherwise>
</c:choose>
<nav class="navbar" aria-label="主导航">
  <div class="container">
    <details class="nav-switcher">
      <summary class="navbar-brand" aria-label="成绩管理系统，全部功能">
        <span class="app-grid" aria-hidden="true"></span>成绩管理系统
      </summary>
      <div class="nav-panel">
        <gg:navLinks root="${root}" links="${links}" path="${path}"/>
        <c:if test="${not empty groups}">
          <div class="nav-sections">
            <c:forEach items="${groups}" var="group">
              <section>
                <h2>${group[0]}</h2>
                <gg:navLinks root="${root}" links="${group[1]}" path="${path}"/>
              </section>
            </c:forEach>
          </div>
        </c:if>
      </div>
    </details>
    <div class="navbar-nav">
      <gg:navLinks root="${root}" links="${links}" path="${path}"/>
      <c:forEach items="${groups}" var="group">
        <details>
          <summary>${group[0]}</summary>
          <div class="nav-panel">
            <gg:navLinks root="${root}" links="${group[1]}" path="${path}"/>
          </div>
        </details>
      </c:forEach>
    </div>
    <c:if test="${not empty sessionScope.LOGIN_USER}">
      <span class="navbar-text">
        <c:out value="${sessionScope.LOGIN_USER.name}"/>
        <c:if test="${role == 'student'}">（<c:out value="${sessionScope.LOGIN_USER.studentNo}"/>）</c:if>
      </span>
      <form id="logoutForm" action="<c:url value='/logout'/>" method="post">
        <button class="logout-button" type="submit" aria-haspopup="dialog" aria-controls="logoutDialog">
          <span aria-hidden="true" class="logout-icon"></span>退出登录
        </button>
      </form>
    </c:if>
  </div>
</nav>
<dialog class="edit-dialog logout-dialog" id="logoutDialog" aria-labelledby="logoutTitle" aria-describedby="logoutDescription">
  <h2 id="logoutTitle">确认退出登录？</h2>
  <p id="logoutDescription">退出后，需要重新登录才能继续使用系统。</p>
  <form class="page-actions" method="dialog">
    <button class="btn" type="submit" autofocus>取消</button>
    <button class="btn btn-primary" type="submit" form="logoutForm">确认退出</button>
  </form>
</dialog>
<script defer src="<c:url value='/static/js/navigation.js'/>"></script>
<c:if test="${not empty msg}"><div class="notice" role="status"><c:out value="${msg}"/></div></c:if>
<c:if test="${not empty success}"><div class="notice" role="status"><c:out value="${success}"/></div></c:if>
<c:if test="${not empty error}"><div class="notice" role="alert"><c:out value="${error}"/></div></c:if>
