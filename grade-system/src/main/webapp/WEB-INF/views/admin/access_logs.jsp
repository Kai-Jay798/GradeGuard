<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>访问日志 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<main class="container py-4">
  <div class="d-flex align-items-center justify-content-between mb-3">
    <div>
      <h1 class="h3">访问日志</h1>
      <p class="text-secondary mb-0">最近 50 条记录，保留 30 天</p>
    </div>
    <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/admin/access-logs">刷新记录</a>
  </div>
  <div class="table-responsive border rounded bg-white">
    <table class="table table-hover align-middle text-nowrap mb-0">
      <thead class="table-light">
        <tr><th>编号</th><th>请求时间</th><th>角色</th><th>方法</th><th>路径</th>
          <th>HTTP 状态</th><th>处理结果</th><th class="text-end">耗时 (ms)</th></tr>
      </thead>
      <tbody>
        <c:if test="${empty logs}">
          <tr><td colspan="8" class="text-center py-4">暂无访问记录</td></tr>
        </c:if>
        <c:forEach items="${logs}" var="entry">
          <tr>
            <td><c:out value="${entry.log_id}"/></td>
            <td><fmt:formatDate value="${entry.started_at}" pattern="MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/></td>
            <td>
              <c:choose>
                <c:when test="${entry.user_role == 'admin'}">管理员</c:when>
                <c:when test="${entry.user_role == 'teacher'}">教师</c:when>
                <c:when test="${entry.user_role == 'student'}">学生</c:when>
                <c:otherwise>访客</c:otherwise>
              </c:choose>
            </td>
            <td><c:out value="${entry.http_method}"/></td>
            <td><code class="text-body"><c:out value="${entry.route}"/></code></td>
            <td><c:out value="${entry.status_code}"/></td>
            <td>
              <c:choose>
                <c:when test="${entry.action_result == 'LOGIN_SUCCESS'}">登录成功</c:when>
                <c:when test="${entry.action_result == 'LOGIN_FAILED'}"><span class="text-danger">登录失败</span></c:when>
                <c:when test="${entry.action_result == 'LOGIN_REQUIRED'}">需要登录</c:when>
                <c:when test="${entry.action_result == 'LOGOUT'}">退出登录</c:when>
                <c:when test="${entry.action_result == 'GRADE_SAVED'}">成绩已保存</c:when>
                <c:when test="${entry.action_result == 'GRADE_EMPTY'}">无有效成绩</c:when>
                <c:when test="${entry.action_result == 'GRADE_PARTIAL'}">部分保存</c:when>
                <c:when test="${entry.action_result == 'GRADE_FAILED'}">保存失败</c:when>
                <c:when test="${entry.action_result == 'DENIED'}">访问被拒绝</c:when>
                <c:when test="${entry.action_result == 'SERVER_ERROR'}">服务异常</c:when>
                <c:when test="${entry.action_result == 'REQUEST_ERROR'}">请求异常</c:when>
                <c:when test="${entry.action_result == 'REDIRECT'}">页面跳转</c:when>
                <c:otherwise>请求完成</c:otherwise>
              </c:choose>
            </td>
            <td class="text-end"><c:out value="${entry.duration_ms}"/></td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </div>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
