<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="教师" endpoint="teacher" count="${fn:length(teachers)}" columns="工号,姓名,职称,学院,手机">
  <jsp:attribute name="fields">
    <label>工号<input name="username" required></label>
    <label>姓名<input name="name" required></label>
    <label>密码<input type="password" name="password" autocomplete="new-password" required></label>
    <label>职称<input name="title"></label>
    <label>学院
      <select name="collegeId">
        <option value="">选择学院</option>
        <c:forEach items="${colleges}" var="college">
          <option value="${college.collegeId}"><c:out value="${college.collegeName}"/></option>
        </c:forEach>
      </select>
    </label>
    <label>手机<input name="phone" type="tel" maxlength="20"></label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${teachers}" var="t">
      <tr>
        <td><c:out value="${t.username}"/></td>
        <td><c:out value="${t.name}"/></td>
        <td><c:out value="${t.title}" default="—"/></td>
        <td><c:out value="${t.collegeName}" default="—"/></td>
        <td><c:out value="${t.phone}" default="—"/></td>
        <td class="row-actions">
          <a href="${pageContext.request.contextPath}/admin/teacher/reset-pwd/${t.teacherId}" data-confirm="确认将该教师的密码重置为初始密码？">重置密码</a>
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/teacher/delete/${t.teacherId}" data-confirm="确认删除该教师？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
