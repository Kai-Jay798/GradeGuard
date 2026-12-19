<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:set var="count" value="${fn:length(grades)}"/>
<c:set var="totalGpa" value="${0}"/>
<c:set var="failed" value="${0}"/>
<c:forEach items="${grades}" var="grade">
  <c:set var="totalGpa" value="${totalGpa + grade.gpa}"/>
  <c:if test="${grade.score < 60}"><c:set var="failed" value="${failed + 1}"/></c:if>
</c:forEach>
<gg:page title="我的成绩">
  <header class="page-heading">
    <h1>我的成绩</h1>
    <form method="get" class="page-actions">
      <select name="semester" aria-label="筛选学期" onchange="this.form.submit()">
        <option value="">全部学期</option>
        <c:forEach items="${semesters}" var="semester">
          <option value="${fn:escapeXml(semester)}" ${param.semester == semester ? 'selected' : ''}><c:out value="${semester}"/></option>
        </c:forEach>
      </select>
      <button class="btn btn-primary" type="button" onclick="window.print()">打印成绩单</button>
    </form>
  </header>
  <header class="print-only">
    <h1>学生成绩单</h1>
    <p>学号 <c:out value="${student.studentNo}"/>　姓名 <c:out value="${student.name}"/>　
      班级 <c:out value="${student.className}"/>　专业 <c:out value="${student.majorName}"/></p>
  </header>
  <section class="stat-summary" aria-label="成绩概览">
    <div class="stat-panel metric visits">
      <h2>平均 GPA</h2>
      <strong><fmt:formatNumber value="${count > 0 ? totalGpa / count : 0}" pattern="0.00"/></strong>
    </div>
    <div class="stat-panel metric"><h2>已修课程</h2><strong>${count} <small>门</small></strong></div>
    <div class="stat-panel metric">
      <h2>及格率</h2>
      <strong>
        <c:choose>
          <c:when test="${count > 0}"><fmt:formatNumber value="${(count - failed) / count}" type="percent" maxFractionDigits="1"/></c:when>
          <c:otherwise>—</c:otherwise>
        </c:choose>
      </strong>
    </div>
    <div class="stat-panel metric ${failed > 0 ? 'errors' : ''}"><h2>不及格</h2><strong>${failed} <small>门</small></strong></div>
  </section>
  <div class="grade-overview">
    <section class="stat-panel">
      <div class="panel-title"><h2>课程成绩</h2><span>共 ${count} 条</span></div>
      <div class="record-list">
        <table class="records">
          <thead><tr><th>课程编号</th><th>课程名称</th><th>学分</th><th>成绩</th><th>等级</th><th>GPA</th><th>学期</th></tr></thead>
          <tbody>
          <c:forEach items="${grades}" var="g">
            <tr class="${g.score < 60 ? 'failed' : ''}">
              <td><c:out value="${g.courseNo}"/></td>
              <td><c:out value="${g.courseName}"/></td>
              <td>${g.credit}</td><td class="score">${g.score}</td>
              <td><span class="grade-label" data-grade="${fn:escapeXml(g.gradeLevel)}"><c:out value="${g.gradeLevel}" default="未定级"/></span></td>
              <td>${g.gpa}</td><td><c:out value="${g.semester}"/></td>
            </tr>
          </c:forEach>
          <c:if test="${empty grades}"><tr><td colspan="7" class="stat-empty">暂无成绩记录</td></tr></c:if>
          </tbody>
        </table>
      </div>
    </section>
    <gg:levels total="${count}" unit="门课程"/>
  </div>
</gg:page>
