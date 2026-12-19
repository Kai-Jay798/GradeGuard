<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="专业" endpoint="major" count="${fn:length(majors)}" columns="编号,专业名称,学院">
  <jsp:attribute name="fields">
    <label>专业名称<input name="majorName" required></label>
    <label>学院
      <select name="collegeId" required>
        <c:forEach items="${colleges}" var="college">
          <option value="${college.collegeId}"><c:out value="${college.collegeName}"/></option>
        </c:forEach>
      </select>
    </label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${majors}" var="major">
      <tr>
        <td>${major.majorId}</td>
        <td><c:out value="${major.majorName}"/></td>
        <td><c:out value="${major.collegeName}"/></td>
        <td class="row-actions">
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/major/delete/${major.majorId}" data-confirm="确认删除该专业？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
