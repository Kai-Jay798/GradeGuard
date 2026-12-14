USE grade_guard;

CREATE TABLE IF NOT EXISTS access_log (
    log_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    started_at TIMESTAMP(3) NOT NULL,
    client_ref CHAR(32) NOT NULL,
    session_ref CHAR(36),
    user_role VARCHAR(16) NOT NULL,
    http_method VARCHAR(12) NOT NULL,
    protocol VARCHAR(16) NOT NULL,
    route VARCHAR(150) NOT NULL,
    status_code SMALLINT NOT NULL,
    duration_ms BIGINT NOT NULL,
    action_result VARCHAR(32) NOT NULL,
    INDEX idx_access_time (started_at),
    INDEX idx_access_client (client_ref, started_at),
    INDEX idx_access_session (session_ref, started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='脱敏访问日志，保留 30 天';
