package com.grade.dao;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Map;

@Repository
public class AccessLogDao {
    private final JdbcTemplate jdbc;

    public AccessLogDao(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public void record(Timestamp started, String source, String sessionRef, String role,
                       String method, String protocol, String route, int status,
                       long elapsed, String result) {
        jdbc.update("INSERT INTO access_log "
                + "(started_at, client_ref, session_ref, user_role, http_method, protocol, "
                + "route, status_code, duration_ms, action_result) VALUES (?,?,?,?,?,?,?,?,?,?)",
                started, source, sessionRef, role, method, protocol, route, status, elapsed, result);
    }

    public List<Map<String, Object>> recent() {
        return jdbc.queryForList("SELECT log_id, started_at, user_role, http_method, route, "
                + "status_code, duration_ms, action_result FROM access_log "
                + "WHERE started_at >= CURRENT_TIMESTAMP - INTERVAL 30 DAY "
                + "ORDER BY log_id DESC LIMIT 50");
    }

    @Scheduled(fixedDelay = 3600000)
    public void purgeExpiredLogs() {
        jdbc.update("DELETE FROM access_log WHERE started_at < CURRENT_TIMESTAMP - INTERVAL 30 DAY");
    }
}
