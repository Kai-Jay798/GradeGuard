-- ============================================
-- 学生成绩发布系统 - 存储过程和触发器
-- ============================================

USE grade_guard;

DELIMITER $$

-- 1. 成绩录入：自动计算等级和绩点
DROP PROCEDURE IF EXISTS sp_input_grade$$
CREATE PROCEDURE sp_input_grade(
    IN p_student_id INT,
    IN p_course_id INT,
    IN p_score DECIMAL(5,1),
    IN p_exam_type VARCHAR(20),
    OUT p_result INT,
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_level VARCHAR(10);
    DECLARE v_gpa DECIMAL(3,1);

    -- 根据分数查等级
    SELECT grade_level, gpa INTO v_level, v_gpa FROM grade_config
    WHERE p_score >= min_score AND p_score <= max_score
    LIMIT 1;

    -- 插入或更新成绩
    INSERT INTO grade (student_id, course_id, score, grade_level, gpa, exam_type)
    VALUES (p_student_id, p_course_id, p_score, v_level, v_gpa, p_exam_type)
    ON DUPLICATE KEY UPDATE
        score = p_score, grade_level = v_level, gpa = v_gpa, update_time = NOW();

    SET p_result = 1;
    SET p_message = CONCAT('成绩录入成功: ', p_score, '分 (', v_level, ', GPA:', v_gpa, ')');
END$$

-- 2. 按班级统计课程平均分/最高分/最低分/及格率
DROP PROCEDURE IF EXISTS sp_course_stats_by_class$$
CREATE PROCEDURE sp_course_stats_by_class(
    IN p_course_id INT,
    IN p_class_id INT
)
BEGIN
    SELECT
        c.course_name,
        cl.class_name,
        COUNT(*) AS student_count,
        ROUND(AVG(g.score), 1) AS avg_score,
        MAX(g.score) AS max_score,
        MIN(g.score) AS min_score,
        ROUND(SUM(CASE WHEN g.score >= 60 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pass_rate
    FROM grade g
    JOIN student s ON g.student_id = s.student_id
    JOIN class_info cl ON s.class_id = cl.class_id
    JOIN course c ON g.course_id = c.course_id
    WHERE g.course_id = p_course_id AND cl.class_id = p_class_id
    GROUP BY c.course_name, cl.class_name;
END$$

-- 3. 按院系统计成绩
DROP PROCEDURE IF EXISTS sp_stats_by_college$$
CREATE PROCEDURE sp_stats_by_college(IN p_semester VARCHAR(20))
BEGIN
    SELECT
        col.college_name,
        COUNT(DISTINCT g.student_id) AS student_count,
        COUNT(*) AS total_grades,
        ROUND(AVG(g.score), 1) AS avg_score,
        ROUND(SUM(CASE WHEN g.score >= 60 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pass_rate,
        ROUND(AVG(g.gpa), 2) AS avg_gpa
    FROM grade g
    JOIN student s ON g.student_id = s.student_id
    JOIN class_info cl ON s.class_id = cl.class_id
    JOIN major m ON cl.major_id = m.major_id
    JOIN college col ON m.college_id = col.college_id
    JOIN course c ON g.course_id = c.course_id
    WHERE c.semester = p_semester
    GROUP BY col.college_name;
END$$

-- 4. 游标：计算学生GPA排名
DROP PROCEDURE IF EXISTS sp_student_gpa_rank$$
CREATE PROCEDURE sp_student_gpa_rank(IN p_class_id INT)
BEGIN
    SELECT
        s.student_id, s.student_no, s.name,
        ROUND(AVG(g.gpa), 2) AS avg_gpa,
        SUM(c.credit) AS total_credits,
        COUNT(*) AS course_count
    FROM grade g
    JOIN student s ON g.student_id = s.student_id
    JOIN course c ON g.course_id = c.course_id
    WHERE s.class_id = p_class_id
    GROUP BY s.student_id, s.student_no, s.name
    ORDER BY avg_gpa DESC;
END$$

-- 5. 按专业统计成绩
DROP PROCEDURE IF EXISTS sp_stats_by_major$$
CREATE PROCEDURE sp_stats_by_major(IN p_semester VARCHAR(20))
BEGIN
    SELECT
        m.major_id,
        m.major_name,
        col.college_name,
        COUNT(DISTINCT g.student_id) AS student_count,
        COUNT(g.grade_id) AS total_grades,
        ROUND(AVG(g.score), 1) AS avg_score,
        MAX(g.score) AS max_score,
        MIN(g.score) AS min_score,
        ROUND(SUM(CASE WHEN g.score >= 60 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pass_rate,
        ROUND(AVG(g.gpa), 2) AS avg_gpa
    FROM grade g
    JOIN student s ON g.student_id = s.student_id
    JOIN class_info cl ON s.class_id = cl.class_id
    JOIN major m ON cl.major_id = m.major_id
    JOIN college col ON m.college_id = col.college_id
    JOIN course c ON g.course_id = c.course_id
    WHERE c.semester = p_semester
    GROUP BY m.major_id, m.major_name, col.college_name;
END$$

DELIMITER ;

-- ========= 触发器 =========

DELIMITER $$

-- 成绩插入前自动设置等级和绩点
DROP TRIGGER IF EXISTS trg_before_grade_insert$$
CREATE TRIGGER trg_before_grade_insert
BEFORE INSERT ON grade
FOR EACH ROW
BEGIN
    DECLARE v_level VARCHAR(10);
    DECLARE v_gpa DECIMAL(3,1);

    SELECT grade_level, gpa INTO v_level, v_gpa FROM grade_config
    WHERE NEW.score >= min_score AND NEW.score <= max_score
    LIMIT 1;

    SET NEW.grade_level = v_level;
    SET NEW.gpa = v_gpa;
END$$

-- 成绩更新前自动重新计算等级和绩点
DROP TRIGGER IF EXISTS trg_before_grade_update$$
CREATE TRIGGER trg_before_grade_update
BEFORE UPDATE ON grade
FOR EACH ROW
BEGIN
    DECLARE v_level VARCHAR(10);
    DECLARE v_gpa DECIMAL(3,1);

    SELECT grade_level, gpa INTO v_level, v_gpa FROM grade_config
    WHERE NEW.score >= min_score AND NEW.score <= max_score
    LIMIT 1;

    SET NEW.grade_level = v_level;
    SET NEW.gpa = v_gpa;
END$$

-- 6. 成绩重算：根据当前 grade_config 重新计算所有成绩的等级和绩点
DROP PROCEDURE IF EXISTS sp_recalculate_all_grades$$
CREATE PROCEDURE sp_recalculate_all_grades()
BEGIN
    UPDATE grade g
    JOIN grade_config gc ON g.score >= gc.min_score AND g.score <= gc.max_score
    SET g.grade_level = gc.grade_level,
        g.gpa = gc.gpa,
        g.update_time = NOW();
END$$

DELIMITER ;
