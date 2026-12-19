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

-- 本机启动时也会运行此文件。一次升级旧表，已有报告仍作为独立的首轮分析。
SET @analysis_upgrade = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'log_analysis' AND column_name = 'root_id'),
    'DO 0',
    'ALTER TABLE log_analysis
        ADD COLUMN root_id CHAR(36),
        ADD COLUMN turn_no INT,
        ADD COLUMN question VARCHAR(200),
        ADD COLUMN batch_hash CHAR(64),
        ADD UNIQUE KEY uq_analysis_turn (root_id, turn_no),
        ADD CONSTRAINT fk_analysis_root FOREIGN KEY (root_id) REFERENCES log_analysis(analysis_id) ON DELETE CASCADE'
);
PREPARE upgrade_analysis FROM @analysis_upgrade;
EXECUTE upgrade_analysis;
DEALLOCATE PREPARE upgrade_analysis;

-- 合成样例与业务日志共用调用审计及配额。评测的 log_ids 仅在对应样例内有效。
SET @evaluation_upgrade = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'log_analysis' AND column_name = 'evaluation_case'),
    'DO 0',
    'ALTER TABLE log_analysis
        ADD COLUMN evaluation_case VARCHAR(40),
        ADD COLUMN review_value VARCHAR(12),
        ADD COLUMN reviewer_id INT,
        ADD COLUMN reviewed_at TIMESTAMP(3) NULL,
        ADD INDEX idx_analysis_evaluation (evaluation_case, started_at)'
);
PREPARE upgrade_evaluation FROM @evaluation_upgrade;
EXECUTE upgrade_evaluation;
DEALLOCATE PREPARE upgrade_evaluation;
