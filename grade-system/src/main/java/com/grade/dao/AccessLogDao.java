package com.grade.dao;

import com.grade.model.AccessLogPage;
import com.grade.model.AccessLogQuery;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class AccessLogDao {
    private static final String LOG_FIELDS = "log_id, started_at, client_ref, user_role, http_method, "
            + "protocol, route, status_code, duration_ms, action_result";
    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    public AccessLogDao(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    public void record(Timestamp started, String source, String sessionRef, String role,
                       String method, String protocol, String route, int status,
                       long elapsed, String result) {
        jdbc.update("INSERT INTO access_log "
                + "(started_at, client_ref, session_ref, user_role, http_method, protocol, "
                + "route, status_code, duration_ms, action_result) VALUES (?,?,?,?,?,?,?,?,?,?)",
                started, source, sessionRef, role, method, protocol, route, status, elapsed, result);
    }

    public Map<String, Object> findRecent(long logId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT " + LOG_FIELDS + ", session_ref FROM access_log "
                + "WHERE log_id = ? AND started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY", logId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public AccessLogPage search(AccessLogQuery query) {
        Map<String, Object> params = new HashMap<>(query.filters);
        params.put("snapshot", query.snapshot);
        params.put("cutoff", jdbc.queryForObject(
                "SELECT CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY", Timestamp.class));
        String where = " FROM access_log WHERE started_at >= :cutoff AND log_id <= :snapshot";
        if (query.start != null) {
            where += " AND started_at >= :start";
            params.put("start", query.start);
        }
        if (query.endExclusive != null) {
            where += " AND started_at < :endExclusive";
            params.put("endExclusive", query.endExclusive);
        }
        if (params.containsKey("client")) where += " AND client_ref LIKE CONCAT(:client, '%')";
        if (params.containsKey("sessionRef")) where += " AND session_ref = :sessionRef";
        if (params.containsKey("role")) where += " AND user_role = :role";
        if (params.containsKey("method")) where += " AND http_method = :method";
        if (params.containsKey("protocol")) where += " AND protocol = :protocol";
        if (params.containsKey("status")) where += " AND status_code = :status";

        // 翻页时沿用首次查询的最大编号，避免审计页自身的请求挤动分页。
        Map<String, Object> counts = named.queryForMap(
                "SELECT COUNT(*) AS total, MAX(log_id) AS newest" + where, params);
        long total = ((Number) counts.get("total")).longValue();
        if (total == 0) return new AccessLogPage(Collections.emptyList(), 0, 1, 1, 0);
        long snapshot = ((Number) counts.get("newest")).longValue();
        long pages = (total - 1) / query.size + 1;
        long page = Math.min(query.page, pages);
        params.put("snapshot", snapshot);
        params.put("size", query.size);
        params.put("offset", (page - 1) * query.size);
        List<Map<String, Object>> rows = named.queryForList(
                "SELECT " + LOG_FIELDS + where
                + " ORDER BY log_id DESC LIMIT :size OFFSET :offset", params);
        return new AccessLogPage(rows, total, page, pages, snapshot);
    }

    @Scheduled(fixedDelay = 3600000)
    public void purgeExpiredLogs() {
        jdbc.update("DELETE FROM access_log WHERE started_at < CURRENT_TIMESTAMP - INTERVAL 30 DAY");
    }
}
