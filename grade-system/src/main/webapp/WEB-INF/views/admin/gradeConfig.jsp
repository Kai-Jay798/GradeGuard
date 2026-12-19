<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="成绩等级" endpoint="gradeConfig" count="${fn:length(configs)}" columns="等级,最低分,最高分,GPA,说明">
  <jsp:attribute name="fields">
    <label>等级名称<input name="gradeLevel" maxlength="10" required></label>
    <label>GPA<input name="gpa" type="number" step="0.1" required></label>
    <label>最低分<input name="minScore" type="number" step="0.1" required></label>
    <label>最高分<input name="maxScore" type="number" step="0.1" required></label>
    <label class="wide">说明<input name="description"></label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${configs}" var="cfg">
      <tr>
        <td><span class="grade-label" data-grade="${fn:escapeXml(cfg.gradeLevel)}"><c:out value="${cfg.gradeLevel}"/></span></td>
        <td>${cfg.minScore}</td><td>${cfg.maxScore}</td><td>${cfg.gpa}</td>
        <td><c:out value="${cfg.description}" default="—"/></td>
        <td class="row-actions">
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/gradeConfig/delete/${cfg.configId}" data-confirm="确认删除该成绩等级？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
