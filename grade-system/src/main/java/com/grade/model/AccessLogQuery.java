package com.grade.model;

import java.sql.Timestamp;
import java.time.DateTimeException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.ResolverStyle;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class AccessLogQuery {
    private static final DateTimeFormatter MINUTE = DateTimeFormatter
            .ofPattern("uuuu-MM-dd'T'HH:mm").withResolverStyle(ResolverStyle.STRICT);
    public static final ZoneId SHANGHAI = ZoneId.of("Asia/Shanghai");
    public static final String ERROR_STATUS = "4xx/5xx";
    public static final List<String> EVENT_RESULTS = Collections.unmodifiableList(Arrays.asList(
            "LOGIN_FAILED", "DENIED", "REQUEST_ERROR", "SERVER_ERROR", "GRADE_PARTIAL", "GRADE_FAILED"));

    public final Map<String, String> filters = new LinkedHashMap<>();
    public final Timestamp start;
    public final Timestamp endExclusive;
    public final int size;
    public final long page;
    public final long snapshot;
    public final boolean timeline;
    public final Long focus;

    public AccessLogQuery(Map<String, String> params) {
        this(params, false);
    }

    public AccessLogQuery(Map<String, String> params, boolean timeline) {
        this.timeline = timeline;
        String[] keys = timeline
                ? new String[]{"from", "to", "client", "sessionRef", "result"}
                : new String[]{"from", "to", "client", "sessionRef", "role", "method", "protocol",
                        "status", "route", "result"};
        for (String key : keys) {
            String value = params.getOrDefault(key, "").trim();
            if (!value.isEmpty()) filters.put(key, value);
        }
        start = parseMinute(filters.get("from"), false);
        endExclusive = parseMinute(filters.get("to"), true);
        if (start != null && endExclusive != null && !start.before(endExclusive)) {
            throw new IllegalArgumentException("开始时间不能晚于结束时间。");
        }
        validate("client", "[0-9a-fA-F]{4,32}", "来源标识请填写开头 4 至 32 位十六进制字符。");
        if (timeline && filters.getOrDefault("client", "").length() != 32) {
            throw new IllegalArgumentException("请从安全概览或日志详情选择一个完整的匿名来源。");
        }
        validate("sessionRef", "(?i)[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}", "请填写完整的匿名会话标识。");
        validate("role", "student|teacher|admin|anonymous", "请选择有效的用户角色。");
        validate("status", "[1-5][0-9]{2}|" + ERROR_STATUS, "HTTP 状态码请填写 100 至 599 的整数或 4xx/5xx。");
        validate("route", "/[a-zA-Z0-9_./{}*-]{0,149}|\\(unmapped\\)", "请填写日志中的完整路径模板。");
        validate("result", "[A-Z][A-Z0-9_]{0,31}", "请选择有效的处理结果。");
        for (String key : new String[]{"method", "protocol"}) {
            filters.computeIfPresent(key, (name, value) -> value.toUpperCase(Locale.ROOT));
        }
        validate("method", "[A-Z0-9_-]{1,12}", "请输入有效的请求方法，例如 GET。");
        validate("protocol", "HTTP/[0-9]{1,5}(?:\\.[0-9]{1,5})?", "请输入有效的协议，例如 HTTP/1.1。");
        String pageSize = params.getOrDefault("size", timeline ? "10" : "50");
        if (!pageSize.matches("10|20|50|100")) {
            throw new IllegalArgumentException("每页可显示 10、20、50 或 100 条记录。");
        }
        size = Integer.parseInt(pageSize);
        page = positiveNumber(params.getOrDefault("page", params.getOrDefault("jump", "1")), "页码无效。");
        snapshot = positiveNumber(params.getOrDefault("snapshot", Long.toString(Long.MAX_VALUE)),
                "记录范围无效，请重新筛选。");
        focus = timeline && params.containsKey("focus") ? parseLogId(params.get("focus")) : null;
    }

    public Map<String, String> listParameters(long pageNumber, long maxLogId) {
        Map<String, String> params = new LinkedHashMap<>(filters);
        params.put("size", Integer.toString(size));
        params.put("page", Long.toString(pageNumber));
        if (maxLogId != Long.MAX_VALUE) params.put("snapshot", Long.toString(maxLogId));
        return params;
    }

    public static long parseLogId(String value) {
        return positiveNumber(value, "日志编号无效。");
    }

    private void validate(String key, String pattern, String message) {
        if (filters.containsKey(key) && !filters.get(key).matches(pattern)) {
            throw new IllegalArgumentException(message);
        }
    }

    private static Timestamp parseMinute(String value, boolean includeMinute) {
        if (value == null) return null;
        try {
            LocalDateTime minute = LocalDateTime.parse(value, MINUTE);
            if (includeMinute) minute = minute.plusMinutes(1);
            if (minute.getYear() < 1000 || minute.getYear() > 9999) {
                throw new IllegalArgumentException("所选时间超出数据库支持的日期范围。");
            }
            return Timestamp.from(minute.atZone(SHANGHAI).toInstant());
        } catch (DateTimeException invalid) {
            throw new IllegalArgumentException("请输入有效的日期和时间，精确到分钟。");
        }
    }

    private static long positiveNumber(String value, String message) {
        try {
            long number = Long.parseLong(value);
            if (number > 0) return number;
        } catch (NumberFormatException invalid) {
            // 非数字和超出范围的值使用同一条表单提示。
        }
        throw new IllegalArgumentException(message);
    }
}
