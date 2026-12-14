-- ============================================
-- 学生成绩发布系统 - 数据库视图
-- ============================================

USE grade_guard;

-- 1. 学生成绩完整视图（学生+课程+成绩+班级+专业+学院）
DROP VIEW IF EXISTS v_student_grades;
CREATE VIEW v_student_grades AS
SELECT
    g.grade_id,
    g.score,
    g.grade_level,
    g.gpa,
    g.exam_type,
    g.input_time,
    g.update_time,
    s.student_id,
    s.student_no,
    s.name AS student_name,
    s.gender,
    s.status AS student_status,
    cl.class_id,
    cl.class_name,
    cl.grade_year,
    m.major_id,
    m.major_name,
    col.college_id,
    col.college_name,
    c.course_id,
    c.course_name,
    c.course_no,
    c.credit,
    c.hours,
    c.semester,
    c.exam_type AS course_exam_type,
    t.teacher_id,
    t.name AS teacher_name,
    t.title AS teacher_title
FROM grade g
JOIN student s ON g.student_id = s.student_id
JOIN course c ON g.course_id = c.course_id
LEFT JOIN teacher t ON c.teacher_id = t.teacher_id
JOIN class_info cl ON s.class_id = cl.class_id
JOIN major m ON cl.major_id = m.major_id
JOIN college col ON m.college_id = col.college_id;

-- 2. 课程统计视图（按课程汇总）
DROP VIEW IF EXISTS v_course_stats;
CREATE VIEW v_course_stats AS
SELECT
    c.course_id,
    c.course_name,
    c.course_no,
    c.credit,
    c.semester,
    t.name AS teacher_name,
    col.college_name,
    COUNT(g.grade_id) AS student_count,
    ROUND(AVG(g.score), 1) AS avg_score,
    MAX(g.score) AS max_score,
    MIN(g.score) AS min_score,
    ROUND(SUM(CASE WHEN g.score >= 60 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pass_rate,
    ROUND(AVG(g.gpa), 2) AS avg_gpa
FROM course c
JOIN grade g ON c.course_id = g.course_id
LEFT JOIN teacher t ON c.teacher_id = t.teacher_id
LEFT JOIN college col ON c.college_id = col.college_id
GROUP BY c.course_id, c.course_name, c.course_no, c.credit, c.semester, t.name, col.college_name;

-- 3. 专业统计视图（按专业汇总成绩）
DROP VIEW IF EXISTS v_major_stats;
CREATE VIEW v_major_stats AS
SELECT
    m.major_id,
    m.major_name,
    col.college_id,
    col.college_name,
    c.semester,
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
GROUP BY m.major_id, m.major_name, col.college_id, col.college_name, c.semester;

-- 4. 院系统计视图（按院系+学期汇总）
DROP VIEW IF EXISTS v_college_stats;
CREATE VIEW v_college_stats AS
SELECT
    col.college_id,
    col.college_name,
    c.semester,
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
GROUP BY col.college_id, col.college_name, c.semester;

-- 5. 学生GPA汇总视图（按学生汇总）
DROP VIEW IF EXISTS v_student_gpa;
CREATE VIEW v_student_gpa AS
SELECT
    s.student_id,
    s.student_no,
    s.name AS student_name,
    s.gender,
    s.status,
    cl.class_id,
    cl.class_name,
    m.major_id,
    m.major_name,
    col.college_id,
    col.college_name,
    COUNT(g.grade_id) AS course_count,
    SUM(c.credit) AS total_credits,
    ROUND(AVG(g.gpa), 2) AS avg_gpa,
    ROUND(SUM(CASE WHEN g.score >= 60 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pass_rate
FROM student s
JOIN class_info cl ON s.class_id = cl.class_id
JOIN major m ON cl.major_id = m.major_id
JOIN college col ON m.college_id = col.college_id
LEFT JOIN grade g ON s.student_id = g.student_id
LEFT JOIN course c ON g.course_id = c.course_id
GROUP BY s.student_id, s.student_no, s.name, s.gender, s.status,
         cl.class_id, cl.class_name, m.major_id, m.major_name, col.college_id, col.college_name;
