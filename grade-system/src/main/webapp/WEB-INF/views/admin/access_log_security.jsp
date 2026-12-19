<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>安全概览 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-statistics.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-security.css">
</head>
<body class="audit-page statistics-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<fmt:setLocale value="zh_CN"/>
<fmt:setTimeZone value="Asia/Shanghai"/>
<c:url value="/admin/access-logs" var="logs"/>
<main class="container audit-log">
  <div class="audit-heading">
    <div>
      <h1>安全概览</h1>
      <c:if test="${not empty stats}">
        <p>${fn:substring(stats.from, 0, 10)} 至 <fmt:formatDate value="${stats.updated}" pattern="yyyy-MM-dd HH:mm:ss"/>（北京时间）</p>
      </c:if>
    </div>
    <div class="audit-actions">
      <nav class="period-tabs" aria-label="统计时段">
        <c:forEach items="1,7,30" var="days">
          <a href="${logs}/security?days=${days}" ${stats.days == days ? 'aria-current="page"' : ''}>
            <c:choose>
              <c:when test="${days == '1'}">今天</c:when>
              <c:otherwise>近 ${days} 天</c:otherwise>
            </c:choose>
          </a>
        </c:forEach>
      </nav>
      <a href="${logs}" class="btn btn-outline-primary">访问日志</a>
      <a href="${logs}/security?days=${empty stats ? 7 : stats.days}" class="btn btn-primary">刷新概览</a>
    </div>
  </div>
  <c:if test="${not empty filterError}"><p class="audit-section" role="alert"><c:out value="${filterError}"/></p></c:if>
  <c:if test="${not empty stats}">
    <c:url value="/admin/access-logs" var="rangeUrl">
      <c:param name="from" value="${stats.from}"/>
      <c:param name="to" value="${stats.to}"/>
      <c:param name="snapshot" value="${stats.snapshot}"/>
    </c:url>
    <c:set var="attempts" value="${stats.successes + stats.events.LOGIN_FAILED}"/>
    <section class="stat-summary" aria-label="登录与异常事件统计">
      <a class="stat-panel metric visits" <c:if test="${stats.successes > 0}">href="${fn:escapeXml(rangeUrl)}&amp;result=LOGIN_SUCCESS"</c:if>>
        <h2>登录成功</h2>
        <strong><fmt:formatNumber value="${stats.successes}"/> <small>次</small></strong>
        <span>共尝试登录 <fmt:formatNumber value="${attempts}"/> 次</span>
      </a>
      <a class="stat-panel metric errors" <c:if test="${stats.events.LOGIN_FAILED > 0}">href="${fn:escapeXml(rangeUrl)}&amp;result=LOGIN_FAILED"</c:if>>
        <h2>登录失败</h2>
        <strong><fmt:formatNumber value="${stats.events.LOGIN_FAILED}"/> <small>次</small></strong>
        <span>失败率
          <c:choose>
            <c:when test="${attempts > 0}"><fmt:formatNumber value="${stats.events.LOGIN_FAILED / attempts}" type="percent" maxFractionDigits="1"/></c:when>
            <c:otherwise>—</c:otherwise>
          </c:choose>
        </span>
      </a>
      <a class="stat-panel metric" <c:if test="${stats.events.DENIED > 0}">href="${fn:escapeXml(rangeUrl)}&amp;result=DENIED"</c:if>>
        <h2>访问被拒绝</h2>
        <strong><fmt:formatNumber value="${stats.events.DENIED}"/> <small>次</small></strong>
        <span>HTTP 403</span>
      </a>
      <a class="stat-panel metric" href="#events">
        <h2>合并后事件</h2>
        <strong><fmt:formatNumber value="${stats.groups.total}"/> <small>组</small></strong>
        <span>共 <fmt:formatNumber value="${stats.eventCount}"/> 条异常日志</span>
      </a>
    </section>

    <div class="security-charts">
      <section class="stat-panel">
        <div class="panel-title"><h2>异常日志分布</h2><span>按处理结果统计</span></div>
        <c:forEach items="${stats.events}" var="event">
          <a class="event-bar" data-result="${event.key}"
             <c:if test="${event.value > 0}">href="${fn:escapeXml(rangeUrl)}&amp;result=${event.key}"</c:if>>
            <span>${fn:startsWith(event.key, 'GRADE_') ? '成绩' : ''}${resultLabels[event.key]}</span>
            <span class="bar-track" aria-hidden="true"><i style="width: ${stats.eventCount == 0 ? 0 : event.value * 100.0 / stats.eventCount}%"></i></span>
            <b><fmt:formatNumber value="${event.value}"/> 条</b>
          </a>
        </c:forEach>
      </section>
      <section class="stat-panel">
        <div class="panel-title">
          <h2>AI 风险分布</h2>
          <a href="${logs}/analysis/history">分析记录 →</a>
        </div>
        <c:set var="ai" value="${stats.ai}"/>
        <c:choose>
          <c:when test="${ai.total == 0}">
            <p class="stat-empty">时段内暂无有效的业务首轮报告</p>
          </c:when>
          <c:otherwise>
            <div class="risk-strip" aria-hidden="true">
              <c:forEach items="${ai.counts}" var="level">
                <i data-level="${level.key}" style="width: ${level.value * 100.0 / ai.total}%"></i>
              </c:forEach>
            </div>
            <div class="risk-legend">
              <c:forEach items="${ai.counts}" var="level">
                <span data-level="${level.key}">${level.key} <b>${level.value}</b></span>
              </c:forEach>
            </div>
            <div class="report-heading">
              业务首轮报告共 ${ai.total} 份<c:if test="${ai.total > fn:length(ai.recent)}"> · 最近 ${fn:length(ai.recent)} 份</c:if>
            </div>
            <c:forEach items="${ai.recent}" var="row">
              <div class="risk-report">
                <a href="${logs}/analysis/history/${fn:escapeXml(row.analysis_id)}">
                  <span data-level="${row.report.severity}">${row.report.severity}</span>
                  <c:out value="${row.report.riskType}"/>
                </a>
                <span>置信度 ${row.report.confidence}%</span>
                <div class="report-evidence">
                  <c:forEach items="${row.report.evidence}" var="id" end="2">
                    <c:choose>
                      <c:when test="${ai.available.contains(id.longValue())}"><a href="${logs}/${id}">#${id}</a></c:when>
                      <c:otherwise><span>#${id} 已过期</span></c:otherwise>
                    </c:choose>
                  </c:forEach>
                  <c:if test="${fn:length(row.report.evidence) > 3}">等 ${fn:length(row.report.evidence)} 条</c:if>
                </div>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
      </section>
    </div>

    <section id="events" class="stat-panel">
      <div class="panel-title">
        <h2>异常事件</h2>
        <c:if test="${stats.groups.pages > 1}"><span>共 ${stats.groups.total} 组</span></c:if>
      </div>
      <p>按整点划分时段，合并同一小时内来源和处理结果相同的异常日志。点击条数可核对原始记录。</p>
      <c:if test="${empty stats.groups.rows}"><p class="stat-empty">时段内暂无异常事件</p></c:if>
      <c:if test="${not empty stats.groups.rows}">
        <div class="event-row event-headers" aria-hidden="true">
          <span>发生时间</span><span>处理结果</span><span>匿名来源</span><span>日志条数</span><span>同一时段</span>
        </div>
      </c:if>
      <c:forEach items="${stats.groups.rows}" var="group">
        <c:url var="eventUrl" value="/admin/access-logs">
          <c:param name="from" value="${group.from}"/>
          <c:param name="to" value="${group.to}"/>
          <c:param name="client" value="${group.client_ref}"/>
          <c:param name="result" value="${group.action_result}"/>
          <c:param name="snapshot" value="${stats.snapshot}"/>
        </c:url>
        <c:url var="timelineUrl" value="/admin/access-logs/timeline">
          <c:param name="focus" value="${group.newest}"/>
          <c:param name="from" value="${group.from}"/>
          <c:param name="to" value="${group.to}"/>
          <c:param name="client" value="${group.client_ref}"/>
          <c:param name="snapshot" value="${stats.snapshot}"/>
        </c:url>
        <div class="event-row" data-result="${fn:escapeXml(group.action_result)}">
          <span class="event-time">
            <fmt:formatDate var="firstTime" value="${group.first_at}" pattern="HH:mm:ss"/>
            <fmt:formatDate var="lastTime" value="${group.last_at}" pattern="HH:mm:ss"/>
            <fmt:formatDate value="${group.first_at}" pattern="MM-dd"/> ${firstTime}<c:if test="${firstTime != lastTime}"> – ${lastTime}</c:if>
          </span>
          <strong>${fn:startsWith(group.action_result, 'GRADE_') ? '成绩' : ''}${resultLabels[group.action_result]}</strong>
          <code title="${fn:escapeXml(group.client_ref)}"><c:out value="${fn:substring(group.client_ref, 0, 8)}"/>…<c:out value="${fn:substring(group.client_ref, 28, 32)}"/></code>
          <a class="event-logs" href="${fn:escapeXml(eventUrl)}">${group.hits} 条</a>
          <a class="event-timeline" href="${fn:escapeXml(timelineUrl)}#log-${group.newest}">来源时间线 →</a>
        </div>
      </c:forEach>
      <c:if test="${stats.groups.pages > 1}">
        <nav class="audit-pages" aria-label="异常事件分页">
          <span>第 ${stats.groups.number} / ${stats.groups.pages} 页</span>
          <c:set var="eventPage" value="${logs}/security?days=${stats.days}&amp;snapshot=${stats.snapshot}"/>
          <c:if test="${stats.groups.number > 1}">
            <a class="btn btn-outline-secondary" href="${eventPage}&amp;page=${stats.groups.number - 1}#events">上一页</a>
          </c:if>
          <c:if test="${stats.groups.number < stats.groups.pages}">
            <a class="btn btn-outline-secondary" href="${eventPage}&amp;page=${stats.groups.number + 1}#events">下一页</a>
          </c:if>
        </nav>
      </c:if>
    </section>
  </c:if>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
