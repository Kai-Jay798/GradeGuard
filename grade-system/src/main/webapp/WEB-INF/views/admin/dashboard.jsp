<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:url value="/admin" var="admin"/>
<gg:page title="系统概览">
  <header class="page-heading">
    <h1>系统概览</h1>
    <nav class="page-actions dashboard-actions" aria-label="安全与审计">
      <a class="btn" href="${admin}/account-archive">账号变更存档</a>
      <a class="btn" href="${admin}/access-logs/security">安全概览</a>
      <a class="btn" href="${admin}/access-logs/statistics">日志统计</a>
      <a class="btn btn-primary" href="${admin}/access-logs">访问日志</a>
    </nav>
  </header>
  <section class="stat-summary" aria-label="全校数据">
    <a class="stat-panel metric visits" href="${admin}/students">
      <h2>学生管理</h2><strong>${stats.studentCount} <small>人</small></strong>
    </a>
    <a class="stat-panel metric" href="${admin}/teachers">
      <h2>教师管理</h2><strong>${stats.teacherCount} <small>人</small></strong>
    </a>
    <a class="stat-panel metric" href="${admin}/courses">
      <h2>课程管理</h2><strong>${stats.courseCount} <small>门</small></strong>
    </a>
    <button class="stat-panel metric" id="showGradeRecords" type="button" aria-haspopup="dialog" aria-controls="gradeRecords">
      <span class="metric-label">成绩记录</span><strong>${stats.gradeCount} <small>条</small></strong>
    </button>
  </section>
  <nav class="quick-links" aria-label="教学管理">
    <a class="stat-panel" href="${admin}/colleges">学院管理 <span>${stats.collegeCount} 个</span></a>
    <a class="stat-panel" href="${admin}/majors">专业管理 <span>${stats.majorCount} 个</span></a>
    <a class="stat-panel" href="${admin}/classes">班级管理 <span>${stats.classCount} 个</span></a>
    <a class="stat-panel" href="${admin}/gradeConfig">成绩参数</a>
  </nav>
  <div class="panel-title semester-heading">
    <h2>学期成绩统计</h2>
    <select id="dashboardSemester" aria-label="统计学期" ${empty semesters ? 'disabled' : ''}>
      <c:if test="${empty semesters}"><option value="">暂无学期</option></c:if>
      <c:forEach items="${semesters}" var="term">
        <option value="${fn:escapeXml(term)}"><c:out value="${term}"/></option>
      </c:forEach>
    </select>
  </div>
  <div class="split">
    <section class="stat-panel">
      <div class="panel-title">
        <h2>各学院学生分布</h2>
        <div class="comparison-legend"><span>学生数</span><span>平均分</span></div>
      </div>
      <div id="collegeChart" class="comparison" aria-live="polite"
           data-url="${pageContext.request.contextPath}/stats/api/college-stats"></div>
    </section>
    <section class="stat-panel">
      <div class="panel-title">
        <h2>各专业成绩</h2>
        <div class="comparison-legend"><span>平均分</span><span>及格率</span></div>
      </div>
      <div id="majorChart" class="comparison" aria-live="polite"
           data-url="${pageContext.request.contextPath}/stats/api/major-stats"></div>
    </section>
  </div>
  <dialog class="edit-dialog grade-records" id="gradeRecords" aria-labelledby="gradeRecordsTitle">
    <div class="panel-title">
      <h2 id="gradeRecordsTitle">成绩记录 · 共 ${stats.gradeCount} 条</h2>
      <form method="dialog"><button class="btn" type="submit">关闭</button></form>
    </div>
    <div class="record-list">
      <table class="records" aria-label="各学期课程成绩汇总">
        <thead>
          <tr><th>学期</th><th>课程编号</th><th>课程名称</th><th>记录数</th><th>平均分</th><th>及格率</th></tr>
        </thead>
        <tbody>
          <c:forEach items="${stats.courseGrades}" var="row">
            <tr>
              <td><c:out value="${row.semester}" default="—"/></td>
              <td><c:out value="${row.course_no}"/></td>
              <td><c:out value="${row.course_name}"/></td>
              <td>${row.grade_count}</td><td>${row.avg_score}</td><td>${row.pass_rate}%</td>
            </tr>
          </c:forEach>
          <c:if test="${empty stats.courseGrades}">
            <tr><td class="stat-empty" colspan="6">暂无成绩记录</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </dialog>
  <script defer src="<c:url value='/static/js/dashboard.js'/>"></script>
</gg:page>
