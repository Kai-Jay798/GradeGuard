<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:page title="成绩统计 - ${course.courseName}">
  <c:set var="section" value="stats"/>
  <%@ include file="course_heading.jspf" %>
  <section class="stat-summary" aria-label="成绩概览">
    <div class="stat-panel metric visits"><h2>平均分</h2><strong>${empty stats ? '—' : stats.avgScore}</strong></div>
    <div class="stat-panel metric"><h2>最高分</h2><strong>${empty stats ? '—' : stats.maxScore}</strong></div>
    <div class="stat-panel metric"><h2>最低分</h2><strong>${empty stats ? '—' : stats.minScore}</strong></div>
    <div class="stat-panel metric">
      <h2>及格率</h2><strong>${empty stats ? '—' : stats.passRate}<c:if test="${not empty stats}">%</c:if></strong>
    </div>
  </section>
  <div class="split">
    <gg:levels total="${distribution.total}" unit="名学生"/>
    <section class="stat-panel">
      <div class="panel-title"><h2>分数段</h2><span>共 ${distribution.total} 人</span></div>
      <c:set var="bands" value="${[['excellent','≥ 90 分','优秀'], ['good','80–89.9 分','良好'],
          ['medium','70–79.9 分','中等'], ['pass','60–69.9 分','及格'], ['fail','不足 60 分','不及格']]}"/>
      <c:forEach items="${bands}" var="band">
        <c:set var="students" value="${distribution[band[0]]}"/>
        <div class="score-band" data-grade="${band[2]}">
          <span><c:out value="${band[1]}"/></span>
          <span class="bar-track">
            <c:if test="${students > 0}"><i style="width: ${students / distribution.total * 100}%"></i></c:if>
          </span>
          <b>${students} 人</b>
        </div>
      </c:forEach>
    </section>
  </div>
</gg:page>
