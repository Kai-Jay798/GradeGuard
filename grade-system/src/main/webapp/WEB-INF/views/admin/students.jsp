<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gg" tagdir="/WEB-INF/tags" %>
<gg:management entity="学生" endpoint="student" count="${fn:length(students)}" columns="学号,姓名,性别,班级,专业,学院">
  <jsp:attribute name="fields">
    <label>学号<input name="studentNo" required></label>
    <label>姓名<input name="name" required></label>
    <label>初始密码<input type="password" name="password" autocomplete="new-password" minlength="6" required></label>
    <label>性别<select name="gender"><option value="M">男</option><option value="F">女</option></select></label>
    <label>班级
      <select name="classId" required>
        <c:forEach items="${classes}" var="group">
          <option value="${group.classId}"><c:out value="${group.className}"/>（<c:out value="${group.majorName}"/>）</option>
        </c:forEach>
      </select>
    </label>
    <label>手机<input name="phone" type="tel" maxlength="20"></label>
    <label>邮箱<input name="email" type="email" maxlength="100"></label>
  </jsp:attribute>
  <jsp:body>
    <c:forEach items="${students}" var="s">
      <tr>
        <td><c:out value="${s.studentNo}"/></td>
        <td><c:out value="${s.name}"/></td>
        <td>${s.gender == 'M' ? '男' : '女'}</td>
        <td><c:out value="${s.className}"/></td>
        <td><c:out value="${s.majorName}"/></td>
        <td><c:out value="${s.collegeName}"/></td>
        <td class="row-actions">
          <button type="button" data-reset-id="${s.studentId}" aria-haspopup="dialog">重置密码</button>
          <a class="text-danger" href="${pageContext.request.contextPath}/admin/student/delete/${s.studentId}" data-confirm="确认删除该学生？">删除</a>
        </td>
      </tr>
    </c:forEach>
  </jsp:body>
</gg:management>
