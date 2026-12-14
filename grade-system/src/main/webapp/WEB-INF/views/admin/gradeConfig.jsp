<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>成绩参数设置</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:800px;margin:20px auto;padding:0 20px;">
<h2>⚙️ 成绩等级参数</h2>
<table style="width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<tr style="background:#f1f3f4;"><th style="padding:10px;">等级</th><th>最低分</th><th>最高分</th><th>GPA</th><th>说明</th><th>操作</th></tr>
<c:forEach items="${configs}" var="cfg">
<tr style="border-bottom:1px solid #eee;"><td style="padding:10px;"><b>${cfg.gradeLevel}</b></td><td>${cfg.minScore}</td><td>${cfg.maxScore}</td><td>${cfg.gpa}</td><td>${cfg.description}</td>
<td><a href="${pageContext.request.contextPath}/admin/gradeConfig/delete/${cfg.configId}" style="color:#c5221f;font-size:0.85em;" onclick="return confirm('确认删除？')">删除</a></td></tr></c:forEach></table>
<h3 style="margin-top:20px;">新增/编辑</h3>
<form method="POST" action="${pageContext.request.contextPath}/admin/gradeConfig/save" style="background:#fff;padding:16px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);display:flex;gap:8px;flex-wrap:wrap;">
<input name="gradeLevel" placeholder="等级名称" required style="padding:8px;border:1px solid #ddd;border-radius:4px;">
<input name="minScore" placeholder="最低分" type="number" step="0.1" required style="padding:8px;border:1px solid #ddd;border-radius:4px;width:100px;">
<input name="maxScore" placeholder="最高分" type="number" step="0.1" required style="padding:8px;border:1px solid #ddd;border-radius:4px;width:100px;">
<input name="gpa" placeholder="GPA" type="number" step="0.1" required style="padding:8px;border:1px solid #ddd;border-radius:4px;width:80px;">
<input name="description" placeholder="说明" style="padding:8px;border:1px solid #ddd;border-radius:4px;">
<button type="submit" style="padding:8px 16px;background:#1a73e8;color:#fff;border:none;border-radius:4px;cursor:pointer;">保存</button></form>
<a href="${pageContext.request.contextPath}/admin/dashboard" style="display:inline-block;margin-top:16px;color:#1a73e8;">← 返回</a>
</div>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
