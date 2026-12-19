package com.grade.model;

import com.fasterxml.jackson.databind.JsonNode;

import java.math.BigDecimal;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class AnalysisResult {
    public enum Status {
        RUNNING("分析中"),
        SUCCESS("分析完成"),
        AUTH("DeepSeek 认证失败，请检查本机 API Key。"),
        BALANCE("DeepSeek 余额不足，请检查账户余额。"),
        BUSY("DeepSeek 请求过于频繁，请稍后再试。"),
        REQUEST("DeepSeek 拒绝了请求，请检查模型和接口参数。"),
        TIMEOUT("DeepSeek 响应超时，请稍后再试。"),
        NETWORK("无法连接 DeepSeek，请检查网络。"),
        UNAVAILABLE("DeepSeek 服务暂时不可用，请稍后再试。"),
        INVALID("模型回答不完整或未通过格式与证据校验，请缩小范围后重试。"),
        INTERRUPTED("调用中断，未收到完整结果。");

        private final String message;
        Status(String message) { this.message = message; }
        public String getMessage() { return message; }
    }

    public final Status status;
    public final JsonNode report;
    public final Integer promptTokens;
    public final Integer cacheHitTokens;
    public final Integer completionTokens;

    public AnalysisResult(Status status) {
        this(status, null, null);
    }

    public AnalysisResult(Status status, JsonNode report, JsonNode usage) {
        this.status = status;
        this.report = report;
        promptTokens = tokenCount(usage, "prompt_tokens");
        completionTokens = tokenCount(usage, "completion_tokens");
        Integer hits = tokenCount(usage, "prompt_cache_hit_tokens");
        cacheHitTokens = hits != null && promptTokens != null && hits <= promptTokens ? hits : null;
    }

    private static Integer tokenCount(JsonNode usage, String key) {
        if (usage == null) return null;
        JsonNode count = usage.path(key);
        if (!count.isIntegralNumber() || !count.canConvertToInt() || count.intValue() < 0) return null;
        return count.intValue();
    }

    public BigDecimal estimatedYuan() {
        if (promptTokens == null || completionTokens == null) return null;
        // 按 Flash 高峰价估算每百万 Token 的费用（分）。未返回缓存命中量时按全部未命中计。
        long hits = cacheHitTokens == null ? 0 : cacheHitTokens;
        return BigDecimal.valueOf(4 * hits + 200 * (promptTokens - hits) + 800L * completionTokens, 8);
    }

    public static boolean validReport(JsonNode report, List<Long> ids) {
        if (!validEvidence(report, ids) || report.size() != 9
                || !report.path("severity").asText().matches("低|中|高|待定")
                || !plainText(report.path("riskType"), 80)
                || !plainText(report.path("summary"), 600)) return false;

        JsonNode techniques = report.path("techniques");
        if (!techniques.isArray() || techniques.size() > 5) return false;
        for (JsonNode technique : techniques) {
            if (!technique.asText().matches("T[0-9]{4}(\\.[0-9]{3})?")) return false;
        }
        for (String field : new String[]{"indicators", "nextSteps"}) {
            JsonNode items = report.path(field);
            if (!items.isArray() || items.size() > 5) return false;
            for (JsonNode item : items) {
                if (!plainText(item, 200)) return false;
            }
        }
        return true;
    }

    public static boolean validAnswer(JsonNode answer, List<Long> ids) {
        return validEvidence(answer, ids) && answer.size() == 4 && plainText(answer.path("answer"), 600);
    }

    private static boolean validEvidence(JsonNode report, List<Long> ids) {
        if (report == null || !report.isObject()) return false;
        JsonNode confidence = report.path("confidence");
        if (!confidence.isInt() || confidence.intValue() < 0 || confidence.intValue() > 100
                || !plainText(report.path("uncertainty"), 300)) return false;
        JsonNode evidence = report.path("evidence");
        if (!evidence.isArray() || evidence.isEmpty() || evidence.size() > ids.size()) return false;
        Set<Long> remaining = new HashSet<>(ids);
        for (JsonNode id : evidence) {
            if (!id.isIntegralNumber() || !id.canConvertToLong() || !remaining.remove(id.longValue())) return false;
        }
        return true;
    }

    private static boolean plainText(JsonNode node, int limit) {
        if (!node.isTextual()) return false;
        String text = node.textValue();
        return text.length() <= limit && !text.trim().isEmpty()
                && text.matches("[^<>`\\p{Cc}\\p{Cf}]+");
    }
}
