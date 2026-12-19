package com.grade.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.grade.dao.LogAnalysisDao;
import com.grade.model.AnalysisPreview;
import com.grade.model.AnalysisResult;
import com.grade.model.EvaluationCase;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class EvaluationService {
    private static final ObjectMapper JSON = new ObjectMapper();
    private final LogAnalysisDao history;

    public EvaluationService(LogAnalysisDao history) {
        this.history = history;
    }

    public Map<String, Map<String, Object>> latest() {
        Map<String, Map<String, Object>> results = new HashMap<>();
        for (Map<String, Object> row : history.latestEvaluations()) {
            read(row);
            results.put((String) row.get("evaluation_case"), row);
        }
        return results;
    }

    public Map<String, Object> summarize(Collection<Map<String, Object>> results) {
        int answered = 0;
        int matched = 0;
        int reviewed = 0;
        int metered = 0;
        long input = 0;
        long output = 0;
        long duration = 0;
        BigDecimal cost = BigDecimal.ZERO;
        for (Map<String, Object> row : results) {
            if (row.get("report") != null) {
                answered++;
                if (Boolean.TRUE.equals(row.get("evidenceMatch"))) matched++;
                if (row.get("review_value") != null) reviewed++;
            }
            // 仅合计已返回完整用量的调用，包括输出校验失败但产生费用的情况。
            if (row.get("estimated_yuan") == null || row.get("duration_ms") == null
                    || row.get("prompt_tokens") == null || row.get("completion_tokens") == null) continue;
            metered++;
            input += ((Number) row.get("prompt_tokens")).longValue();
            output += ((Number) row.get("completion_tokens")).longValue();
            duration += ((Number) row.get("duration_ms")).longValue();
            cost = cost.add((BigDecimal) row.get("estimated_yuan"));
        }
        Map<String, Object> stats = new HashMap<>();
        stats.put("answered", answered);
        stats.put("matched", matched);
        stats.put("reviewed", reviewed);
        stats.put("metered", metered);
        stats.put("input", input);
        stats.put("output", output);
        stats.put("avgMs", metered > 0 ? Math.round((double) duration / metered) : null);
        stats.put("cost", cost.toPlainString());
        return stats;
    }

    public Map<String, Object> find(String id) {
        Map<String, Object> row = history.findEvaluation(id);
        if (row == null) throw new IllegalArgumentException("找不到这次评测，请核对编号和 30 天保留期。");
        read(row);
        return row;
    }

    @SuppressWarnings("unchecked")
    private void read(Map<String, Object> row) {
        try {
            EvaluationCase sample = EvaluationCase.valueOf((String) row.get("evaluation_case"));
            AnalysisPreview preview = new AnalysisPreview(((Number) row.get("admin_id")).intValue(), sample);
            if (!sample.getQuestion().equals(row.get("question")) || !preview.batchHash.equals(row.get("batch_hash"))
                    || !preview.ids.equals(Arrays.asList(JSON.readValue((String) row.get("ids"), Long[].class)))) {
                row.put("message", "样例内容已变化，无法复核本次结果。");
                return;
            }
            LogAnalysisService.readReport(row, preview.ids);
            Map<String, Object> report = (Map<String, Object>) row.get("report");
            if (report == null) return;
            List<Number> evidence = (List<Number>) report.get("evidence");
            List<Long> cited = evidence.stream().map(Number::longValue).collect(Collectors.toList());
            row.put("evidenceMatch", cited.size() == sample.getEvidence().size() && cited.containsAll(sample.getEvidence()));
        } catch (IllegalArgumentException | JsonProcessingException invalid) {
            row.put("message", AnalysisResult.Status.INVALID.getMessage());
        }
    }

    public void review(String id, int adminId, String verdict, String previous) {
        if (!Arrays.asList("符合", "部分符合", "不符合").contains(verdict)) {
            throw new IllegalArgumentException("请选择复核结论。");
        }
        if (find(id).get("report") == null) throw new IllegalArgumentException("仅可复核已完成的有效回答。");
        if (!history.review(id, adminId, verdict, previous.isEmpty() ? null : previous)) {
            throw new IllegalStateException("评测记录已更新或过期，请刷新后核对最新结论。");
        }
    }
}
