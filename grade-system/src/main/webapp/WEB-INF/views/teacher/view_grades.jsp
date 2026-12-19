<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:page title="查看成绩 - ${course.courseName}">
  <c:set var="section" value="view"/>
  <%@ include file="course_heading.jspf" %>
  <section class="stat-panel">
    <div class="panel-title"><h2>成绩列表</h2><span>共 ${fn:length(gradeList)} 条</span></div>
    <div class="record-list">
      <table class="records">
        <thead><tr><th>学号</th><th>姓名</th><th>班级</th><th>成绩</th><th>等级</th><th>GPA</th></tr></thead>
        <tbody>
        <c:forEach items="${gradeList}" var="g">
          <tr class="${g.score < 60 ? 'failed' : ''}">
            <td><c:out value="${g.studentNo}"/></td>
            <td><c:out value="${g.studentName}"/></td>
            <td><c:out value="${g.className}"/></td>
            <td class="score">${g.score}</td>
            <td><span class="grade-label" data-grade="${fn:escapeXml(g.gradeLevel)}"><c:out value="${g.gradeLevel}" default="未定级"/></span></td>
            <td>${g.gpa}</td>
          </tr>
        </c:forEach>
        <c:if test="${empty gradeList}"><tr><td colspan="6" class="stat-empty">暂无成绩记录</td></tr></c:if>
        </tbody>
      </table>
    </div>
  </section>
</gg:page>
