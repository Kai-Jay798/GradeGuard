<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:url value="/teacher" var="teacherRoot"/>
<gg:page title="我的课程">
  <header class="page-heading">
    <h1>我的课程</h1>
    <span class="muted">共 ${fn:length(courses)} 门课程</span>
  </header>
  <div class="course-grid">
    <c:forEach items="${courses}" var="course">
      <article class="stat-panel course-card">
        <header class="panel-title">
          <h2><c:out value="${course.courseName}"/></h2>
          <span><c:out value="${course.courseNo}"/></span>
        </header>
        <p class="course-meta">
          <span>学期 <b><c:out value="${course.semester}"/></b></span>
          <span>学分 <b>${course.credit}</b></span><span>学时 <b>${course.hours}</b></span>
        </p>
        <div class="page-actions">
          <a class="btn btn-primary" href="${teacherRoot}/grades/input/${course.courseId}">录入成绩</a>
          <a class="btn" href="${teacherRoot}/grades/view/${course.courseId}">查看成绩</a>
          <a class="btn" href="${teacherRoot}/stats/${course.courseId}">成绩统计</a>
        </div>
      </article>
    </c:forEach>
    <c:if test="${empty courses}"><p class="stat-panel stat-empty">暂无课程</p></c:if>
  </div>
</gg:page>
