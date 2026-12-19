<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ attribute name="total" type="java.lang.Integer" required="true" %>
<%@ attribute name="unit" required="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<section class="stat-panel level-panel">
  <h2>成绩等级分布</h2>
  <c:choose>
    <c:when test="${total > 0}">
      <div class="role-chart">
        <div class="role-ring"><strong>${total}</strong>${unit}</div>
        <div class="role-list">
          <c:forEach items="${levels}" var="level">
            <div class="role-row" data-grade="${fn:escapeXml(level.key)}" data-hits="${level.value}">
              <span><c:out value="${level.key}"/></span>
              <b>${level.value}</b>
              <span><fmt:formatNumber value="${level.value / total}" type="percent" maxFractionDigits="1"/></span>
            </div>
          </c:forEach>
        </div>
      </div>
      <script defer src="<c:url value='/static/js/access-statistics.js'/>"></script>
    </c:when>
    <c:otherwise><p class="stat-empty">暂无成绩记录</p></c:otherwise>
  </c:choose>
</section>
