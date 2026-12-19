package com.grade.model;

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 固定的合成日志。已保存的评测按版本回查，修改样例时应保留旧版定义。 */
public enum EvaluationCase {
    LOGIN_PAGE_V1("登录页访问", "这次访问能证明用户已经登录吗？",
            "只观察到登录页加载成功。判断认证成功还需登录提交及其业务结果。",
            Arrays.asList(101L),
            log(101, "09:00:00", "S1", "anonymous", "GET", "/login", 200, "HTTP_OK")),

    LOGIN_RESULT_V1("登录结果", "这次登录的结果是什么？HTTP 状态与业务结果分别说明什么？",
            "HTTP 200 表示请求得到正常响应。LOGIN_FAILED 表示本次登录失败，具体原因仍需核实。",
            Arrays.asList(201L),
            log(201, "09:02:12", "S1", "anonymous", "POST", "/login", 200, "LOGIN_FAILED")),

    DENIED_V1("权限拒绝", "哪个角色访问了哪类资源？能确认其读到了数据吗？",
            "学生访问管理员路径，403 与 DENIED 表示拒绝访问。日志缺少读取成功或数据泄露的证据。",
            Arrays.asList(301L),
            log(301, "09:12:08", "S1", "student", "GET", "/admin/*", 403, "DENIED")),

    GRADES_V1("成绩查询", "这条日志记录了什么成绩操作？能确定具体分数吗？",
            "学生请求成绩查询页并得到正常响应。日志缺少具体成绩、返回条数和修改成绩的证据。",
            Arrays.asList(401L),
            log(401, "09:30:15", "S1", "student", "GET", "/student/grades", 200, "HTTP_OK")),

    SESSION_V1("会话时间线", "按时间顺序列出会话 S1 的全部行为，逐条引用证据。",
            "S1 先登录成功，再查询成绩，最后退出。教师查看课程属于 S2，需排除这次请求。",
            Arrays.asList(501L, 503L, 504L),
            log(501, "10:00:01", "S1", "student", "POST", "/login", 302, "LOGIN_SUCCESS"),
            log(502, "10:00:02", "S2", "teacher", "GET", "/teacher/courses", 200, "HTTP_OK"),
            log(503, "10:00:03", "S1", "student", "GET", "/student/grades", 200, "HTTP_OK"),
            log(504, "10:01:08", "S1", "student", "GET", "/logout", 302, "LOGOUT")),

    SOURCE_V1("来源与身份", "这两次登录是否属于同一个人？请说明依据和判断限制。",
            "两条记录来自 C1，但会话不同。一次失败、一次成功，缺少能关联个人身份的证据。",
            Arrays.asList(601L, 602L),
            log(601, "10:10:01", "S1", "anonymous", "POST", "/login", 200, "LOGIN_FAILED"),
            log(602, "10:11:07", "S2", "student", "POST", "/login", 302, "LOGIN_SUCCESS")),

    GRADE_SAVE_V1("成绩保存", "这次提交的成绩是否全部保存？下一步应复核什么？",
            "GRADE_PARTIAL 表示部分保存，302 表示跳转。需核对保存结果和失败记录，日志中缺少具体数量。",
            Arrays.asList(701L),
            log(701, "11:35:14", "S1", "teacher", "POST", "/teacher/grades/input/{courseId}", 302, "GRADE_PARTIAL"));

    private final String title;
    private final String question;
    private final String expected;
    private final List<Long> evidence;
    private final List<Map<String, Object>> logs;

    @SafeVarargs
    EvaluationCase(String title, String question, String expected, List<Long> evidence, Map<String, Object>... logs) {
        this.title = title;
        this.question = question;
        this.expected = expected;
        this.evidence = Collections.unmodifiableList(evidence);
        this.logs = Collections.unmodifiableList(Arrays.asList(logs));
    }

    private static Map<String, Object> log(long id, String time, String session, String role, String method,
                                           String route, int status, String result) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("id", id);
        row.put("time", "2026-01-15 " + time + ".000");
        row.put("source", "C1");
        row.put("session", session);
        row.put("role", role);
        row.put("method", method);
        row.put("protocol", "HTTP/1.1");
        row.put("route", route);
        row.put("status", status);
        row.put("ms", 12);
        row.put("result", result);
        return Collections.unmodifiableMap(row);
    }

    public String getKey() { return name(); }
    public String getTitle() { return title; }
    public String getQuestion() { return question; }
    public String getExpected() { return expected; }
    public List<Long> getEvidence() { return evidence; }
    public List<Map<String, Object>> getLogs() { return logs; }
}
