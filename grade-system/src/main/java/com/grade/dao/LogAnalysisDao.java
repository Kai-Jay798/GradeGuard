package com.grade.dao;

import com.grade.model.AnalysisPreview;
import com.grade.model.AnalysisResult;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Map;

@Repository
public class LogAnalysisDao {
    private static final String FIELDS = "analysis_id, started_at, admin_id, model, prompt_version, "
            + "CAST(log_ids AS CHAR) AS ids, status, duration_ms, prompt_tokens, cache_hit_tokens, "
            + "completion_tokens, estimated_yuan, root_id, turn_no, question, batch_hash, "
            + "evaluation_case, review_value, reviewer_id, reviewed_at";
    private static final String RECENT = " FROM log_analysis a WHERE started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY";
    private final JdbcTemplate jdbc;

    public LogAnalysisDao(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // 本机单实例在同一临界区检查配额、登记调用，网络请求在锁外执行。
    public synchronized boolean reserve(String id, String model, String version, AnalysisPreview preview, String question) {
        Boolean available = jdbc.queryForObject("SELECT COUNT(*) < 60 AND "
                + "COUNT(CASE WHEN started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 1 MINUTE THEN 1 END) < 5 "
                + "FROM log_analysis WHERE started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 1 DAY", Boolean.class);
        if (!Boolean.TRUE.equals(available)) return false;
        String insert = "INSERT INTO log_analysis (analysis_id, admin_id, model, prompt_version, "
                + "log_ids, batch_hash, status";
        if (preview.rootId == null) {
            jdbc.update(insert + ", evaluation_case, question) VALUES (?, ?, ?, ?, ?, ?, 'RUNNING', ?, ?)",
                    id, preview.adminId, model, version, preview.ids.toString(), preview.batchHash,
                    preview.sample == null ? null : preview.sample.getKey(), question);
            return true;
        }
        // 同一份报告的两个页面可能同时提交。唯一键确保同一轮只有一次外部调用。
        try {
            int saved = jdbc.update(insert + ", root_id, turn_no, question) "
                    + "SELECT ?, ?, ?, ?, log_ids, ?, 'RUNNING', analysis_id, ?, ?"
                    + RECENT + " AND analysis_id = ? AND root_id IS NULL AND status = 'SUCCESS'"
                    + " AND evaluation_case IS NULL AND log_ids = CAST(? AS JSON)",
                    id, preview.adminId, model, version, preview.batchHash, preview.turnNo, question,
                    preview.rootId, preview.ids.toString());
            if (saved == 0) throw new IllegalArgumentException("原分析已失效，请重新选择日志。");
        } catch (DuplicateKeyException duplicate) {
            throw new IllegalArgumentException("这轮追问已提交，请刷新分析结果后继续。");
        }
        return true;
    }

    public void finish(String id, AnalysisResult result, long elapsed) {
        jdbc.update("UPDATE log_analysis SET status = ?, duration_ms = ?, prompt_tokens = ?, "
                + "cache_hit_tokens = ?, completion_tokens = ?, estimated_yuan = ?, report = ? "
                + "WHERE analysis_id = ?", result.status.name(), elapsed, result.promptTokens,
                result.cacheHitTokens, result.completionTokens, result.estimatedYuan(),
                result.report == null ? null : result.report.toString(), id);
    }

    public List<Map<String, Object>> recent() {
        return jdbc.queryForList("SELECT " + FIELDS + RECENT
                + " AND (root_id IS NULL OR EXISTS (SELECT 1 FROM log_analysis r WHERE r.analysis_id = a.root_id"
                + " AND r.started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY)) ORDER BY started_at DESC LIMIT 50");
    }

    public Map<String, Object> find(String id) {
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT " + FIELDS
                + ", CAST(report AS CHAR) AS report_json" + RECENT
                + " AND analysis_id = ? AND root_id IS NULL AND evaluation_case IS NULL", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public List<Map<String, Object>> successfulReports(Timestamp start, Timestamp endExclusive) {
        return jdbc.queryForList("SELECT analysis_id, started_at, status, CAST(log_ids AS CHAR) AS ids, "
                + "CAST(report AS CHAR) AS report_json" + RECENT
                + " AND started_at >= ? AND started_at < ? AND status = 'SUCCESS'"
                + " AND root_id IS NULL AND evaluation_case IS NULL"
                + " ORDER BY started_at DESC, analysis_id DESC", start, endExclusive);
    }

    public List<Map<String, Object>> latestEvaluations() {
        return jdbc.queryForList("SELECT " + FIELDS + ", CAST(report AS CHAR) AS report_json"
                + " FROM log_analysis JOIN (SELECT analysis_id AS run_id, ROW_NUMBER() OVER "
                + "(PARTITION BY evaluation_case ORDER BY started_at DESC, analysis_id DESC) AS position_in_case"
                + RECENT + " AND evaluation_case IS NOT NULL) ranked"
                + " ON analysis_id = ranked.run_id WHERE ranked.position_in_case = 1");
    }

    public Map<String, Object> findEvaluation(String id) {
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT " + FIELDS
                + ", CAST(report AS CHAR) AS report_json" + RECENT
                + " AND analysis_id = ? AND evaluation_case IS NOT NULL", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public boolean review(String id, int adminId, String verdict, String previous) {
        return jdbc.update("UPDATE log_analysis SET review_value = ?, reviewer_id = ?, reviewed_at = CURRENT_TIMESTAMP(3)"
                + " WHERE analysis_id = ? AND evaluation_case IS NOT NULL AND status = 'SUCCESS'"
                + " AND started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY AND review_value <=> ?",
                verdict, adminId, id, previous) == 1;
    }

    public List<Map<String, Object>> turns(String rootId) {
        return jdbc.queryForList("SELECT " + FIELDS + ", CAST(report AS CHAR) AS report_json" + RECENT
                + " AND root_id = ? ORDER BY turn_no", rootId);
    }

    @Scheduled(fixedDelay = 3600000)
    public void cleanUp() {
        jdbc.update("UPDATE log_analysis SET status = 'INTERRUPTED' WHERE status = 'RUNNING' "
                + "AND started_at < CURRENT_TIMESTAMP(3) - INTERVAL 2 MINUTE");
        jdbc.update("DELETE FROM log_analysis WHERE started_at < CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY");
    }
}
