USE grade_guard;

-- 账号删除后仍保留审计记录，因此账号编号不设置外键。
CREATE TABLE IF NOT EXISTS account_archive (
    event_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    recorded_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    account_role ENUM('student', 'teacher', 'admin') NOT NULL,
    account_id INT NOT NULL,
    masked_login VARCHAR(10) NOT NULL,
    event_type ENUM('BASELINE', 'CREATED', 'RENAMED', 'PASSWORD_CHANGED',
                    'PASSWORD_RESET', 'DELETED') NOT NULL,
    actor_role ENUM('student', 'teacher', 'admin', 'database', 'system') NOT NULL,
    actor_id INT,
    INDEX idx_archive_time (recorded_at),
    INDEX idx_archive_account (account_role, account_id, event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='脱敏账号变更历史，保留 30 天';

DELIMITER $$

-- 触发器只传账号标识及变更类型，密码比较在原表内完成。
CREATE PROCEDURE IF NOT EXISTS archive_account_event(
    IN account_type VARCHAR(10), IN account_key INT,
    IN login_name VARCHAR(50), IN change_type VARCHAR(20)
)
BEGIN
    INSERT INTO account_archive
        (account_role, account_id, masked_login, event_type, actor_role, actor_id)
    VALUES (account_type, account_key,
            IF(CHAR_LENGTH(login_name) > 4, CONCAT('***', RIGHT(login_name, 2)), '***'),
            change_type, COALESCE(@gg_actor_role, 'database'), @gg_actor_id);
END$$

CREATE TRIGGER IF NOT EXISTS trg_student_created AFTER INSERT ON student FOR EACH ROW
    CALL archive_account_event('student', NEW.student_id, NEW.student_no, 'CREATED')$$
CREATE TRIGGER IF NOT EXISTS trg_student_deleted AFTER DELETE ON student FOR EACH ROW
    CALL archive_account_event('student', OLD.student_id, OLD.student_no, 'DELETED')$$
CREATE TRIGGER IF NOT EXISTS trg_student_changed AFTER UPDATE ON student FOR EACH ROW
BEGIN
    IF CAST(OLD.student_no AS BINARY) <> CAST(NEW.student_no AS BINARY) THEN
        CALL archive_account_event('student', NEW.student_id, NEW.student_no, 'RENAMED');
    END IF;
    IF CAST(OLD.password AS BINARY) <> CAST(NEW.password AS BINARY) THEN
        CALL archive_account_event('student', NEW.student_id, NEW.student_no,
            IF(@gg_actor_role = 'admin', 'PASSWORD_RESET', 'PASSWORD_CHANGED'));
    END IF;
END$$

CREATE TRIGGER IF NOT EXISTS trg_teacher_created AFTER INSERT ON teacher FOR EACH ROW
    CALL archive_account_event('teacher', NEW.teacher_id, NEW.username, 'CREATED')$$
CREATE TRIGGER IF NOT EXISTS trg_teacher_deleted AFTER DELETE ON teacher FOR EACH ROW
    CALL archive_account_event('teacher', OLD.teacher_id, OLD.username, 'DELETED')$$
CREATE TRIGGER IF NOT EXISTS trg_teacher_changed AFTER UPDATE ON teacher FOR EACH ROW
BEGIN
    IF CAST(OLD.username AS BINARY) <> CAST(NEW.username AS BINARY) THEN
        CALL archive_account_event('teacher', NEW.teacher_id, NEW.username, 'RENAMED');
    END IF;
    IF CAST(OLD.password AS BINARY) <> CAST(NEW.password AS BINARY) THEN
        CALL archive_account_event('teacher', NEW.teacher_id, NEW.username,
            IF(@gg_actor_role = 'admin', 'PASSWORD_RESET', 'PASSWORD_CHANGED'));
    END IF;
END$$

CREATE TRIGGER IF NOT EXISTS trg_admin_created AFTER INSERT ON admin FOR EACH ROW
    CALL archive_account_event('admin', NEW.admin_id, NEW.username, 'CREATED')$$
CREATE TRIGGER IF NOT EXISTS trg_admin_deleted AFTER DELETE ON admin FOR EACH ROW
    CALL archive_account_event('admin', OLD.admin_id, OLD.username, 'DELETED')$$
CREATE TRIGGER IF NOT EXISTS trg_admin_changed AFTER UPDATE ON admin FOR EACH ROW
BEGIN
    IF CAST(OLD.username AS BINARY) <> CAST(NEW.username AS BINARY) THEN
        CALL archive_account_event('admin', NEW.admin_id, NEW.username, 'RENAMED');
    END IF;
    IF CAST(OLD.password AS BINARY) <> CAST(NEW.password AS BINARY) THEN
        CALL archive_account_event('admin', NEW.admin_id, NEW.username, 'PASSWORD_CHANGED');
    END IF;
END$$

DELIMITER ;

-- 首次安装只记录现状，存档时间不代表账号创建时间。
INSERT INTO account_archive (account_role, account_id, masked_login, event_type, actor_role)
SELECT a.kind, a.id,
       IF(CHAR_LENGTH(a.login_name) > 4, CONCAT('***', RIGHT(a.login_name, 2)), '***'),
       'BASELINE', 'system'
FROM (
    SELECT 'student' AS kind, student_id AS id, student_no AS login_name FROM student
    UNION ALL SELECT 'teacher', teacher_id, username FROM teacher
    UNION ALL SELECT 'admin', admin_id, username FROM admin
) a
LEFT JOIN account_archive history ON history.account_role = a.kind AND history.account_id = a.id
WHERE history.event_id IS NULL;
