package com.grade.dao;

import com.grade.model.*;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 管理员数据访问层
 * 封装管理员相关的数据库操作：学院/专业/班级/学生CRUD、成绩配置管理和系统统计
 */
@Repository
public class AdminDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    // ===== Admin =====

    public Admin findByUsername(String username) {
        String sql = "SELECT * FROM admin WHERE username = ?";
        List<Admin> list = jdbcTemplate.query(sql, (rs, rowNum) -> {
            Admin a = new Admin();
            a.setAdminId(rs.getInt("admin_id"));
            a.setUsername(rs.getString("username"));
            a.setPassword(rs.getString("password"));
            a.setName(rs.getString("name"));
            a.setRole(rs.getString("role"));
            return a;
        }, username);
        return list.isEmpty() ? null : list.get(0);
    }

    // ===== College =====

    public List<College> findAllColleges() {
        String sql = "SELECT * FROM college ORDER BY college_id";
        return jdbcTemplate.query(sql, (rs, rowNum) -> {
            College c = new College();
            c.setCollegeId(rs.getInt("college_id"));
            c.setCollegeName(rs.getString("college_name"));
            return c;
        });
    }

    public int saveCollege(College college) {
        String sql = "INSERT INTO college (college_name) VALUES (?)";
        return jdbcTemplate.update(sql, college.getCollegeName());
    }

    public int deleteCollege(int collegeId) {
        // 级联删除：成绩 → 学生 → 课程 → 班级 → 专业 → 学院
        jdbcTemplate.update("DELETE g FROM grade g " +
                "JOIN student s ON g.student_id = s.student_id " +
                "JOIN class_info cl ON s.class_id = cl.class_id " +
                "JOIN major m ON cl.major_id = m.major_id " +
                "WHERE m.college_id = ?", collegeId);
        jdbcTemplate.update("DELETE g FROM grade g " +
                "JOIN course c ON g.course_id = c.course_id " +
                "WHERE c.college_id = ?", collegeId);
        jdbcTemplate.update("DELETE FROM student WHERE class_id IN " +
                "(SELECT class_id FROM class_info WHERE major_id IN " +
                "(SELECT major_id FROM major WHERE college_id = ?))", collegeId);
        jdbcTemplate.update("DELETE FROM course WHERE college_id = ?", collegeId);
        jdbcTemplate.update("DELETE FROM class_info WHERE major_id IN " +
                "(SELECT major_id FROM major WHERE college_id = ?)", collegeId);
        jdbcTemplate.update("DELETE FROM major WHERE college_id = ?", collegeId);
        String sql = "DELETE FROM college WHERE college_id = ?";
        return jdbcTemplate.update(sql, collegeId);
    }

    // ===== Major =====

    public List<Major> findAllMajors() {
        String sql = "SELECT m.*, col.college_name FROM major m JOIN college col ON m.college_id = col.college_id ORDER BY m.major_id";
        return jdbcTemplate.query(sql, (rs, rowNum) -> {
            Major m = new Major();
            m.setMajorId(rs.getInt("major_id"));
            m.setMajorName(rs.getString("major_name"));
            m.setCollegeId(rs.getInt("college_id"));
            m.setCollegeName(rs.getString("college_name"));
            return m;
        });
    }

    public int saveMajor(Major major) {
        String sql = "INSERT INTO major (major_name, college_id) VALUES (?, ?)";
        return jdbcTemplate.update(sql, major.getMajorName(), major.getCollegeId());
    }

    public int deleteMajor(int majorId) {
        // 级联删除：成绩 → 学生 → 班级 → 专业
        jdbcTemplate.update("DELETE g FROM grade g " +
                "JOIN student s ON g.student_id = s.student_id " +
                "JOIN class_info cl ON s.class_id = cl.class_id " +
                "WHERE cl.major_id = ?", majorId);
        jdbcTemplate.update("DELETE FROM student WHERE class_id IN " +
                "(SELECT class_id FROM class_info WHERE major_id = ?)", majorId);
        jdbcTemplate.update("DELETE FROM class_info WHERE major_id = ?", majorId);
        String sql = "DELETE FROM major WHERE major_id = ?";
        return jdbcTemplate.update(sql, majorId);
    }

    // ===== ClassInfo =====

    public List<ClassInfo> findAllClasses() {
        String sql = "SELECT cl.*, m.major_name, col.college_name " +
                     "FROM class_info cl " +
                     "JOIN major m ON cl.major_id = m.major_id " +
                     "JOIN college col ON m.college_id = col.college_id " +
                     "ORDER BY cl.class_id";
        return jdbcTemplate.query(sql, (rs, rowNum) -> {
            ClassInfo c = new ClassInfo();
            c.setClassId(rs.getInt("class_id"));
            c.setClassName(rs.getString("class_name"));
            c.setMajorId(rs.getInt("major_id"));
            c.setGradeYear(rs.getInt("grade_year"));
            c.setMajorName(rs.getString("major_name"));
            c.setCollegeName(rs.getString("college_name"));
            return c;
        });
    }

    public int saveClass(ClassInfo classInfo) {
        String sql = "INSERT INTO class_info (class_name, major_id, grade_year) VALUES (?, ?, ?)";
        return jdbcTemplate.update(sql, classInfo.getClassName(), classInfo.getMajorId(), classInfo.getGradeYear());
    }

    public int deleteClass(int classId) {
        // 级联删除：成绩 → 学生 → 班级
        jdbcTemplate.update("DELETE g FROM grade g " +
                "JOIN student s ON g.student_id = s.student_id " +
                "WHERE s.class_id = ?", classId);
        jdbcTemplate.update("DELETE FROM student WHERE class_id = ?", classId);
        String sql = "DELETE FROM class_info WHERE class_id = ?";
        return jdbcTemplate.update(sql, classId);
    }

    // ===== Student =====

    public List<Student> findAllStudents() {
        String sql = "SELECT s.*, cl.class_name, m.major_name, col.college_name " +
                     "FROM student s " +
                     "JOIN class_info cl ON s.class_id = cl.class_id " +
                     "JOIN major m ON cl.major_id = m.major_id " +
                     "JOIN college col ON m.college_id = col.college_id " +
                     "ORDER BY s.student_no";
        return jdbcTemplate.query(sql, (rs, rowNum) -> {
            Student s = new Student();
            s.setStudentId(rs.getInt("student_id"));
            s.setStudentNo(rs.getString("student_no"));
            s.setName(rs.getString("name"));
            s.setGender(rs.getString("gender"));
            s.setPassword(rs.getString("password"));
            s.setClassId(rs.getInt("class_id"));
            s.setPhone(rs.getString("phone"));
            s.setEmail(rs.getString("email"));
            s.setStatus(rs.getString("status"));
            s.setClassName(rs.getString("class_name"));
            s.setMajorName(rs.getString("major_name"));
            s.setCollegeName(rs.getString("college_name"));
            return s;
        });
    }

    public int saveStudent(Student student) {
        String sql = "INSERT INTO student (student_no, name, gender, password, class_id, phone, email, status) VALUES (?,?,?,?,?,?,?,?)";
        return jdbcTemplate.update(sql,
                student.getStudentNo(), student.getName(), student.getGender(),
                SecurityUtil.encryptPassword(student.getPassword()),
                student.getClassId(), student.getPhone(), student.getEmail(),
                student.getStatus() != null ? student.getStatus() : "active");
    }

    public int deleteStudent(int studentId) {
        // 先删除该学生的所有成绩，避免外键约束错误
        jdbcTemplate.update("DELETE FROM grade WHERE student_id = ?", studentId);
        String sql = "DELETE FROM student WHERE student_id = ?";
        return jdbcTemplate.update(sql, studentId);
    }

    public int resetPassword(int studentId) {
        String defaultPwd = SecurityUtil.encryptPassword(java.util.Objects.requireNonNull(System.getenv("GRADEGUARD_RESET_PASSWORD")));
        String sql = "UPDATE student SET password = ? WHERE student_id = ?";
        return jdbcTemplate.update(sql, defaultPwd, studentId);
    }

    // ===== GradeConfig =====

    public List<GradeConfig> findAllGradeConfigs() {
        String sql = "SELECT * FROM grade_config ORDER BY min_score DESC";
        return jdbcTemplate.query(sql, (rs, rowNum) -> {
            GradeConfig gc = new GradeConfig();
            gc.setConfigId(rs.getInt("config_id"));
            gc.setGradeLevel(rs.getString("grade_level"));
            gc.setMinScore(rs.getDouble("min_score"));
            gc.setMaxScore(rs.getDouble("max_score"));
            gc.setGpa(rs.getDouble("gpa"));
            gc.setDescription(rs.getString("description"));
            return gc;
        });
    }

    public int saveGradeConfig(GradeConfig gc) {
        String sql = "INSERT INTO grade_config (grade_level, min_score, max_score, gpa, description) VALUES (?,?,?,?,?)";
        return jdbcTemplate.update(sql, gc.getGradeLevel(), gc.getMinScore(), gc.getMaxScore(), gc.getGpa(), gc.getDescription());
    }

    public int updateGradeConfig(GradeConfig gc) {
        String sql = "UPDATE grade_config SET min_score=?, max_score=?, gpa=?, description=? WHERE config_id=?";
        return jdbcTemplate.update(sql, gc.getMinScore(), gc.getMaxScore(), gc.getGpa(), gc.getDescription(), gc.getConfigId());
    }

    public int deleteGradeConfig(int configId) {
        String sql = "DELETE FROM grade_config WHERE config_id = ?";
        return jdbcTemplate.update(sql, configId);
    }

    // ===== Recalculate =====

    public void recalculateAllGrades() {
        new org.springframework.jdbc.core.simple.SimpleJdbcCall(jdbcTemplate.getDataSource())
                .withProcedureName("sp_recalculate_all_grades")
                .execute();
    }

    // ===== Dashboard Stats =====

    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("studentCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM student", Integer.class));
        stats.put("teacherCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM teacher", Integer.class));
        stats.put("courseCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM course", Integer.class));
        List<Map<String, Object>> courseGrades = jdbcTemplate.queryForList(
                "SELECT semester, course_no, course_name, student_count AS grade_count, avg_score, pass_rate " +
                "FROM v_course_stats ORDER BY semester DESC, course_no");
        stats.put("courseGrades", courseGrades);
        stats.put("gradeCount", courseGrades.stream()
                .mapToLong(row -> ((Number) row.get("grade_count")).longValue()).sum());
        stats.put("collegeCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM college", Integer.class));
        stats.put("majorCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM major", Integer.class));
        stats.put("classCount", jdbcTemplate.queryForObject("SELECT COUNT(*) FROM class_info", Integer.class));
        return stats;
    }
}
