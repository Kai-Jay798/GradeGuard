<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:page title="录入成绩 - ${course.courseName}">
  <c:set var="section" value="input"/>
  <%@ include file="course_heading.jspf" %>
  <form method="post" class="stat-panel" action="${pageContext.request.contextPath}/teacher/grades/input/${course.courseId}">
    <datalist id="gradeLevels">
      <c:forEach items="${gradeConfigs}" var="config">
        <option data-min="${config.minScore}" data-max="${config.maxScore}"><c:out value="${config.gradeLevel}"/></option>
      </c:forEach>
    </datalist>
    <div class="panel-title"><h2>录入成绩</h2><span>共 ${fn:length(students)} 名学生</span></div>
    <div class="record-list">
      <table class="records">
        <thead><tr><th>学号</th><th>姓名</th><th>班级</th><th>成绩</th><th>等级</th></tr></thead>
        <tbody>
        <c:forEach items="${students}" var="s">
          <tr>
            <td><input type="hidden" name="studentIds" value="${s.studentId}"><c:out value="${s.studentNo}"/></td>
            <td><c:out value="${s.name}"/></td>
            <td><c:out value="${s.className}"/></td>
            <td>
              <input type="number" name="scores" aria-label="${fn:escapeXml(s.name)}的成绩" inputmode="decimal"
                     value="${existingScores[s.studentId]}" min="0" max="100" step="0.5">
            </td>
            <td><span class="grade-label" aria-live="polite"></span></td>
          </tr>
        </c:forEach>
        <c:if test="${empty students}"><tr><td colspan="5" class="stat-empty">该学院暂无学生</td></tr></c:if>
        </tbody>
      </table>
    </div>
    <c:if test="${not empty students}">
      <div class="page-actions records-footer">
        <span class="muted">0–100 分，留空跳过</span>
        <button type="submit" class="btn btn-primary">保存成绩</button>
      </div>
    </c:if>
  </form>
</gg:page>
