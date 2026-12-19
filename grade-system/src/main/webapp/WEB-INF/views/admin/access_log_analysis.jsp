<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>智能分析 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
  <script defer src="${pageContext.request.contextPath}/static/js/log-analysis.js"></script>
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<c:url value="/admin/access-logs" var="logUrl"/>
<c:url value="/admin/access-logs" var="backUrl">
  <c:forEach items="${listParams}" var="item">
    <c:param name="${item.key}" value="${item.value}"/>
  </c:forEach>
</c:url>
<main class="container audit-log ${empty batch ? 'audit-detail' : ''}">
  <div class="audit-heading">
    <div>
      <h1>${empty record ? '智能分析' : '分析结果'}</h1>
      <c:if test="${not empty batch}">
        <p>DeepSeek V4.1 Flash · 已选 ${fn:length(batch)} 条日志 · 北京时间</p>
      </c:if>
      <c:if test="${not empty record}">
        <p><fmt:formatDate value="${record.started_at}" pattern="yyyy-MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/>
          · <c:out value="${record.model}"/> · 管理员 #<c:out value="${record.admin_id}"/></p>
      </c:if>
    </div>
    <div class="audit-actions">
      <c:if test="${not empty record.report}">
        <a class="btn btn-primary" href="#conversation">分析对话<c:if test="${not empty record.turns}"> · ${fn:length(record.turns)} 轮</c:if></a>
      </c:if>
      <a class="btn btn-outline-primary" href="${logUrl}/analysis/evaluation">AI 评测</a>
      <a class="btn btn-outline-primary" href="${logUrl}/analysis/history">分析记录</a>
      <a class="btn btn-outline-primary" href="${fn:escapeXml(backUrl)}">返回访问日志</a>
    </div>
  </div>
  <c:choose>
    <c:when test="${not empty analysisError}">
      <p role="alert" class="audit-section"><c:out value="${analysisError}"/></p>
    </c:when>
    <c:when test="${not empty batch}">
      <section class="audit-section analysis-note">
        <h2>核对发送内容</h2>
        <p>确认后，系统会将下表中的字段发给 DeepSeek，按实际用量计费。来源 C 和会话 S 仅在本批次内关联。</p>
        <c:choose>
          <c:when test="${empty confirmation}">
            <p role="status"><strong>本机尚未配置 DeepSeek API Key。</strong>
              在 GradeGuard 文件夹双击 <code>Configure-DeepSeek.cmd</code> 输入密钥，再依次运行
              <code>Stop-Local.cmd</code> 和 <code>Start-Local.cmd</code>，重新登录后即可分析。</p>
          </c:when>
          <c:otherwise>
            <form id="analysis-confirm" method="post" action="${logUrl}/analysis" class="analysis-bar">
              <input type="hidden" name="confirmation" value="${confirmation}">
              <span role="status">本次最多生成 1,200 个 Token</span>
              <button type="submit" class="btn btn-primary">确认并分析</button>
            </form>
          </c:otherwise>
        </c:choose>
      </section>
      <div class="audit-table analysis-table">
        <table aria-label="待发送的脱敏日志">
          <thead>
            <tr><th>编号</th><th>时间</th><th>来源</th><th>会话</th><th>角色</th><th>方法</th>
              <th>协议</th><th>路径模板</th><th>HTTP 状态</th><th>处理结果</th><th>耗时 (ms)</th></tr>
          </thead>
          <tbody>
            <c:forEach items="${batch}" var="row">
              <tr>
                <td><a class="audit-detail-link" href="${logUrl}/${row.id}">#${row.id}</a></td>
                <td>${row.time}</td><td>${row.source}</td><td><c:out value="${row.session}" default="—"/></td>
                <td><c:out value="${roleLabels[row.role]}" default="未知"/> <code><c:out value="${row.role}"/></code></td>
                <td><c:out value="${row.method}"/></td>
                <td><c:out value="${row.protocol}"/></td><td><code><c:out value="${row.route}"/></code></td>
                <td>${row.status}</td>
                <td><c:out value="${resultLabels[row.result]}" default="未知"/> <code><c:out value="${row.result}"/></code></td>
                <td>${row.ms}</td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </c:when>
    <c:otherwise>
      <c:set var="report" value="${record.report}"/>
      <c:choose>
        <c:when test="${empty report}">
          <p class="audit-section analysis-note" role="status"><c:out value="${record.message}"/></p>
        </c:when>
        <c:otherwise>
          <section class="audit-section analysis-report analysis-note">
            <h2>AI 生成，仅供参考</h2>
            <c:set var="riskClasses" value="${{'低':'risk-low','中':'risk-medium','高':'risk-high'}}"/>
            <dl class="audit-metrics">
              <div><dt>严重性</dt><dd class="${riskClasses[report.severity]}"><c:out value="${report.severity}"/></dd></div>
              <div><dt>模型置信度</dt><dd><c:out value="${report.confidence}"/>%</dd></div>
              <div><dt>可能的风险类型</dt><dd><c:out value="${report.riskType}"/></dd></div>
              <div><dt>引用日志</dt><dd>${fn:length(report.evidence)} 条</dd></div>
            </dl>
            <p><c:out value="${report.summary}"/></p>
          </section>
          <section class="audit-section analysis-report">
            <h2>证据与人工复核</h2>
            <dl class="audit-refs">
              <div><dt>关联证据</dt><dd>
                <c:forEach items="${report.evidence}" var="logId">
                  <a href="${logUrl}/${logId}">#${logId} 详情</a>
                </c:forEach>
              </dd></div>
              <div><dt>MITRE ATT&amp;CK</dt><dd>
                <c:if test="${empty report.techniques}">暂无充分依据</c:if>
                <c:forEach items="${report.techniques}" var="technique"><code><c:out value="${technique}"/></code></c:forEach>
              </dd></div>
              <div><dt>可疑指标 (IOC)</dt><dd>
                <c:if test="${empty report.indicators}">未识别到可疑指标</c:if>
                <c:forEach items="${report.indicators}" var="indicator"><span><c:out value="${indicator}"/></span></c:forEach>
              </dd></div>
              <div><dt>不确定性</dt><dd><c:out value="${report.uncertainty}"/></dd></div>
              <div><dt>建议下一步</dt><dd>
                <c:if test="${empty report.nextSteps}">暂无建议</c:if>
                <ul><c:forEach items="${report.nextSteps}" var="step"><li><c:out value="${step}"/></li></c:forEach></ul>
              </dd></div>
            </dl>
          </section>
          <%@ include file="access_log_conversation.jspf" %>
        </c:otherwise>
      </c:choose>
      <section class="audit-section analysis-report">
        <h2>首次分析调用详情</h2>
        <dl class="audit-refs">
          <div><dt>本次日志</dt><dd>
            <c:forEach items="${record.logIds}" var="logId"><a href="${logUrl}/${logId}">#${logId}</a></c:forEach>
          </dd></div>
          <div><dt>调用编号</dt><dd><c:out value="${record.analysis_id}"/></dd></div>
          <div><dt>提示词版本</dt><dd><c:out value="${record.prompt_version}"/></dd></div>
          <div><dt>耗时</dt><dd><c:out value="${record.duration_ms}" default="—"/> ms</dd></div>
          <div><dt>Token 用量</dt><dd>
            输入 <c:out value="${record.prompt_tokens}" default="—"/> · 缓存命中 <c:out value="${record.cache_hit_tokens}" default="—"/>
            · 输出 <c:out value="${record.completion_tokens}" default="—"/>
          </dd></div>
          <div><dt>费用估算</dt><dd>
            <c:choose>
              <c:when test="${empty record.estimated_yuan}">用量信息不足</c:when>
              <c:otherwise>¥${record.estimated_yuan}（按高峰价估算，实际以平台账单为准）</c:otherwise>
            </c:choose>
          </dd></div>
        </dl>
      </section>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
