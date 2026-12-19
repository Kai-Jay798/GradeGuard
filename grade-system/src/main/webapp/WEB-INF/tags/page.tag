<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ attribute name="title" required="true" %>
<%@ attribute name="layout" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:out value="${title}"/> - 成绩管理系统</title>
  <link rel="stylesheet" href="<c:url value='/static/css/style.css'/>">
  <link rel="stylesheet" href="<c:url value='/static/css/access-statistics.css'/>">
  <link rel="stylesheet" href="<c:url value='/static/css/grades.css'/>">
  <script defer src="<c:url value='/static/js/main.js'/>"></script>
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<main class="container workspace ${layout}">
  <jsp:doBody/>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
