<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="role" value="${sessionScope.ROLE}"/>
<c:set var="root" value="${pageContext.request.contextPath}/${role}"/>
<c:set var="path" value="${fn:substringAfter(requestScope['javax.servlet.forward.request_uri'], root)}"/>
<c:choose>
  <c:when test="${role == 'admin'}">
    <c:set var="links" value="${[['dashboard','首页'], ['students','学生'], ['teachers','教师'], ['courses','课程'], ['gradeConfig','设置'], ['access-logs','日志审计']]}"/>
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
    <a class="navbar-brand" href="${root}/${links[0][0]}">成绩管理系统</a>
    <div class="navbar-nav">
      <c:forEach items="${links}" var="link">
        <c:set var="target" value="/${link[0]}"/>
        <a href="${root}${target}" ${fn:startsWith(path, target) ? 'aria-current="page"' : ''}>${link[1]}</a>
      </c:forEach>
    </div>
    <c:if test="${not empty sessionScope.LOGIN_USER}">
      <span class="navbar-text">
        <c:out value="${sessionScope.LOGIN_USER.name}"/>
        <c:if test="${role == 'student'}">（<c:out value="${sessionScope.LOGIN_USER.studentNo}"/>）</c:if>
      </span>
      <a class="btn" href="${pageContext.request.contextPath}/logout">退出</a>
    </c:if>
  </div>
</nav>
<c:if test="${not empty msg}"><div class="notice" role="status"><c:out value="${msg}"/></div></c:if>
<c:if test="${not empty success}"><div class="notice" role="status"><c:out value="${success}"/></div></c:if>
<c:if test="${not empty error}"><div class="notice" role="alert"><c:out value="${error}"/></div></c:if>
