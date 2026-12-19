package com.grade.dao;

import com.grade.model.AnalysisResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public class LogAnalysisDao {
    private static final String FIELDS = "analysis_id, started_at, admin_id, model, prompt_version, "
            + "CAST(log_ids AS CHAR) AS ids, status, duration_ms, prompt_tokens, cache_hit_tokens, "
            + "completion_tokens, estimated_yuan";
    private static final String RECENT = " FROM log_analysis WHERE started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY";
    private final JdbcTemplate jdbc;

    public LogAnalysisDao(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // 本机单实例在同一临界区检查配额、登记调用，网络请求在锁外执行。
    public synchronized boolean reserve(String id, int adminId, String model, String version, String ids) {
        Boolean available = jdbc.queryForObject("SELECT COUNT(*) < 60 AND "
                + "COUNT(CASE WHEN started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 1 MINUTE THEN 1 END) < 5 "
                + "FROM log_analysis WHERE started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 1 DAY", Boolean.class);
        if (!Boolean.TRUE.equals(available)) return false;
        jdbc.update("INSERT INTO log_analysis (analysis_id, admin_id, model, prompt_version, log_ids, status) "
                + "VALUES (?, ?, ?, ?, ?, 'RUNNING')", id, adminId, model, version, ids);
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
        return jdbc.queryForList("SELECT " + FIELDS + RECENT + " ORDER BY started_at DESC LIMIT 50");
    }

    public Map<String, Object> find(String id) {
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT " + FIELDS
                + ", CAST(report AS CHAR) AS report_json" + RECENT + " AND analysis_id = ?", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    @Scheduled(fixedDelay = 3600000)
    public void cleanUp() {
        jdbc.update("UPDATE log_analysis SET status = 'INTERRUPTED' WHERE status = 'RUNNING' "
                + "AND started_at < CURRENT_TIMESTAMP(3) - INTERVAL 2 MINUTE");
        jdbc.update("DELETE FROM log_analysis WHERE started_at < CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY");
    }
}
