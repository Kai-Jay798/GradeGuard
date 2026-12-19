<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ attribute name="entity" required="true" %>
<%@ attribute name="endpoint" required="true" %>
<%@ attribute name="count" required="true" %>
<%@ attribute name="columns" required="true" %>
<%@ attribute name="fields" fragment="true" required="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<c:set var="heading" value="${endpoint == 'gradeConfig' ? '成绩参数设置' : entity.concat('管理')}"/>
<gg:page title="${heading}">
  <header class="page-heading">
    <h1>${heading}</h1>
    <div class="page-actions">
      <a class="btn" href="<c:url value='/admin/dashboard'/>">返回概览</a>
      <button class="btn btn-primary" type="button" aria-haspopup="dialog" id="addRecord">添加${entity}</button>
    </div>
  </header>
  <section class="stat-panel">
    <div class="panel-title"><h2>${entity}列表</h2><span>共 ${count} 条</span></div>
    <div class="record-list">
      <table class="records" aria-label="${entity}列表">
        <thead><tr>
          <c:forEach items="${fn:split(columns, ',')}" var="column"><th scope="col">${column}</th></c:forEach>
          <th scope="col">操作</th>
        </tr></thead>
        <tbody>
          <jsp:doBody/>
          <c:if test="${count == 0}">
            <tr><td class="stat-empty" colspan="${fn:length(fn:split(columns, ',')) + 1}">暂无${entity}记录</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </section>
  <dialog class="edit-dialog" id="addForm" aria-labelledby="addTitle">
    <h2 id="addTitle">添加${entity}</h2>
    <form method="post" action="<c:url value='/admin/${endpoint}/save'/>" class="form-grid">
      <jsp:invoke fragment="fields"/>
      <div class="page-actions">
        <button class="btn" id="cancelAdd" type="button">取消</button>
        <button class="btn btn-primary" type="submit">保存</button>
      </div>
    </form>
  </dialog>
  <c:if test="${endpoint == 'student' or endpoint == 'teacher'}">
    <dialog class="edit-dialog" id="resetDialog" aria-labelledby="resetTitle">
      <h2 id="resetTitle">重置${entity}密码 · <span id="resetLogin"></span></h2>
      <form method="post" class="form-stack" data-reset-url="<c:url value='/admin/${endpoint}/reset-pwd/'/>">
        <input type="hidden" name="resetToken" value="<c:out value='${sessionScope.passwordResetToken}'/>">
        <label>新密码<input id="newPwd" type="password" name="newPassword" autocomplete="new-password" minlength="6" required autofocus></label>
        <label>确认新密码<input id="confirmPwd" type="password" name="confirmPassword" autocomplete="new-password" minlength="6" required></label>
        <div class="page-actions">
          <button class="btn" type="button" id="cancelReset">取消</button>
          <button class="btn btn-primary" type="submit">确认重置</button>
        </div>
      </form>
    </dialog>
  </c:if>
</gg:page>
