-- ============================================
-- 学生成绩发布系统 - 测试数据
-- ============================================

USE grade_guard;
-- 仅用于空库。密码只保存在当前连接的临时内存表中，导入结束时显示一次。
CREATE TEMPORARY TABLE demo_accounts (
    login_name VARCHAR(20) PRIMARY KEY,
    account_role VARCHAR(10) NOT NULL,
    display_name VARCHAR(50) NOT NULL,
    gender CHAR(1),
    class_id INT,
    title VARCHAR(50),
    college_id INT,
    initial_password CHAR(32)
) ENGINE=MEMORY;

START TRANSACTION;

-- 成绩等级配置
INSERT INTO grade_config (grade_level, min_score, max_score, gpa, description) VALUES
('优秀', 90, 100, 4.0, 'Excellent'),
('良好', 80, 89.9, 3.0, 'Good'),
('中等', 70, 79.9, 2.0, 'Average'),
('及格', 60, 69.9, 1.0, 'Pass'),
('不及格', 0, 59.9, 0.0, 'Fail');

-- 学院
INSERT INTO college (college_name) VALUES
('计算机与信息工程学院'),
('数学与统计学院'),
('外国语学院'),
('经济管理学院');

-- 专业
INSERT INTO major (major_name, college_id) VALUES
('计算机科学与技术', 1),
('软件工程', 1),
('网络工程', 1),
('数学与应用数学', 2),
('信息与计算科学', 2),
('英语', 3),
('日语', 3),
('工商管理', 4),
('会计学', 4);

-- 班级 (2023级)
INSERT INTO class_info (class_name, major_id, grade_year) VALUES
('计科231', 1, 2023),
('计科232', 1, 2023),
('软件231', 2, 2023),
('网工231', 3, 2023),
('数学231', 4, 2023),
('英语231', 6, 2023),
('会计231', 9, 2023);

INSERT INTO demo_accounts (login_name, account_role, display_name, gender, class_id) VALUES
('demo-s01', 'student', '示例学生01', 'M', 1),
('demo-s02', 'student', '示例学生02', 'F', 1),
('demo-s03', 'student', '示例学生03', 'M', 1),
('demo-s04', 'student', '示例学生04', 'M', 2),
('demo-s05', 'student', '示例学生05', 'F', 2),
('demo-s06', 'student', '示例学生06', 'M', 2),
('demo-s07', 'student', '示例学生07', 'F', 3),
('demo-s08', 'student', '示例学生08', 'M', 3),
('demo-s09', 'student', '示例学生09', 'F', 3),
('demo-s10', 'student', '示例学生10', 'M', 4),
('demo-s11', 'student', '示例学生11', 'M', 5),
('demo-s12', 'student', '示例学生12', 'F', 5),
('demo-s13', 'student', '示例学生13', 'M', 6),
('demo-s14', 'student', '示例学生14', 'F', 6),
('demo-s15', 'student', '示例学生15', 'M', 7);

INSERT INTO demo_accounts (login_name, account_role, display_name, title, college_id) VALUES
('demo-t01', 'teacher', '示例教师01', '教授', 1),
('demo-t02', 'teacher', '示例教师02', '副教授', 1),
('demo-t03', 'teacher', '示例教师03', '讲师', 2),
('demo-t04', 'teacher', '示例教师04', '教授', 3),
('demo-t05', 'teacher', '示例教师05', '讲师', 4);

INSERT INTO demo_accounts (login_name, account_role, display_name)
VALUES ('demo-admin', 'admin', '示例管理员');

UPDATE demo_accounts SET initial_password = HEX(RANDOM_BYTES(16));

-- seed$ 仅用于独立生成的 128 位随机初始凭据。按编号导入以匹配课程和成绩。
INSERT INTO student (student_no, name, gender, password, class_id)
SELECT login_name, display_name, gender, CONCAT('seed$', SHA2(initial_password, 256)), class_id
FROM demo_accounts WHERE account_role = 'student' ORDER BY login_name;

INSERT INTO teacher (username, name, password, title, college_id)
SELECT login_name, display_name, CONCAT('seed$', SHA2(initial_password, 256)), title, college_id
FROM demo_accounts WHERE account_role = 'teacher' ORDER BY login_name;

INSERT INTO admin (username, password, name, role)
SELECT login_name, CONCAT('seed$', SHA2(initial_password, 256)), display_name, 'superadmin'
FROM demo_accounts WHERE account_role = 'admin';

-- 课程
INSERT INTO course (course_name, course_no, credit, hours, teacher_id, semester, college_id, exam_type) VALUES
('Java程序设计', 'CS101', 4.0, 64, 1, '2025-2026-1', 1, 'exam'),
('数据库原理', 'CS102', 3.0, 48, 1, '2025-2026-1', 1, 'exam'),
('计算机网络', 'CS103', 3.5, 56, 2, '2025-2026-1', 1, 'exam'),
('数据结构', 'CS201', 4.0, 64, 2, '2025-2026-1', 1, 'exam'),
('高等数学A', 'MATH101', 5.0, 80, 3, '2025-2026-1', 2, 'exam'),
('大学英语III', 'ENG301', 3.0, 48, 4, '2025-2026-1', 3, 'exam'),
('管理学原理', 'MGMT101', 2.5, 40, 5, '2025-2026-1', 4, 'exam');

-- 成绩
INSERT INTO grade (student_id, course_id, score, exam_type) VALUES
(1,1,92,'final'),(1,2,85,'final'),(1,3,78,'final'),(1,5,88,'final'),
(2,1,55,'final'),(2,2,72,'final'),(2,3,68,'final'),(2,4,91,'final'),(2,5,63,'final'),
(3,1,95,'final'),(3,2,89,'final'),(3,3,93,'final'),(3,4,87,'final'),(3,5,76,'final'),
(4,1,60,'final'),(4,2,45,'final'),(4,6,82,'final'),
(5,1,83,'final'),(5,2,77,'final'),(5,4,71,'final'),(5,6,90,'final'),
(6,3,64,'final'),(6,5,59,'final'),(6,7,81,'final'),
(7,1,74,'final'),(7,2,88,'final'),(7,4,96,'final'),
(8,2,67,'final'),(8,5,73,'final'),
(9,3,86,'final'),(9,6,58,'final'),
(10,1,79,'final'),(10,4,84,'final'),
(11,5,94,'final'),(12,6,75,'final'),(13,7,70,'final'),(14,7,88,'final');

COMMIT;
SELECT account_role, login_name, initial_password FROM demo_accounts ORDER BY login_name;
DROP TEMPORARY TABLE demo_accounts;
