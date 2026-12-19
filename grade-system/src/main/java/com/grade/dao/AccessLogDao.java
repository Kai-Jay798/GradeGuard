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
    private static final int EVENT_PAGE_SIZE = 10;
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

    public List<Map<String, Object>> findForAnalysis(List<Long> ids) {
        return named.queryForList("SELECT " + LOG_FIELDS + ", session_ref FROM access_log "
                + "WHERE log_id IN (:ids) AND started_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY "
                + "ORDER BY started_at, log_id", Collections.singletonMap("ids", ids));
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
        if (params.containsKey("client")) {
            where += query.filters.get("client").length() == 32
                    ? " AND client_ref = :client" : " AND client_ref LIKE CONCAT(:client, '%')";
        }
        if (params.containsKey("sessionRef")) where += " AND session_ref = :sessionRef";
        if (params.containsKey("role")) where += " AND user_role = :role";
        if (params.containsKey("method")) where += " AND http_method = :method";
        if (params.containsKey("protocol")) where += " AND protocol = :protocol";
        if (params.containsKey("route")) where += " AND route = :route";
        if (params.containsKey("result")) where += " AND action_result = :result";
        if (AccessLogQuery.ERROR_STATUS.equals(params.get("status"))) {
            where += " AND status_code BETWEEN 400 AND 599";
        } else if (params.containsKey("status")) {
            where += " AND status_code = :status";
        }

        // 翻页时沿用首次查询的最大编号，避免审计页自身的请求挤动分页。
        Map<String, Object> counts = named.queryForMap(
                "SELECT COUNT(*) AS total, MAX(log_id) AS newest" + where, params);
        long total = ((Number) counts.get("total")).longValue();
        if (total == 0) return new AccessLogPage(Collections.emptyList(), 0, 1, 1, query.snapshot);
        // 从概览进入明细或按会话缩小时间线后仍保留原范围，便于回看同源的后续请求。
        long snapshot = query.snapshot != Long.MAX_VALUE
                ? query.snapshot : ((Number) counts.get("newest")).longValue();
        long pages = (total - 1) / query.size + 1;
        long page = Math.min(query.page, pages);
        params.put("snapshot", snapshot);
        if (query.focus != null) {
            // 只在首次定位时计算目标之前的记录数，时间相同的请求再按编号排序。
            params.put("focus", query.focus);
            long preceding = named.queryForObject("SELECT COUNT(*)" + where
                    + " AND (started_at, log_id) < (SELECT started_at, log_id" + where
                    + " AND log_id = :focus)", params, Long.class);
            page = preceding / query.size + 1;
        }
        params.put("size", query.size);
        params.put("offset", (page - 1) * query.size);
        String fields = query.timeline ? LOG_FIELDS + ", session_ref" : LOG_FIELDS;
        String order = query.timeline ? "started_at, log_id" : "log_id DESC";
        List<Map<String, Object>> rows = named.queryForList("SELECT " + fields + where
                + " ORDER BY " + order + " LIMIT :size OFFSET :offset", params);
        return new AccessLogPage(rows, total, page, pages, snapshot);
    }

    public List<Map<String, Object>> resultCounts(Timestamp start, Timestamp endExclusive, long maxLogId) {
        return jdbc.queryForList("SELECT action_result, COUNT(*) AS hits, MAX(log_id) AS newest "
                + "FROM access_log WHERE started_at >= ? AND started_at < ? AND log_id <= ? GROUP BY action_result",
                start, endExclusive, maxLogId);
    }

    public AccessLogPage events(Timestamp start, Timestamp endExclusive, long snapshot, long requestedPage) {
        Map<String, Object> params = new HashMap<>();
        params.put("start", start);
        params.put("end", endExclusive);
        params.put("snapshot", snapshot);
        params.put("results", AccessLogQuery.EVENT_RESULTS);
        String groups = " FROM access_log WHERE started_at >= :start AND started_at < :end "
                + "AND log_id <= :snapshot AND action_result IN (:results) "
                + "GROUP BY client_ref, action_result, UNIX_TIMESTAMP(started_at) DIV 3600";
        long total = named.queryForObject("SELECT COUNT(*) FROM (SELECT 1" + groups + ") grouped",
                params, Long.class);
        long pages = Math.max(1, (total + EVENT_PAGE_SIZE - 1) / EVENT_PAGE_SIZE);
        long page = Math.min(requestedPage, pages);
        params.put("size", EVENT_PAGE_SIZE);
        params.put("offset", (page - 1) * EVENT_PAGE_SIZE);
        List<Map<String, Object>> rows = named.queryForList(
                "SELECT client_ref, action_result, COUNT(*) AS hits, MIN(started_at) AS first_at, "
                + "MAX(started_at) AS last_at, MAX(log_id) AS newest" + groups
                + " ORDER BY last_at DESC, newest DESC LIMIT :size OFFSET :offset", params);
        return new AccessLogPage(rows, total, page, pages, snapshot);
    }

    public List<Map<String, Object>> dailyStatistics(Timestamp start, Timestamp endExclusive) {
        return jdbc.queryForList(
                "SELECT DATE(started_at) AS log_day, COUNT(*) AS hits, MAX(log_id) AS newest, "
                + "COUNT(DISTINCT client_ref) AS sources, SUM(status_code BETWEEN 400 AND 599) AS errors, "
                + "ROUND(AVG(duration_ms), 1) AS avg_ms, MAX(duration_ms) AS max_ms, "
                + "SUM(action_result = 'LOGIN_SUCCESS') AS successes, "
                + "SUM(action_result = 'LOGIN_FAILED') AS failures "
                + "FROM access_log WHERE started_at >= ? AND started_at < ? GROUP BY DATE(started_at)",
                start, endExclusive);
    }

    public Map<String, Object> statisticsBreakdown(Timestamp start, Timestamp endExclusive) {
        String range = " FROM access_log WHERE started_at >= ? AND started_at < ? ";
        Map<String, Object> groups = new HashMap<>();
        groups.put("statuses", jdbc.queryForList("SELECT status_code, COUNT(*) AS hits" + range
                + "GROUP BY status_code ORDER BY hits DESC, status_code", start, endExclusive));
        groups.put("roles", jdbc.queryForList("SELECT user_role, COUNT(*) AS hits" + range
                + "GROUP BY user_role ORDER BY hits DESC, user_role", start, endExclusive));
        groups.put("route", jdbc.queryForList("SELECT route, COUNT(*) AS hits" + range
                + "GROUP BY route ORDER BY hits DESC, route LIMIT 5", start, endExclusive));
        groups.put("client", jdbc.queryForList("SELECT client_ref AS client, COUNT(*) AS hits" + range
                + "GROUP BY client_ref ORDER BY hits DESC, client_ref LIMIT 5", start, endExclusive));
        return groups;
    }

    @Scheduled(fixedDelay = 3600000)
    public void purgeExpiredLogs() {
        jdbc.update("DELETE FROM access_log WHERE started_at < CURRENT_TIMESTAMP - INTERVAL 30 DAY");
    }
}
