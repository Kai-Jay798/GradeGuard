<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ attribute name="root" required="true" %>
<%@ attribute name="links" type="java.util.List" required="true" %>
<%@ attribute name="path" required="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:forEach items="${links}" var="link">
  <c:set var="target" value="/${link[0]}"/>
  <a href="${root}${target}" ${path == target ? 'aria-current="page"' : ''}>${link[1]}</a>
</c:forEach>
