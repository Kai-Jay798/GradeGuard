<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:page title="个人信息" layout="compact">
  <header class="page-heading"><h1>个人信息</h1></header>
  <div class="split">
    <section class="stat-panel">
      <h2>任职信息</h2>
      <dl class="profile-list">
        <div><dt>工号</dt><dd><c:out value="${teacher.username}"/></dd></div>
        <div><dt>姓名</dt><dd><c:out value="${teacher.name}"/></dd></div>
        <div><dt>职称</dt><dd><c:out value="${teacher.title}" default="—"/></dd></div>
        <div><dt>学院</dt><dd><c:out value="${teacher.collegeName}" default="—"/></dd></div>
      </dl>
    </section>
    <section class="stat-panel">
      <h2>联系方式</h2>
      <form class="form-stack" method="post">
        <label>手机<input name="phone" type="tel" autocomplete="tel" maxlength="20" value="${fn:escapeXml(teacher.phone)}"></label>
        <div class="page-actions"><button class="btn btn-primary" type="submit">保存</button></div>
      </form>
    </section>
  </div>
</gg:page>
