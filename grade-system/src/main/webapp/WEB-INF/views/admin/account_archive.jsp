<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:url var="archiveUrl" value="/admin/account-archive"/>
<c:set var="roles" value="${{'student':'学生', 'teacher':'教师', 'admin':'管理员',
                            'system':'系统初始化', 'database':'数据库操作'}}"/>
<c:set var="actions" value="${{'BASELINE':'初始建档', 'CREATED':'创建账号', 'RENAMED':'更改登录名',
                'PASSWORD_CHANGED':'修改密码', 'PASSWORD_RESET':'重置密码', 'DELETED':'删除账号'}}"/>
<gg:page title="账号变更存档">
  <header class="page-heading">
    <div>
      <h1>账号变更存档</h1>
      <p>保留最近 30 天的变更记录。账号以角色、内部编号和脱敏登录名标识。</p>
    </div>
    <div class="page-actions">
      <c:if test="${latest}">
        <label>
          <input type="checkbox" id="autoRefresh">
          每 10 秒刷新
        </label>
      </c:if>
      <a class="btn btn-primary" href="${archiveUrl}">${latest ? '立即刷新' : '返回最新记录'}</a>
    </div>
  </header>
  <p id="refreshError" role="status" class="text-danger" hidden>刷新失败，请点击“立即刷新”重试。</p>
  <section id="archiveRecords" class="stat-panel" aria-label="账号变更记录">
    <div class="record-list">
      <table class="records">
        <thead>
          <tr><th>存档时间</th><th>变更类型</th><th>账号</th><th>脱敏登录名</th><th>操作人</th></tr>
        </thead>
        <tbody>
          <c:if test="${empty events}">
            <tr><td colspan="5" class="stat-empty">暂无变更记录</td></tr>
          </c:if>
          <c:forEach items="${events}" var="entry">
            <tr>
              <td><fmt:formatDate value="${entry.recorded_at}" pattern="yyyy-MM-dd HH:mm:ss" timeZone="Asia/Shanghai"/></td>
              <td class="${entry.event_type == 'DELETED' ? 'text-danger' : ''}">
                <c:out value="${actions[entry.event_type]}"/>
              </td>
              <td><c:out value="${roles[entry.account_role]}"/> #<c:out value="${entry.account_id}"/></td>
              <td><c:out value="${entry.masked_login}"/></td>
              <td>
                <c:out value="${roles[entry.actor_role]}"/>
                <c:if test="${not empty entry.actor_id}"> #<c:out value="${entry.actor_id}"/></c:if>
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
    <c:if test="${not empty nextBefore}">
      <div class="page-actions records-footer"><a class="btn" href="${archiveUrl}?before=${nextBefore}">查看更早记录</a></div>
    </c:if>
  </section>
<c:if test="${latest}">
<script>
  const autoRefresh = document.getElementById('autoRefresh');
  let loading = false;
  async function refreshArchive() {
    if (!autoRefresh.checked || document.hidden || loading) return;
    loading = true;
    try {
      const response = await fetch(location.href, {cache: 'no-store'});
      if (response.redirected || response.status === 403) {
        location.reload();
        return;
      }
      if (!response.ok) throw new Error();
      const page = new DOMParser().parseFromString(await response.text(), 'text/html');
      const records = page.getElementById('archiveRecords');
      if (!records) throw new Error();
      if (autoRefresh.checked) {
        labelRecords(records);
        document.getElementById('archiveRecords').replaceWith(records);
      }
    } catch (error) {
      autoRefresh.checked = false;
      document.getElementById('refreshError').hidden = false;
    } finally {
      loading = false;
    }
  }
  autoRefresh.addEventListener('change', refreshArchive);
  document.addEventListener('visibilitychange', refreshArchive);
  setInterval(refreshArchive, 10000);
</script>
</c:if>
</gg:page>
