<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>访问日志详情 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<c:url value="${fromTimeline ? '/admin/access-logs/timeline' : '/admin/access-logs'}" var="backUrl">
  <c:forEach items="${listParams}" var="paramEntry">
    <c:param name="${paramEntry.key}" value="${paramEntry.value}"/>
  </c:forEach>
</c:url>
<c:if test="${not empty entry}">
  <c:set var="backUrl" value="${backUrl}#log-${entry.log_id}"/>
  <fmt:formatDate var="started" value="${entry.started_at}" pattern="yyyy-MM-dd HH:mm:ss.SSS" timeZone="Asia/Shanghai"/>
</c:if>
<main class="container audit-log audit-detail">
  <div class="audit-heading">
    <div>
      <h1>访问日志详情<c:if test="${not empty entry}"> #${entry.log_id}</c:if></h1>
      <c:if test="${not empty entry}"><p>${started}（北京时间）</p></c:if>
    </div>
    <div class="audit-actions">
      <a class="btn btn-outline-primary" href="${fn:escapeXml(backUrl)}">${fromTimeline ? '返回来源时间线' : '返回访问日志'}</a>
      <c:if test="${not empty entry}">
        <c:if test="${not fromTimeline}">
          <c:url var="timelineUrl" value="/admin/access-logs/timeline">
            <c:param name="client" value="${entry.client_ref}"/>
            <c:param name="focus" value="${entry.log_id}"/>
            <c:forEach items="from,to,sessionRef,snapshot" var="key">
              <c:if test="${not empty listParams[key]}"><c:param name="${key}" value="${listParams[key]}"/></c:if>
            </c:forEach>
          </c:url>
          <a class="btn btn-outline-primary" href="${fn:escapeXml(timelineUrl)}#log-${entry.log_id}">来源时间线</a>
        </c:if>
        <c:url value="/admin/access-logs/analysis" var="analysisUrl">
          <c:param name="id" value="${entry.log_id}"/>
          <c:forEach items="${listParams}" var="item">
            <c:param name="${item.key}" value="${item.value}"/>
          </c:forEach>
        </c:url>
        <a class="btn btn-primary" href="${fn:escapeXml(analysisUrl)}">智能分析</a>
      </c:if>
    </div>
  </div>
  <c:choose>
    <c:when test="${not empty detailError}">
      <p role="alert" class="audit-section"><c:out value="${detailError}"/></p>
    </c:when>
    <c:otherwise>
      <section class="audit-section">
        <h2>请求与响应</h2>
        <p class="audit-request"><code><c:out value="${entry.http_method}"/> <c:out value="${entry.route}"/> <c:out value="${entry.protocol}"/></code></p>
        <dl class="audit-metrics">
          <div>
            <dt>HTTP 状态码</dt>
            <dd class="${entry.status_code >= 400 ? 'text-danger' : ''}"><c:out value="${entry.status_code}"/></dd>
          </div>
          <div>
            <dt>处理结果</dt>
            <dd><c:out value="${resultLabels[entry.action_result]}" default="${entry.action_result}"/></dd>
          </div>
          <div><dt>响应耗时</dt><dd><c:out value="${entry.duration_ms}"/> ms</dd></div>
          <div><dt>用户角色</dt><dd><c:out value="${roleLabels[entry.user_role]}" default="访客"/></dd></div>
        </dl>
      </section>
      <section class="audit-section">
        <h2>来源与会话</h2>
        <dl class="audit-refs">
          <div>
            <dt>来源标识</dt>
            <dd>
              <code><c:out value="${entry.client_ref}"/></code>
              <c:url var="sourceUrl" value="/admin/access-logs"><c:param name="client" value="${entry.client_ref}"/></c:url>
              <a href="${fn:escapeXml(sourceUrl)}">查看同一来源</a>
            </dd>
          </div>
          <div>
            <dt>匿名会话标识</dt>
            <dd>
              <c:choose>
                <c:when test="${empty entry.session_ref}">无会话记录</c:when>
                <c:otherwise>
                  <code><c:out value="${entry.session_ref}"/></code>
                  <c:url var="sessionUrl" value="/admin/access-logs"><c:param name="sessionRef" value="${entry.session_ref}"/></c:url>
                  <a href="${fn:escapeXml(sessionUrl)}">查看同一会话</a>
                </c:otherwise>
              </c:choose>
            </dd>
          </div>
        </dl>
      </section>
      <section class="audit-section">
        <h2>原始日志摘要（已脱敏）</h2>
        <pre>${started} +08:00  log_id=${entry.log_id}
<c:out value="${entry.http_method}"/> <c:out value="${entry.route}"/> <c:out value="${entry.protocol}"/>
status_code=<c:out value="${entry.status_code}"/>  duration_ms=<c:out value="${entry.duration_ms}"/>  action_result=<c:out value="${entry.action_result}"/>
user_role=<c:out value="${entry.user_role}"/>  client_ref=<c:out value="${entry.client_ref}"/>
session_ref=<c:out value="${entry.session_ref}" default="-"/></pre>
      </section>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
