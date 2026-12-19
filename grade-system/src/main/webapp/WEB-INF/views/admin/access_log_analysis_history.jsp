<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>分析记录 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<c:url value="/admin/access-logs" var="logUrl"/>
<main class="container audit-log">
  <div class="audit-heading">
    <div><h1>分析记录</h1><p>近 30 天内最近 50 次调用 · 北京时间 · 费用按高峰价估算</p></div>
    <div class="audit-actions">
      <a class="btn btn-outline-primary" href="${logUrl}/analysis/evaluation">AI 评测</a>
      <a class="btn btn-outline-primary" href="${logUrl}/analysis/history">刷新记录</a>
      <a class="btn btn-outline-primary" href="${logUrl}">返回访问日志</a>
    </div>
  </div>
  <c:choose>
    <c:when test="${empty records}">
      <p class="audit-section">暂无分析记录。<a href="${logUrl}">选择访问日志</a>，核对发送内容后即可发起分析。</p>
    </c:when>
    <c:otherwise>
      <div class="audit-table analysis-table">
        <table>
          <thead><tr><th>发起时间</th><th>调用类型</th><th>管理员</th><th>模型</th><th>状态</th><th>输入 / 输出 Token</th>
            <th>耗时 (ms)</th><th>估算费用 (元)</th></tr></thead>
          <tbody>
            <c:forEach items="${records}" var="item">
              <tr>
                <c:set var="detailId" value="${empty item.root_id ? item.analysis_id : item.root_id}"/>
                <c:set var="anchor" value=""/>
                <c:if test="${not empty item.root_id}"><c:set var="anchor" value="#turn-${item.turn_no}"/></c:if>
                <c:set var="detailUrl" value="${logUrl}/analysis/history/${detailId}${anchor}"/>
                <c:if test="${not empty item.evaluation_case}">
                  <c:set var="detailUrl" value="${logUrl}/analysis/evaluation?run=${item.analysis_id}#answer"/>
                </c:if>
                <td><a class="audit-detail-link" href="<c:out value='${detailUrl}'/>">
                  <fmt:formatDate value="${item.started_at}" pattern="MM-dd HH:mm:ss.SSS" timeZone="Asia/Shanghai"/> 详情</a></td>
                <td><c:choose><c:when test="${not empty item.evaluation_case}">样例评测</c:when>
                  <c:when test="${empty item.root_id}">首次分析</c:when>
                  <c:otherwise>第 ${item.turn_no} 轮追问</c:otherwise></c:choose></td>
                <td>#<c:out value="${item.admin_id}"/></td><td><c:out value="${item.model}"/></td>
                <td><c:out value="${item.message}"/></td>
                <td><c:out value="${item.prompt_tokens}" default="—"/> / <c:out value="${item.completion_tokens}" default="—"/></td>
                <td><c:out value="${item.duration_ms}" default="—"/></td>
                <td><c:out value="${item.estimated_yuan}" default="—"/></td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
