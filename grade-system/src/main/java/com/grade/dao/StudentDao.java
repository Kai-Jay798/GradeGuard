package com.grade.dao;

import com.grade.model.Student;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * 学生数据访问层
 * 封装学生相关的数据库操作：按学号/ID/班级/学院查询、密码管理、CRUD
 */
@Repository
public class StudentDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class StudentRowMapper implements RowMapper<Student> {
        @Override
        public Student mapRow(ResultSet rs, int rowNum) throws SQLException {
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
            try { s.setClassName(rs.getString("class_name")); } catch (SQLException ignored) {}
            try { s.setMajorName(rs.getString("major_name")); } catch (SQLException ignored) {}
            try { s.setCollegeName(rs.getString("college_name")); } catch (SQLException ignored) {}
            return s;
        }
    }

    private static final String STUDENT_JOIN_SQL =
        "SELECT s.*, cl.class_name, m.major_name, col.college_name " +
        "FROM student s " +
        "JOIN class_info cl ON s.class_id = cl.class_id " +
        "JOIN major m ON cl.major_id = m.major_id " +
        "JOIN college col ON m.college_id = col.college_id";

    public Student findByNo(String studentNo) {
        String sql = STUDENT_JOIN_SQL + " WHERE s.student_no = ?";
        List<Student> list = jdbcTemplate.query(sql, new StudentRowMapper(), studentNo);
        return list.isEmpty() ? null : list.get(0);
    }

    public Student findById(int id) {
        String sql = STUDENT_JOIN_SQL + " WHERE s.student_id = ?";
        List<Student> list = jdbcTemplate.query(sql, new StudentRowMapper(), id);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<Student> findByClassId(int classId) {
        String sql = STUDENT_JOIN_SQL + " WHERE s.class_id = ?";
        return jdbcTemplate.query(sql, new StudentRowMapper(), classId);
    }

    public List<Student> findByCollegeId(int collegeId) {
        String sql = STUDENT_JOIN_SQL + " WHERE col.college_id = ? ORDER BY s.student_no";
        return jdbcTemplate.query(sql, new StudentRowMapper(), collegeId);
    }

    public List<Student> findAll() {
        return jdbcTemplate.query(STUDENT_JOIN_SQL + " ORDER BY s.student_no", new StudentRowMapper());
    }

    public int updatePassword(int studentId, String newPassword) {
        String sql = "UPDATE student SET password = ? WHERE student_id = ?";
        return jdbcTemplate.update(sql, SecurityUtil.encryptPassword(newPassword), studentId);
    }

    public int save(Student student) {
        String sql = "INSERT INTO student (student_no, name, gender, password, class_id, phone, email, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        return jdbcTemplate.update(sql,
                student.getStudentNo(), student.getName(), student.getGender(),
                SecurityUtil.encryptPassword(student.getPassword()),
                student.getClassId(), student.getPhone(), student.getEmail(),
                student.getStatus() != null ? student.getStatus() : "active");
    }

    public int updateContact(int studentId, String phone, String email) {
        return jdbcTemplate.update("UPDATE student SET phone=?, email=? WHERE student_id=?", phone, email, studentId);
    }

    public int update(Student student) {
        String sql = "UPDATE student SET name=?, gender=?, class_id=?, phone=?, email=?, status=? WHERE student_id=?";
        return jdbcTemplate.update(sql,
                student.getName(), student.getGender(), student.getClassId(),
                student.getPhone(), student.getEmail(), student.getStatus(),
                student.getStudentId());
    }

    public int delete(int studentId) {
        String sql = "DELETE FROM student WHERE student_id = ?";
        return jdbcTemplate.update(sql, studentId);
    }
}
