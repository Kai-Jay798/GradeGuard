<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="课程" endpoint="course" count="${fn:length(courses)}" columns="课程编号,课程名称,学分,学时,学期,教师,学院">
  <jsp:attribute name="fields">
    <label>课程编号<input name="courseNo" required></label>
    <label>课程名称<input name="courseName" required></label>
    <label>学分<input name="credit" type="number" step="0.5"></label>
    <label>学时<input name="hours" type="number"></label>
    <label class="wide">学期<input name="semester" placeholder="如 2025-2026-1" required></label>
    <label>任课教师
      <select name="teacherId">
        <option value="">选择教师</option>
        <c:forEach items="${teachers}" var="t">
          <option value="${t.teacherId}"><c:out value="${t.name}"/></option>
        </c:forEach>
      </select>
    </label>
    <label>开课学院
      <select name="collegeId">
        <option value="">选择学院</option>
        <c:forEach items="${colleges}" var="college">
          <option value="${college.collegeId}"><c:out value="${college.collegeName}"/></option>
        </c:forEach>
      </select>
    </label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${courses}" var="course">
      <tr>
        <td><c:out value="${course.courseNo}"/></td>
        <td><c:out value="${course.courseName}"/></td>
        <td>${course.credit}</td><td>${course.hours}</td>
        <td><c:out value="${course.semester}"/></td>
        <td><c:out value="${course.teacherName}" default="—"/></td>
        <td><c:out value="${course.collegeName}" default="—"/></td>
        <td class="row-actions">
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/course/delete/${course.courseId}" data-confirm="确认删除该课程？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
