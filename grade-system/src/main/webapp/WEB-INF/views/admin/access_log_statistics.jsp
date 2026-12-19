<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>日志统计 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-statistics.css">
  <script defer src="${pageContext.request.contextPath}/static/js/access-statistics.js"></script>
</head>
<body class="audit-page statistics-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<fmt:setLocale value="zh_CN"/>
<c:set var="today" value="${stats.today}"/>
<c:url var="logs" value="/admin/access-logs"/>
<c:url var="todayUrl" value="/admin/access-logs">
  <c:param name="from" value="${stats.todayFrom}"/>
  <c:param name="to" value="${stats.to}"/>
  <c:param name="snapshot" value="${stats.snapshot}"/>
</c:url>
<c:url var="weekUrl" value="/admin/access-logs">
  <c:param name="from" value="${stats.from}"/>
  <c:param name="to" value="${stats.to}"/>
  <c:param name="snapshot" value="${stats.snapshot}"/>
</c:url>
<main class="container audit-log">
  <div class="audit-heading">
    <div>
      <h1>日志统计</h1>
      <p>更新于 <fmt:formatDate value="${stats.updated}" pattern="yyyy-MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/>（北京时间）</p>
    </div>
    <div class="audit-actions">
      <a class="btn btn-outline-primary" href="${logs}/security">安全概览</a>
      <a class="btn btn-outline-primary" href="${logs}">访问日志</a>
      <a class="btn btn-primary" href="${logs}/statistics">刷新统计</a>
    </div>
  </div>

  <section class="stat-summary" aria-label="今日概览">
    <a class="stat-panel metric visits" <c:if test="${today.hits > 0}">href="${fn:escapeXml(todayUrl)}"</c:if>>
      <h2>今日访问量</h2>
      <strong><fmt:formatNumber value="${empty today ? 0 : today.hits}"/> <small>次</small></strong>
      <span>匿名来源 ${empty today ? 0 : today.sources} 个</span>
    </a>
    <a class="stat-panel metric errors" <c:if test="${today.errors > 0}">href="${fn:escapeXml(todayUrl)}&amp;status=4xx%2F5xx"</c:if>>
      <h2>今日异常请求</h2>
      <strong><fmt:formatNumber value="${empty today ? 0 : today.errors}"/> <small>次</small></strong>
      <span>HTTP 4xx / 5xx</span>
    </a>
    <div class="stat-panel metric">
      <h2>今日平均响应时间</h2>
      <c:choose>
        <c:when test="${empty today}">
          <strong>—</strong><span>今日暂无请求</span>
        </c:when>
        <c:otherwise>
          <strong><fmt:formatNumber value="${today.avg_ms}" pattern="#,##0.0"/> <small>ms</small></strong>
          <span>最长 <fmt:formatNumber value="${today.max_ms}"/> ms</span>
        </c:otherwise>
      </c:choose>
    </div>
    <div class="stat-panel metric">
      <h2>今日登录</h2>
      <strong><fmt:formatNumber value="${today.successes + today.failures}"/> <small>次</small></strong>
      <div class="login-results">
        <a <c:if test="${today.successes > 0}">href="${fn:escapeXml(todayUrl)}&amp;result=LOGIN_SUCCESS"</c:if>>成功 ${empty today ? 0 : today.successes}</a>
        <a <c:if test="${today.failures > 0}">href="${fn:escapeXml(todayUrl)}&amp;result=LOGIN_FAILED"</c:if>>失败 ${empty today ? 0 : today.failures}</a>
      </div>
    </div>
  </section>

  <h2 class="week-heading">近 7 天 <span>${fn:substring(stats.from, 5, 10)} 至 ${fn:substring(stats.to, 5, 10)}</span></h2>
  <div class="stat-charts">
    <section class="stat-panel trend">
      <h3>访问量趋势（次）</h3>
      <div class="trend-plot">
        <canvas aria-hidden="true"></canvas>
        <c:forEach items="${stats.trend}" var="day" varStatus="position">
          <c:url var="dayUrl" value="/admin/access-logs">
            <c:param name="from" value="${day.key}T00:00"/>
            <c:param name="to" value="${position.last ? stats.to : day.key.concat('T23:59')}"/>
            <c:param name="snapshot" value="${stats.snapshot}"/>
          </c:url>
          <a class="trend-day" data-hits="${day.value}" aria-label="${day.key}，${day.value} 次访问"
             <c:if test="${day.value > 0}">href="${fn:escapeXml(dayUrl)}"</c:if>>
            <b><fmt:formatNumber value="${day.value}"/></b>
            <span>${fn:substring(day.key, 5, 10)}</span>
          </a>
        </c:forEach>
      </div>
    </section>
    <section class="stat-panel roles">
      <h3>角色访问占比</h3>
      <c:choose>
        <c:when test="${stats.total == 0}"><p class="stat-empty">近 7 天暂无访问记录</p></c:when>
        <c:otherwise>
          <div class="role-chart">
            <a class="role-ring" href="${fn:escapeXml(weekUrl)}">
              <strong><fmt:formatNumber value="${stats.total}"/></strong>次访问
            </a>
            <div class="role-list">
              <c:forEach items="${stats.roles}" var="row">
                <a class="role-row" data-role="${fn:escapeXml(row.user_role)}" data-hits="${row.hits}"
                   href="${fn:escapeXml(weekUrl)}&amp;role=${fn:escapeXml(row.user_role)}">
                  <span><c:out value="${roleLabels[row.user_role]}" default="其他"/></span>
                  <b><fmt:formatNumber value="${row.hits}"/></b>
                  <span><fmt:formatNumber value="${row.hits / stats.total}" type="percent" maxFractionDigits="1"/></span>
                </a>
              </c:forEach>
            </div>
          </div>
        </c:otherwise>
      </c:choose>
    </section>
    <section class="stat-panel statuses">
      <h3>HTTP 状态码分布</h3>
      <c:if test="${empty stats.statuses}"><p class="stat-empty">暂无状态码记录</p></c:if>
      <c:forEach items="${stats.statuses}" var="row">
        <a class="bar-row" data-group="${fn:substring(row.status_code, 0, 1)}"
           href="${fn:escapeXml(weekUrl)}&amp;status=${row.status_code}">
          <span>${row.status_code}</span>
          <b><fmt:formatNumber value="${row.hits}"/> 次</b>
          <span><fmt:formatNumber value="${row.hits / stats.total}" type="percent" maxFractionDigits="1"/></span>
          <i aria-hidden="true" style="--share: ${row.hits * 100.0 / stats.total}%"></i>
        </a>
      </c:forEach>
    </section>
    <c:forEach items="route,client" var="group">
      <section class="stat-panel ranking">
        <h3>${group == 'route' ? '高频访问路径' : '匿名来源排行'} <span>前 5 名</span></h3>
        <c:if test="${empty stats[group]}"><p class="stat-empty">暂无排行数据</p></c:if>
        <c:forEach items="${stats[group]}" var="row" varStatus="position">
          <c:url var="rankUrl" value="/admin/access-logs">
            <c:param name="from" value="${stats.from}"/>
            <c:param name="to" value="${stats.to}"/>
            <c:param name="snapshot" value="${stats.snapshot}"/>
            <c:param name="${group}" value="${row[group]}"/>
          </c:url>
          <a class="bar-row" href="${fn:escapeXml(rankUrl)}">
            <span>${position.count}</span>
            <code title="${fn:escapeXml(row[group])}"><c:choose>
              <c:when test="${group == 'client'}"><c:out value="${fn:substring(row.client, 0, 8)}"/>…<c:out value="${fn:substring(row.client, 28, 32)}"/></c:when>
              <c:otherwise><c:out value="${row.route}"/></c:otherwise>
            </c:choose></code>
            <b><fmt:formatNumber value="${row.hits}"/> 次</b>
            <i aria-hidden="true" style="--share: ${row.hits * 100.0 / stats[group][0].hits}%"></i>
          </a>
        </c:forEach>
      </section>
    </c:forEach>
  </div>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
