<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><title>修改密码</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css"></head><body>
<jsp:include page="/WEB-INF/views/header.jsp"/>
<div style="max-width:450px;margin:30px auto;padding:0 20px;">
<h2>修改密码</h2>
<div style="background:#fff;padding:24px;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
<form method="POST" onsubmit="return validate()">
<div style="margin-bottom:12px;"><label>原密码</label><input type="password" name="oldPassword" id="oldPwd" style="width:100%;padding:10px;border:1px solid #ddd;border-radius:6px;" required></div>
<div style="margin-bottom:12px;"><label>新密码</label><input type="password" name="newPassword" id="newPwd" style="width:100%;padding:10px;border:1px solid #ddd;border-radius:6px;" required placeholder="至少6位"></div>
<div style="margin-bottom:12px;"><label>确认新密码</label><input type="password" name="confirmPassword" id="confirmPwd" style="width:100%;padding:10px;border:1px solid #ddd;border-radius:6px;" required></div>
<button type="submit" style="width:100%;padding:10px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;">修改密码</button></form></div></div>
<script>function validate(){var n=document.getElementById('newPwd').value,c=document.getElementById('confirmPwd').value;if(n.length<6){alert('新密码至少6位');return false;}if(n!==c){alert('两次密码不一致');return false;}return true;}</script>
<jsp:include page="/WEB-INF/views/footer.jsp"/>
</body></html>
