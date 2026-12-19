<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>访问日志 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<c:url value="/admin/access-logs" var="logUrl"/>
<main class="container audit-log">
  <div class="audit-heading">
    <div>
      <h1>访问日志</h1>
      <p>近 30 天 · 北京时间 · 结束时间包含所选分钟</p>
    </div>
    <div class="audit-actions">
      <a href="${logUrl}/analysis/evaluation" class="btn btn-outline-primary">AI 评测</a>
      <a href="${logUrl}/analysis/history" class="btn btn-outline-primary">分析记录</a>
      <a href="${logUrl}/statistics" class="btn btn-outline-primary">日志统计</a>
      <button type="submit" class="btn btn-outline-primary" form="filters">刷新记录</button>
    </div>
  </div>
  <form id="filters" class="audit-filters" method="get" action="${logUrl}">
    <label>开始时间
      <input type="datetime-local" name="from" value="${fn:escapeXml(filters.from)}">
    </label>
    <label>结束时间
      <input type="datetime-local" name="to" value="${fn:escapeXml(filters.to)}">
    </label>
    <label>来源标识
      <input id="client" name="client" placeholder="前 4 至 32 位" minlength="4" maxlength="32"
             pattern="[0-9A-Fa-f]{4,32}" value="${fn:escapeXml(filters.client)}">
    </label>
    <label>匿名会话标识
      <input name="sessionRef" placeholder="从日志详情获取" maxlength="36" minlength="36"
             value="${fn:escapeXml(filters.sessionRef)}">
    </label>
    <label>用户角色
      <select name="role">
        <option value="">全部角色</option>
        <option value="admin" ${filters.role == 'admin' ? 'selected' : ''}>管理员</option>
        <option value="teacher" ${filters.role == 'teacher' ? 'selected' : ''}>教师</option>
        <option value="student" ${filters.role == 'student' ? 'selected' : ''}>学生</option>
        <option value="anonymous" ${filters.role == 'anonymous' ? 'selected' : ''}>访客</option>
      </select>
    </label>
    <label>请求方法
      <input name="method" list="methods" maxlength="12" placeholder="全部方法" value="${fn:escapeXml(filters.method)}">
      <datalist id="methods">
        <option value="GET"></option><option value="POST"></option><option value="HEAD"></option>
        <option value="PUT"></option><option value="DELETE"></option><option value="OPTIONS"></option>
      </datalist>
    </label>
    <label>协议
      <input name="protocol" list="protocols" maxlength="16" placeholder="全部协议" value="${fn:escapeXml(filters.protocol)}">
      <datalist id="protocols">
        <option value="HTTP/1.0"></option><option value="HTTP/1.1"></option><option value="HTTP/2.0"></option>
      </datalist>
    </label>
    <label>HTTP 状态码
      <input name="status" list="statuses" maxlength="7" placeholder="例如 200 或 4xx/5xx"
             pattern="[1-5][0-9]{2}|4xx\/5xx" value="${fn:escapeXml(filters.status)}">
      <datalist id="statuses">
        <option value="4xx/5xx">全部异常请求</option>
        <option value="200"></option><option value="302"></option><option value="403"></option>
        <option value="404"></option><option value="500"></option>
      </datalist>
    </label>
    <label class="audit-wide">路径模板
      <input name="route" maxlength="150" placeholder="完整路径，例如 /admin/access-logs/{logId}"
             value="${fn:escapeXml(filters.route)}">
    </label>
    <label class="audit-wide">处理结果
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
  </form>
  <div class="audit-summary">
    <c:choose>
      <c:when test="${not empty filterError}">
        <strong role="alert" class="text-danger"><c:out value="${filterError}"/></strong>
      </c:when>
      <c:otherwise>
        <strong>共 ${logPage.total} 条记录</strong>
      </c:otherwise>
    </c:choose>
    <label>每页
      <select name="size" form="filters" onchange="this.form.requestSubmit()">
        <c:forEach items="10,20,50,100" var="size">
          <option value="${size}" ${pageSize == size ? 'selected' : ''}>${size} 条</option>
        </c:forEach>
      </select>
    </label>
    <div class="audit-actions">
      <a href="${logUrl}" class="btn btn-outline-secondary">重置</a>
      <button type="submit" class="btn btn-primary" form="filters">筛选</button>
    </div>
  </div>
  <c:if test="${empty filterError}">
  <form method="get" id="analysis-selection" action="${logUrl}/analysis" data-limit="${analysisLimit}">
    <c:forEach items="${listParams}" var="paramEntry">
      <input type="hidden" name="${paramEntry.key}" value="${fn:escapeXml(paramEntry.value)}">
    </c:forEach>
    <c:if test="${not empty logPage.rows}">
      <div class="analysis-bar">
        <label><input type="checkbox" id="select-page">
          <c:choose>
            <c:when test="${fn:length(logPage.rows) > analysisLimit}">选中前 ${analysisLimit} 条</c:when>
            <c:otherwise>全选本页</c:otherwise>
          </c:choose>
        </label>
        <span aria-live="polite" id="selection-count">已选 0 / ${analysisLimit} 条</span>
        <button class="btn btn-primary" type="submit" disabled>智能分析</button>
      </div>
    </c:if>
  <div class="audit-table">
    <table class="table table-hover align-middle text-nowrap mb-0">
      <thead class="table-light">
        <tr><th>选择</th><th>编号</th><th>请求时间</th><th>来源标识</th><th>角色</th><th>方法</th><th>协议</th><th>路径</th>
          <th>HTTP 状态</th><th>处理结果</th><th class="text-end">耗时 (ms)</th></tr>
      </thead>
      <tbody>
        <c:if test="${empty logPage.rows}">
          <tr><td colspan="11" class="text-center py-4">没有符合条件的访问记录。<a href="${logUrl}">查看全部</a></td></tr>
        </c:if>
        <c:forEach items="${logPage.rows}" var="entry">
          <c:url value="/admin/access-logs/${entry.log_id}" var="detailUrl">
            <c:forEach items="${listParams}" var="paramEntry">
              <c:param name="${paramEntry.key}" value="${paramEntry.value}"/>
            </c:forEach>
          </c:url>
          <tr id="log-${entry.log_id}">
            <td><input type="checkbox" name="id" value="${entry.log_id}" aria-label="选择日志 #${entry.log_id}"></td>
            <td><a class="audit-detail-link" href="${fn:escapeXml(detailUrl)}">#${entry.log_id} 详情</a></td>
            <td><fmt:formatDate value="${entry.started_at}" pattern="MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/></td>
            <td>
              <button type="button" class="audit-source" title="筛选同一来源 ${fn:escapeXml(entry.client_ref)}"
                      data-client="${fn:escapeXml(entry.client_ref)}"><c:out value="${fn:substring(entry.client_ref, 0, 8)}"/>…</button>
            </td>
            <td><c:out value="${roleLabels[entry.user_role]}" default="访客"/></td>
            <td><c:out value="${entry.http_method}"/></td>
            <td><c:out value="${entry.protocol}"/></td>
            <td><code class="text-body"><c:out value="${entry.route}"/></code></td>
            <td><c:out value="${entry.status_code}"/></td>
            <td class="${entry.action_result == 'LOGIN_FAILED' ? 'text-danger' : ''}">
              <c:out value="${resultLabels[entry.action_result]}" default="请求完成"/>
            </td>
            <td class="text-end"><c:out value="${entry.duration_ms}"/></td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </div>
  </form>
  <c:if test="${logPage.total > 0}">
    <form method="get" action="${logUrl}" class="audit-pages" aria-label="日志分页">
      <c:forEach items="${filters}" var="filter">
        <input type="hidden" name="${fn:escapeXml(filter.key)}" value="${fn:escapeXml(filter.value)}">
      </c:forEach>
      <input type="hidden" name="size" value="${pageSize}">
      <input type="hidden" name="snapshot" value="${logPage.snapshot}">
      <span>第 ${logPage.number} / ${logPage.pages} 页</span>
      <c:if test="${logPage.pages > 1}">
        <label>跳至 <input type="number" name="jump" min="1" max="${logPage.pages}" required
                         value="${logPage.number}" aria-label="目标页码"> 页</label>
        <button class="btn btn-outline-primary" type="submit">跳转</button>
        <button class="btn btn-outline-secondary" name="page" value="${logPage.number - 1}"
                formnovalidate ${logPage.number == 1 ? 'disabled' : ''}>上一页</button>
        <button class="btn btn-outline-secondary" name="page" value="${logPage.number + 1}"
                formnovalidate ${logPage.number == logPage.pages ? 'disabled' : ''}>下一页</button>
      </c:if>
    </form>
  </c:if>
  </c:if>
</main>
<script src="${pageContext.request.contextPath}/static/js/log-analysis.js"></script>
<script>
  document.querySelectorAll('.audit-source').forEach(button => {
    button.addEventListener('click', () => {
      document.getElementById('client').value = button.dataset.client;
      document.getElementById('filters').requestSubmit();
    });
  });
</script>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
