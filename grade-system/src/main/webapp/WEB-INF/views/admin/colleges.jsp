<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="学院" endpoint="college" count="${fn:length(colleges)}" columns="编号,学院名称">
  <jsp:attribute name="fields">
    <label class="wide">学院名称<input name="collegeName" required></label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${colleges}" var="college">
      <tr>
        <td>${college.collegeId}</td>
        <td><c:out value="${college.collegeName}"/></td>
        <td class="row-actions">
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/college/delete/${college.collegeId}" data-confirm="确认删除该学院？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
