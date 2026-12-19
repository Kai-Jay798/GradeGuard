<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="班级" endpoint="class" count="${fn:length(classes)}" columns="编号,班级名称,专业,学院,入学年份">
  <jsp:attribute name="fields">
    <label>班级名称<input name="className" required></label>
    <label>入学年份<input name="gradeYear" type="number" value="2023" required></label>
    <label class="wide">专业
      <select name="majorId" required>
        <c:forEach items="${majors}" var="major">
          <option value="${major.majorId}"><c:out value="${major.majorName}"/>（<c:out value="${major.collegeName}"/>）</option>
        </c:forEach>
      </select>
    </label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${classes}" var="group">
      <tr>
        <td>${group.classId}</td>
        <td><c:out value="${group.className}"/></td>
        <td><c:out value="${group.majorName}"/></td>
        <td><c:out value="${group.collegeName}"/></td>
        <td>${group.gradeYear}</td>
        <td class="row-actions">
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/class/delete/${group.classId}" data-confirm="确认删除该班级？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
