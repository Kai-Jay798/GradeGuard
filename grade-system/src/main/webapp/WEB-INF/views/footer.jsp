<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:if test="${not requestScope.localAssetsOnly}">
<!-- Bootstrap 5 JS Bundle -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</c:if>
<footer class="text-center text-muted py-3 mt-5 border-top" style="font-size:0.85em;">
  <div class="container">
    &copy; 2026 学生成绩发布系统 - 课程设计 | 网络应用开发实践
  </div>
</footer>
