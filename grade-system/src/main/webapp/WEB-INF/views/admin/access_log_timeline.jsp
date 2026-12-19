<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>来源时间线 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-security.css">
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<fmt:setTimeZone value="Asia/Shanghai"/>
<c:url var="logs" value="/admin/access-logs"/>
<c:url var="pageUrl" value="/admin/access-logs/timeline"/>
<main class="container audit-log timeline">
  <div class="audit-heading">
    <div>
      <h1>来源时间线</h1>
      <c:if test="${empty filterError}">
        <p>匿名来源 <code>${filters.client}</code> · 同一来源可能包含多名用户</p>
      </c:if>
    </div>
    <div class="audit-actions">
      <a class="btn btn-outline-primary" href="${logs}/security">安全概览</a>
      <c:url var="listUrl" value="/admin/access-logs">
        <c:forEach items="${listParams}" var="item">
          <c:if test="${item.key != 'page'}"><c:param name="${item.key}" value="${item.value}"/></c:if>
        </c:forEach>
      </c:url>
      <a class="btn btn-outline-primary" href="${fn:escapeXml(listUrl)}">访问日志</a>
    </div>
  </div>
  <c:choose>
    <c:when test="${not empty filterError}">
      <p class="audit-section" role="alert"><c:out value="${filterError}"/></p>
    </c:when>
    <c:otherwise>
      <form class="audit-filters timeline-filters" method="get" action="${pageUrl}">
        <input type="hidden" name="client" value="${filters.client}">
        <c:if test="${not empty filters.sessionRef}">
          <input type="hidden" name="sessionRef" value="${filters.sessionRef}">
        </c:if>
        <label>开始时间
          <input type="datetime-local" name="from" value="${filters.from}">
        </label>
        <label>结束时间
          <input type="datetime-local" name="to" value="${filters.to}">
        </label>
        <label>处理结果
          <select name="result">
            <option value="">全部结果</option>
            <c:if test="${not empty filters.result and empty resultLabels[filters.result]}">
              <option selected><c:out value="${filters.result}"/></option>
            </c:if>
            <c:forEach items="${resultLabels}" var="result">
              <option value="${result.key}" ${filters.result == result.key ? 'selected' : ''}>${result.value}</option>
            </c:forEach>
          </select>
        </label>
        <label>每页
          <select name="size">
            <c:forEach items="10,20,50,100" var="size">
              <option value="${size}" ${pageSize == size ? 'selected' : ''}>${size} 条</option>
            </c:forEach>
          </select>
        </label>
        <div class="audit-actions">
          <a class="btn btn-outline-secondary" href="${pageUrl}?client=${filters.client}">近 30 天</a>
          <button class="btn btn-primary" type="submit">筛选</button>
        </div>
      </form>
      <div class="audit-summary">
        <strong>共 ${logPage.total} 条记录 · 北京时间从早到晚</strong>
        <c:if test="${not empty filters.sessionRef}">
          <c:url var="allSessions" value="/admin/access-logs/timeline">
            <c:forEach items="${listParams}" var="item">
              <c:if test="${item.key != 'sessionRef' and item.key != 'page'}">
                <c:param name="${item.key}" value="${item.value}"/>
              </c:if>
            </c:forEach>
          </c:url>
          <span>会话 <code>${fn:substring(filters.sessionRef, 0, 8)}…</code></span>
          <a href="${fn:escapeXml(allSessions)}">查看全部会话</a>
        </c:if>
      </div>
      <c:if test="${empty logPage.rows}">
        <p class="audit-section">所选范围内没有符合条件的记录。<a href="${pageUrl}?client=${filters.client}">查看该来源近 30 天记录</a></p>
      </c:if>
      <c:if test="${not empty logPage.rows}">
        <ol class="audit-section timeline-items">
          <c:forEach items="${logPage.rows}" var="entry">
            <c:url var="detailUrl" value="/admin/access-logs/${entry.log_id}">
              <c:param name="back" value="timeline"/>
              <c:forEach items="${listParams}" var="item"><c:param name="${item.key}" value="${item.value}"/></c:forEach>
            </c:url>
            <li id="log-${entry.log_id}" data-result="${fn:escapeXml(entry.action_result)}"
                class="${eventResults.contains(entry.action_result) ? 'timeline-alert' : ''}">
              <div class="timeline-time">
                <fmt:formatDate value="${entry.started_at}" pattern="HH:mm:ss.SSS"/>
                <span><fmt:formatDate value="${entry.started_at}" pattern="yyyy-MM-dd"/></span>
              </div>
              <div class="timeline-action">
                <div>
                  <strong><c:out value="${resultLabels[entry.action_result]}" default="${entry.action_result}"/></strong>
                  <span><c:out value="${roleLabels[entry.user_role]}" default="访客"/></span>
                </div>
                <code><c:out value="${entry.http_method}"/> <c:out value="${entry.route}"/></code>
              </div>
              <div class="timeline-meta">
                <span>HTTP ${entry.status_code} · ${entry.duration_ms} ms</span>
                <c:choose>
                  <c:when test="${empty entry.session_ref}"><span>无会话记录</span></c:when>
                  <c:when test="${empty filters.sessionRef}">
                    <c:url var="sessionUrl" value="/admin/access-logs/timeline">
                      <c:forEach items="${listParams}" var="item">
                        <c:if test="${item.key != 'page'}"><c:param name="${item.key}" value="${item.value}"/></c:if>
                      </c:forEach>
                      <c:param name="sessionRef" value="${entry.session_ref}"/>
                    </c:url>
                    <a class="timeline-session" href="${fn:escapeXml(sessionUrl)}" title="只看该会话">
                      会话 <c:out value="${fn:substring(entry.session_ref, 0, 8)}"/>…
                    </a>
                  </c:when>
                </c:choose>
              </div>
              <a class="audit-detail-link" href="${fn:escapeXml(detailUrl)}">#${entry.log_id} 详情</a>
            </li>
          </c:forEach>
        </ol>
      </c:if>
      <%@ include file="access_log_pages.jspf" %>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
