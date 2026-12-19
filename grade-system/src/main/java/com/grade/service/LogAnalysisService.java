package com.grade.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.grade.dao.AccessLogDao;
import com.grade.dao.LogAnalysisDao;
import com.grade.model.AccessLogQuery;
import com.grade.model.AnalysisPreview;
import com.grade.model.AnalysisResult;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.text.Normalizer;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;

@Service
public class LogAnalysisService {
    public static final int MAX_LOGS = 20;
    private static final Pattern SENSITIVE = Pattern.compile(
            "sk-[a-z0-9_-]{8,}|bearer\\s+\\S+|[a-z0-9_-]{28,}|\\d{7,}|[\\w.+-]+@[\\w.-]+"
            + "|(?:\\d{1,3}\\.){3}\\d{1,3}|(?:密码|口令|密钥|令牌|password|api[_ -]?key|token|cookie|jsessionid)\\s*[:=]\\s*\\S+",
            Pattern.CASE_INSENSITIVE);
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
        return sanitize(rows);
    }

    static List<Map<String, Object>> sanitize(List<Map<String, Object>> rows) {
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

    @SuppressWarnings("unchecked")
    public AnalysisPreview followUp(int adminId, Map<String, Object> record) {
        if (record.get("report") == null) throw new IllegalArgumentException("请先完成日志分析。");
        List<Map<String, Object>> turns = (List<Map<String, Object>>) record.get("turns");
        if (!turns.isEmpty() && "RUNNING".equals(turns.get(turns.size() - 1).get("status"))) {
            throw new IllegalArgumentException("正在生成回答，请稍后刷新。");
        }
        List<Long> ids = (List<Long>) record.get("logIds");
        AnalysisPreview preview = new AnalysisPreview(adminId, load(ids), record, turns);
        // 旧版报告首次追问时建立指纹，此后只允许使用相同的脱敏记录。
        Object expected = record.get("batch_hash");
        if (expected == null && !turns.isEmpty()) expected = turns.get(0).get("batch_hash");
        if (expected != null && !preview.batchHash.equals(expected)) {
            throw new IllegalArgumentException("本批日志内容已变更，请重新发起分析。");
        }
        return preview;
    }

    static String checkQuestion(String input) {
        if (input == null || input.length() > 200 || !input.matches("[^<>`\\p{Cc}\\p{Cf}]+")
                || input.trim().isEmpty() || input.matches("[\\p{Z}\\s]+")) {
            throw new IllegalArgumentException("请输入 1 到 200 个字符的单行问题，请使用纯文本。");
        }
        if (SENSITIVE.matcher(Normalizer.normalize(input, Normalizer.Form.NFKC)).find()) {
            throw new IllegalArgumentException("问题可能含有敏感信息，请改用日志编号、来源 C 或会话 S 代号。");
        }
        return input.trim();
    }

    public String analyze(AnalysisPreview preview, String input) {
        if (!isConfigured()) throw new IllegalStateException("请先配置本机 DeepSeek API Key。");
        String question = null;
        if (preview.sample != null) {
            question = checkQuestion(preview.sample.getQuestion());
        } else if (preview.rootId != null) {
            question = checkQuestion(input);
        }
        if (preview.sample == null && !preview.logsJson.equals(JSON.valueToTree(load(preview.ids)).toString())) {
            throw new IllegalArgumentException("所选日志已变化，请重新核对后提交。");
        }
        String id = UUID.randomUUID().toString();
        String version = question == null ? DeepSeekClient.PROMPT_VERSION : DeepSeekClient.FOLLOW_UP_VERSION;
        if (!history.reserve(id, DeepSeekClient.MODEL, version, preview, question)) {
            throw new IllegalStateException("已达到本机调用上限（每分钟 5 次、每 24 小时 60 次），请稍后再试。");
        }
        long started = System.nanoTime();
        AnalysisResult result = new AnalysisResult(AnalysisResult.Status.INTERRUPTED);
        try {
            result = client.analyze(preview, question);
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
        List<Long> ids = readInitialReport(row);
        if (row.get("report") != null) {
            List<Map<String, Object>> turns = history.turns((String) row.get("analysis_id"));
            for (Map<String, Object> turn : turns) readReport(turn, ids);
            row.put("turns", turns);
        }
        return row;
    }

    private static List<Long> readInitialReport(Map<String, Object> row) {
        try {
            List<Long> ids = JSON.readValue((String) row.get("ids"), new TypeReference<List<Long>>() {});
            if (ids == null || ids.isEmpty() || ids.size() > MAX_LOGS || ids.contains(null)) {
                throw new IllegalArgumentException();
            }
            row.put("logIds", ids);
            readReport(row, ids);
            return ids;
        } catch (JsonProcessingException | IllegalArgumentException invalid) {
            row.put("message", AnalysisResult.Status.INVALID.getMessage());
            return Collections.emptyList();
        }
    }

    public Map<String, Object> riskSummary(Timestamp start, Timestamp endExclusive) {
        Map<String, Integer> counts = new LinkedHashMap<>();
        for (String level : new String[]{"高", "中", "低", "待定"}) counts.put(level, 0);
        List<Map<String, Object>> recent = new ArrayList<>();
        Set<Long> logIds = new HashSet<>();
        int total = 0;
        for (Map<String, Object> row : history.successfulReports(start, endExclusive)) {
            List<Long> ids = readInitialReport(row);
            Map<?, ?> report = (Map<?, ?>) row.get("report");
            if (report == null) continue;
            counts.merge((String) report.get("severity"), 1, Integer::sum);
            total++;
            if (recent.size() < 3) {
                recent.add(row);
                logIds.addAll(ids);
            }
        }
        // 首份报告的保留期限可能晚于引用的原日志，批量检查详情链接是否可用。
        Set<Long> available = new HashSet<>();
        if (!logIds.isEmpty()) {
            for (Map<String, Object> log : logs.findForAnalysis(new ArrayList<>(logIds))) {
                available.add(((Number) log.get("log_id")).longValue());
            }
        }
        Map<String, Object> summary = new HashMap<>();
        summary.put("counts", counts);
        summary.put("total", total);
        summary.put("recent", recent);
        summary.put("available", available);
        return summary;
    }

    static void readReport(Map<String, Object> row, List<Long> ids) {
        AnalysisResult.Status status = statusOf(row);
        row.put("message", status.getMessage());
        if (status != AnalysisResult.Status.SUCCESS) return;
        try {
            JsonNode report = JSON.readTree((String) row.get("report_json"));
            if (row.get("root_id") == null && row.get("evaluation_case") == null) {
                if (!AnalysisResult.validReport(report, ids)) throw new IllegalArgumentException();
            } else {
                checkQuestion((String) row.get("question"));
                if (!AnalysisResult.validAnswer(report, ids)) throw new IllegalArgumentException();
            }
            row.put("report", JSON.convertValue(report, Map.class));
        } catch (JsonProcessingException | IllegalArgumentException invalid) {
            row.put("message", AnalysisResult.Status.INVALID.getMessage());
        }
    }

    private static AnalysisResult.Status statusOf(Map<String, Object> row) {
        return AnalysisResult.Status.valueOf((String) row.get("status"));
    }
}
