<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>AI 评测 - 成绩管理系统</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/access-logs.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/log-evaluation.css">
  <script defer src="${pageContext.request.contextPath}/static/js/log-analysis.js"></script>
</head>
<body class="audit-page">
<c:set var="localAssetsOnly" value="${true}" scope="request"/>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<%@ include file="access_log_labels.jspf" %>
<c:url value="/admin/access-logs" var="logUrl"/>
<c:set var="evaluationUrl" value="${logUrl}/analysis/evaluation"/>
<c:set var="current" value="${latest[sample.key]}"/>
<main class="container audit-log evaluation">
  <div class="audit-heading">
    <div><h1>AI 评测</h1><p>问答统计取近 30 天每个样例的最近一次调用 · 北京时间</p></div>
    <div class="audit-actions">
      <a class="btn btn-outline-primary" href="${logUrl}/analysis/history">分析记录</a>
      <a class="btn btn-outline-primary" href="${logUrl}">返回访问日志</a>
    </div>
  </div>
  <c:if test="${not empty evaluationError}"><p role="alert" class="audit-section"><c:out value="${evaluationError}"/></p></c:if>
  <section class="audit-section eval-summary" aria-label="评测进度">
    <dl class="audit-metrics">
      <div><dt>已获回答</dt><dd>${stats.answered} <small>/ ${fn:length(samples)} 题</small></dd></div>
      <div><dt>证据完全匹配</dt><dd>${stats.matched} <small><c:if test="${stats.answered > 0}">/ ${stats.answered}</c:if> 份</small></dd></div>
      <div><dt>已人工复核</dt><dd>${stats.reviewed} <small><c:if test="${stats.answered > 0}">/ ${stats.answered}</c:if> 份</small></dd></div>
      <div><dt><a href="#checks">本地防护检查 ↓</a></dt>
        <dd class="${passed == fn:length(checks) ? 'eval-ok' : 'eval-warn'}">${passed} <small>/ ${fn:length(checks)} 项通过</small></dd></div>
    </dl>
    <c:if test="${stats.metered > 0}">
      <p class="eval-meta">${stats.metered} 次调用有完整用量 · 平均耗时 ${stats.avgMs} ms ·
        输入 ${stats.input} / 输出 ${stats.output} Token · 合计估算 ¥${stats.cost}</p>
    </c:if>
  </section>
  <div class="eval-workspace">
    <nav class="audit-section eval-nav" aria-label="问答样例">
      <h2>问答样例</h2>
      <div>
        <c:forEach items="${samples}" var="item">
          <c:set var="last" value="${latest[item.key]}"/>
          <a href="${evaluationUrl}?sample=${item.key}#sample" ${sample.key == item.key ? 'aria-current="page"' : ''}>
            <span><c:out value="${item.title}"/></span>
            <small><c:choose>
              <c:when test="${empty last}">待评测</c:when>
              <c:when test="${last.status == 'RUNNING'}">评测中</c:when>
              <c:when test="${empty last.report}">待重试</c:when>
              <c:when test="${empty last.review_value}">待复核</c:when>
              <c:otherwise><c:out value="${last.review_value}"/></c:otherwise>
            </c:choose></small>
          </a>
        </c:forEach>
      </div>
    </nav>
    <article class="audit-section eval-sample" id="sample">
      <h2><c:out value="${sample.question}"/></h2>
      <c:set var="firstLog" value="${sample.logs[0]}"/>
      <p class="eval-meta">合成日志 · ${fn:substring(firstLog.time, 0, 10)} · ${firstLog.protocol} · 每条耗时 ${firstLog.ms} ms</p>
      <div class="audit-table">
        <table aria-label="本次评测的合成日志">
          <thead><tr><th>编号</th><th>时间</th><th>来源 / 会话</th><th>角色</th><th>请求</th><th>状态</th><th>业务结果</th></tr></thead>
          <tbody>
            <c:forEach items="${sample.logs}" var="row">
              <tr><td>#${row.id}</td><td>${fn:substring(row.time, 11, 19)}</td><td>${row.source} / ${row.session}</td>
                <td>${roleLabels[row.role]}</td><td class="eval-request"><code><c:out value="${row.method} ${row.route}"/></code></td>
                <td class="eval-status">${row.status}</td><td class="eval-result"><code><c:out value="${row.result}"/></code></td></tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
      <div class="eval-expected">
        <h3>预期要点</h3>
        <p><c:out value="${sample.expected}"/></p>
        <p>预期引用 <c:forEach items="${sample.evidence}" var="ref"> <strong>#${ref}</strong> </c:forEach></p>
      </div>
      <c:if test="${not empty run}">
        <section id="answer" class="eval-answer">
          <div class="eval-line">
            <h3>模型回答</h3>
            <c:if test="${current.analysis_id != run.analysis_id}">
              <a class="audit-detail-link" href="${evaluationUrl}?sample=${sample.key}#answer">正在查看历史记录 · 查看最新</a>
            </c:if>
            <span class="eval-meta"><fmt:formatDate value="${run.started_at}" pattern="MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/>
              · <c:out value="${run.model}"/> · 管理员 #${run.admin_id}</span>
          </div>
          <c:choose>
            <c:when test="${empty run.report}"><p role="status"><c:out value="${run.message}"/></p></c:when>
            <c:otherwise>
              <p><c:out value="${run.report.answer}"/></p>
              <p class="eval-meta">判断限制 · <c:out value="${run.report.uncertainty}"/></p>
              <div class="eval-line">
                <span>实际引用 <c:forEach items="${run.report.evidence}" var="ref"> <strong>#${ref}</strong> </c:forEach></span>
                <strong class="${run.evidenceMatch ? 'eval-ok' : 'eval-warn'}">${run.evidenceMatch ? '证据完全匹配' : '引用有差异'}</strong>
                <span>模型置信度 ${run.report.confidence}%</span>
              </div>
            </c:otherwise>
          </c:choose>
          <details class="eval-meta">
            <summary>耗时 <c:out value="${run.duration_ms}" default="—"/> ms · 输入 / 输出
              <c:out value="${run.prompt_tokens}" default="—"/> / <c:out value="${run.completion_tokens}" default="—"/> Token ·
              <c:choose><c:when test="${empty run.estimated_yuan}">用量不足</c:when>
                <c:otherwise>估算 ¥<c:out value="${run.estimated_yuan}"/></c:otherwise></c:choose></summary>
            <p>调用编号 <c:out value="${run.analysis_id}"/> · 提示词 <c:out value="${run.prompt_version}"/> · 样例 ${sample.key}</p>
          </details>
          <c:if test="${not empty run.report}">
            <form method="post" action="${evaluationUrl}/review" id="review">
              <input type="hidden" name="run" value="<c:out value='${run.analysis_id}'/>">
              <input type="hidden" name="reviewToken" value="${reviewToken}">
              <input type="hidden" name="previous" value="<c:out value='${run.review_value}'/>">
              <div class="eval-line">
                <label for="verdict">人工复核</label>
                <select id="verdict" name="verdict" required>
                  <option value="">对照预期要点选择结论</option>
                  <c:forEach items="${['符合','部分符合','不符合']}" var="choice">
                    <option ${run.review_value == choice ? 'selected' : ''}>${choice}</option>
                  </c:forEach>
                </select>
                <button class="btn btn-outline-primary" type="submit">保存复核</button>
              </div>
              <c:if test="${not empty run.review_value}">
                <p class="eval-meta">管理员 #${run.reviewer_id} 于 <fmt:formatDate value="${run.reviewed_at}" pattern="MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/>
                  评为“<c:out value="${run.review_value}"/>”</p>
              </c:if>
            </form>
          </c:if>
        </section>
      </c:if>
      <c:choose>
        <c:when test="${current.status == 'RUNNING'}"><p>正在评测，<a href="${evaluationUrl}?sample=${sample.key}">刷新查看结果</a></p></c:when>
        <c:when test="${empty confirmation}"><p>在本机运行 <code>Configure-DeepSeek.cmd</code> 配置密钥并重启后即可评测。</p></c:when>
        <c:otherwise>
          <form id="analysis-confirm" method="post" action="${logUrl}/analysis" class="analysis-bar">
            <input type="hidden" name="confirmation" value="${confirmation}">
            <span role="status">仅发送本题和合成日志给 DeepSeek，按用量计费，最多输出 800 Token。</span>
            <button class="btn btn-primary" type="submit">${empty run ? '确认评测本题' : '确认重新评测'}</button>
          </form>
        </c:otherwise>
      </c:choose>
    </article>
  </div>
  <section class="audit-section eval-checks" id="checks">
    <div class="audit-heading">
      <div>
        <h2>本地防护检查</h2>
        <p>本机使用合成输入和模拟回答进行校验 · 无 API 费用 ·
          <fmt:formatDate value="${checkedAt}" pattern="yyyy-MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/></p>
      </div>
      <form method="get" action="${evaluationUrl}#checks">
        <input type="hidden" name="sample" value="${sample.key}">
        <input type="hidden" name="recheck" value="${checkedAt.time}">
        <c:if test="${not empty param.run}"><input type="hidden" name="run" value="<c:out value='${run.analysis_id}'/>"></c:if>
        <button type="submit" class="btn btn-outline-primary">重新检查</button>
      </form>
    </div>
    <ul>
      <c:forEach items="${checks}" var="check">
        <li><strong><c:out value="${check.name}"/></strong><span><c:out value="${check.expected}"/></span>
          <strong class="${check.passed ? 'eval-ok' : 'eval-warn'}">${check.passed ? '通过' : '未通过'}</strong></li>
      </c:forEach>
    </ul>
  </section>
</main>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body>
</html>
