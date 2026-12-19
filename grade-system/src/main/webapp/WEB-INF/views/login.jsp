<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>登录 - 学生成绩发布系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/grades.css">
</head>
<body class="login-page">
<main class="login-card">
  <h1><span class="login-mark" aria-hidden="true"></span>学生成绩发布系统</h1>
  <c:set var="roles" value="${[['student','学生','学号'], ['teacher','教师','教师工号'], ['admin','管理员','管理员账号']]}"/>
  <c:set var="selected" value="${param.role == 'admin' or param.role == 'teacher' ? param.role : 'student'}"/>
  <div class="period-tabs" id="loginTabs" role="group" aria-label="登录身份">
    <c:forEach items="${roles}" var="item">
      <button type="button" data-role="${item[0]}" aria-controls="${item[0]}Form"
              aria-pressed="${selected == item[0]}">${item[1]}</button>
    </c:forEach>
  </div>
  <c:if test="${not empty error}"><p class="notice" role="alert"><c:out value="${error}"/></p></c:if>
  <c:if test="${not empty success}"><p class="notice" role="status"><c:out value="${success}"/></p></c:if>
  <c:forEach items="${roles}" var="item">
    <form class="form-stack" id="${item[0]}Form" action="${pageContext.request.contextPath}/login"
          method="post" aria-label="${item[1]}登录" ${selected == item[0] ? '' : 'hidden'}>
      <input type="hidden" name="role" value="${item[0]}">
      <label>${item[2]}
        <input name="username" placeholder="请输入${item[2]}" autocomplete="section-${item[0]} username" required>
      </label>
      <label>密码
        <input type="password" name="password" placeholder="请输入密码" autocomplete="section-${item[0]} current-password" required>
      </label>
      <button class="btn btn-primary" type="submit">登录</button>
    </form>
  </c:forEach>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
<script>
  const buttons = document.querySelectorAll('#loginTabs button');
  buttons.forEach(button => button.addEventListener('click', () => {
    buttons.forEach(tab => {
      tab.setAttribute('aria-pressed', tab === button);
      document.getElementById(tab.getAttribute('aria-controls')).hidden = tab !== button;
    });
  }));
</script>
</body>
</html>
