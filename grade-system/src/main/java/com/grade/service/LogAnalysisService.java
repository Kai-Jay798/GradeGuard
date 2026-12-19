package com.grade.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.grade.dao.AccessLogDao;
import com.grade.dao.LogAnalysisDao;
import com.grade.model.AccessLogQuery;
import com.grade.model.AnalysisResult;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

@Service
public class LogAnalysisService {
    public static final int MAX_LOGS = 20;
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS")
            .withZone(AccessLogQuery.SHANGHAI);
    private final AccessLogDao logs;
    private final LogAnalysisDao history;
    private final DeepSeekClient client;

    public LogAnalysisService(AccessLogDao logs, LogAnalysisDao history, DeepSeekClient client) {
        this.logs = logs;
        this.history = history;
        this.client = client;
    }

    public boolean isConfigured() {
        return client.isConfigured();
    }

    public List<Map<String, Object>> preview(String[] selected) {
        if (selected == null || selected.length == 0 || selected.length > MAX_LOGS) {
            throw new IllegalArgumentException("请在当前页选择 1 至 " + MAX_LOGS + " 条日志。");
        }
        List<Long> ids = new ArrayList<>();
        for (String value : selected) {
            long id = AccessLogQuery.parseLogId(value);
            if (ids.contains(id)) throw new IllegalArgumentException("日志编号重复，请重新选择。");
            ids.add(id);
        }
        return load(ids);
    }

    private List<Map<String, Object>> load(List<Long> ids) {
        List<Map<String, Object>> rows = logs.findForAnalysis(ids);
        if (rows.size() != ids.size()) {
            throw new IllegalArgumentException("部分日志不存在或已超过 30 天保留期，请重新选择。");
        }
        Map<Object, String> sources = new HashMap<>();
        Map<Object, String> sessions = new HashMap<>();
        List<Map<String, Object>> batch = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", ((Number) row.get("log_id")).longValue());
            item.put("time", TIME.format(((Timestamp) row.get("started_at")).toInstant()));
            item.put("source", sources.computeIfAbsent(row.get("client_ref"), key -> "C" + (sources.size() + 1)));
            Object ref = row.get("session_ref");
            item.put("session", ref == null ? null : sessions.computeIfAbsent(ref, key -> "S" + (sessions.size() + 1)));
            item.put("role", field(row, "user_role", "admin|teacher|student|anonymous"));
            item.put("method", field(row, "http_method", "GET|HEAD|POST|PUT|PATCH|DELETE|OPTIONS|TRACE|CONNECT"));
            item.put("protocol", field(row, "protocol", "HTTP/[0-9]{1,5}(\\.[0-9]{1,5})?"));
            item.put("route", field(row, "route", "/[a-zA-Z0-9_./{}*-]{0,149}|\\(unmapped\\)"));
            item.put("status", row.get("status_code"));
            item.put("ms", row.get("duration_ms"));
            item.put("result", field(row, "action_result", "[A-Z][A-Z0-9_]{0,31}"));
            batch.add(item);
        }
        return batch;
    }

    private static String field(Map<String, Object> row, String name, String pattern) {
        String value = (String) row.get(name);
        return value != null && value.matches(pattern) ? value : "UNKNOWN";
    }

    public String analyze(int adminId, List<Map<String, Object>> preview) {
        if (!isConfigured()) throw new IllegalStateException("请先配置本机 DeepSeek API Key。");
        List<Long> ids = preview.stream().map(row -> (Long) row.get("id")).collect(Collectors.toList());
        List<Map<String, Object>> current = load(ids);
        if (!preview.equals(current)) {
            throw new IllegalArgumentException("所选日志已变化，请重新核对后提交。");
        }
        String id = UUID.randomUUID().toString();
        String data = JSON.valueToTree(current).toString();
        if (!history.reserve(id, adminId, DeepSeekClient.MODEL, DeepSeekClient.PROMPT_VERSION, ids.toString())) {
            throw new IllegalStateException("已达到本机调用上限（每分钟 5 次、每 24 小时 60 次），请稍后再试。");
        }
        long started = System.nanoTime();
        AnalysisResult result = new AnalysisResult(AnalysisResult.Status.INTERRUPTED);
        try {
            result = client.analyze(ids, data);
        } finally {
            history.finish(id, result, TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - started));
        }
        return id;
    }

    public List<Map<String, Object>> recent() {
        List<Map<String, Object>> rows = history.recent();
        for (Map<String, Object> row : rows) {
            row.put("message", statusOf(row).getMessage());
        }
        return rows;
    }

    public Map<String, Object> find(String id) {
        Map<String, Object> row = history.find(id);
        if (row == null) return null;
        AnalysisResult.Status status = statusOf(row);
        row.put("message", status.getMessage());
        try {
            List<Long> ids = JSON.readValue((String) row.get("ids"), new TypeReference<List<Long>>() {});
            row.put("logIds", ids);
            if (status == AnalysisResult.Status.SUCCESS) {
                JsonNode report = JSON.readTree((String) row.get("report_json"));
                if (!AnalysisResult.validReport(report, ids)) throw new IllegalArgumentException();
                row.put("report", JSON.convertValue(report, Map.class));
            }
        } catch (JsonProcessingException | IllegalArgumentException invalid) {
            row.put("message", AnalysisResult.Status.INVALID.getMessage());
        }
        return row;
    }

    private static AnalysisResult.Status statusOf(Map<String, Object> row) {
        return AnalysisResult.Status.valueOf((String) row.get("status"));
    }
}
