-- ============================================
-- 学生成绩发布系统 - 建表脚本
-- Database: grade_guard
-- 注意：使用 utf8mb4_0900_ai_ci 排序规则（MySQL 8.0+ 默认）
-- ============================================

CREATE DATABASE IF NOT EXISTS grade_guard DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE grade_guard;


-- 1. 学院表
CREATE TABLE college (
    college_id   INT PRIMARY KEY AUTO_INCREMENT,
    college_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学院表';

-- 2. 专业表
CREATE TABLE major (
    major_id     INT PRIMARY KEY AUTO_INCREMENT,
    major_name   VARCHAR(100) NOT NULL,
    college_id   INT NOT NULL,
    FOREIGN KEY (college_id) REFERENCES college(college_id),
    UNIQUE KEY uk_major (major_name, college_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='专业表';

-- 3. 班级表
CREATE TABLE class_info (
    class_id     INT PRIMARY KEY AUTO_INCREMENT,
    class_name   VARCHAR(100) NOT NULL,
    major_id     INT NOT NULL,
    grade_year   INT NOT NULL COMMENT '入学年份',
    FOREIGN KEY (major_id) REFERENCES major(major_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级表';

-- 4. 学生表
CREATE TABLE student (
    student_id   INT PRIMARY KEY AUTO_INCREMENT,
    student_no   VARCHAR(20) NOT NULL UNIQUE COMMENT '学号',
    name         VARCHAR(50) NOT NULL,
    gender       CHAR(1) DEFAULT 'M' COMMENT 'M/F',
    password     VARCHAR(100) NOT NULL,
    class_id     INT NOT NULL,
    phone        VARCHAR(20),
    email        VARCHAR(100),
    status       VARCHAR(20) DEFAULT 'active',
    FOREIGN KEY (class_id) REFERENCES class_info(class_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生表';

-- 5. 教师表
CREATE TABLE teacher (
    teacher_id   INT PRIMARY KEY AUTO_INCREMENT,
    username     VARCHAR(50) NOT NULL UNIQUE,
    name         VARCHAR(50) NOT NULL,
    password     VARCHAR(100) NOT NULL,
    title        VARCHAR(50) COMMENT '职称',
    college_id   INT,
    phone        VARCHAR(20),
    FOREIGN KEY (college_id) REFERENCES college(college_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师表';

-- 6. 课程表
CREATE TABLE course (
    course_id    INT PRIMARY KEY AUTO_INCREMENT,
    course_name  VARCHAR(100) NOT NULL,
    course_no    VARCHAR(20) NOT NULL UNIQUE COMMENT '课程编号',
    credit       DECIMAL(3,1) NOT NULL DEFAULT 2.0,
    hours        INT DEFAULT 32,
    teacher_id   INT,
    semester     VARCHAR(20) NOT NULL COMMENT '学年学期 如2025-2026-1',
    college_id   INT,
    exam_type    VARCHAR(20) DEFAULT 'exam' COMMENT 'exam/paper',
    FOREIGN KEY (teacher_id) REFERENCES teacher(teacher_id),
    FOREIGN KEY (college_id) REFERENCES college(college_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程表';

-- 7. 成绩表
CREATE TABLE grade (
    grade_id     INT PRIMARY KEY AUTO_INCREMENT,
    student_id   INT NOT NULL,
    course_id    INT NOT NULL,
    score        DECIMAL(5,1) NOT NULL,
    grade_level  VARCHAR(10) COMMENT '优秀/良好/中等/及格/不及格',
    gpa          DECIMAL(3,1) COMMENT '绩点',
    exam_type    VARCHAR(20) DEFAULT 'final' COMMENT 'final/midterm/makeup',
    input_time   DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time  DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id),
    FOREIGN KEY (course_id) REFERENCES course(course_id),
    UNIQUE KEY uk_student_course_exam (student_id, course_id, exam_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩表';

-- 8. 管理员表
CREATE TABLE admin (
    admin_id     INT PRIMARY KEY AUTO_INCREMENT,
    username     VARCHAR(50) NOT NULL UNIQUE,
    password     VARCHAR(100) NOT NULL,
    name         VARCHAR(50),
    role         VARCHAR(20) DEFAULT 'admin'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

-- 9. 成绩等级配置表
CREATE TABLE grade_config (
    config_id    INT PRIMARY KEY AUTO_INCREMENT,
    grade_level  VARCHAR(10) NOT NULL UNIQUE,
    min_score    DECIMAL(5,1) NOT NULL,
    max_score    DECIMAL(5,1) NOT NULL,
    gpa          DECIMAL(3,1) NOT NULL,
    description  VARCHAR(50)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩等级配置表';

-- 索引
CREATE INDEX idx_student_no ON student(student_no);
CREATE INDEX idx_student_class ON student(class_id);
CREATE INDEX idx_course_semester ON course(semester);
CREATE INDEX idx_course_teacher ON course(teacher_id);
CREATE INDEX idx_grade_student ON grade(student_id);
CREATE INDEX idx_grade_course ON grade(course_id);
