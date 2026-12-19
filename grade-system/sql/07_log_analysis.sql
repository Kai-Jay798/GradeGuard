USE grade_guard;

CREATE TABLE IF NOT EXISTS log_analysis (
    analysis_id CHAR(36) PRIMARY KEY,
    started_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    admin_id INT NOT NULL,
    model VARCHAR(64) NOT NULL,
    prompt_version VARCHAR(16) NOT NULL,
    log_ids JSON NOT NULL,
    status VARCHAR(24) NOT NULL,
    duration_ms BIGINT,
    prompt_tokens INT,
    cache_hit_tokens INT,
    completion_tokens INT,
    estimated_yuan DECIMAL(12,8),
    report JSON,
    INDEX idx_analysis_time (started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
