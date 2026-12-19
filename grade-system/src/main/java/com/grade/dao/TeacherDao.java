package com.grade.dao;

import com.grade.model.Teacher;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * 教师数据访问层
 * 封装教师相关的数据库操作：按用户名/ID/学院查询、密码管理、CRUD
 */
@Repository
public class TeacherDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class TeacherRowMapper implements RowMapper<Teacher> {
        @Override
        public Teacher mapRow(ResultSet rs, int rowNum) throws SQLException {
            Teacher t = new Teacher();
            t.setTeacherId(rs.getInt("teacher_id"));
            t.setUsername(rs.getString("username"));
            t.setName(rs.getString("name"));
            t.setPassword(rs.getString("password"));
            t.setTitle(rs.getString("title"));
            t.setCollegeId(rs.getObject("college_id") != null ? rs.getInt("college_id") : null);
            t.setPhone(rs.getString("phone"));
            try { t.setCollegeName(rs.getString("college_name")); } catch (SQLException ignored) {}
            return t;
        }
    }

    private static final String TEACHER_JOIN_SQL =
        "SELECT t.*, col.college_name " +
        "FROM teacher t " +
        "LEFT JOIN college col ON t.college_id = col.college_id";

    public Teacher findByUsername(String username) {
        String sql = TEACHER_JOIN_SQL + " WHERE t.username = ?";
        List<Teacher> list = jdbcTemplate.query(sql, new TeacherRowMapper(), username);
        return list.isEmpty() ? null : list.get(0);
    }

    public Teacher findById(int id) {
        String sql = TEACHER_JOIN_SQL + " WHERE t.teacher_id = ?";
        List<Teacher> list = jdbcTemplate.query(sql, new TeacherRowMapper(), id);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<Teacher> findAll() {
        return jdbcTemplate.query(TEACHER_JOIN_SQL + " ORDER BY t.teacher_id", new TeacherRowMapper());
    }

    public List<Teacher> findByCollegeId(int collegeId) {
        String sql = TEACHER_JOIN_SQL + " WHERE t.college_id = ?";
        return jdbcTemplate.query(sql, new TeacherRowMapper(), collegeId);
    }

    public int save(Teacher teacher) {
        String sql = "INSERT INTO teacher (username, name, password, title, college_id, phone) VALUES (?, ?, ?, ?, ?, ?)";
        return jdbcTemplate.update(sql,
                teacher.getUsername(), teacher.getName(),
                SecurityUtil.encryptPassword(teacher.getPassword()),
                teacher.getTitle(), teacher.getCollegeId(), teacher.getPhone());
    }

    public int updatePhone(int teacherId, String phone) {
        return jdbcTemplate.update("UPDATE teacher SET phone=? WHERE teacher_id=?", phone, teacherId);
    }

    public int update(Teacher teacher) {
        String sql = "UPDATE teacher SET name=?, title=?, college_id=?, phone=? WHERE teacher_id=?";
        return jdbcTemplate.update(sql,
                teacher.getName(), teacher.getTitle(), teacher.getCollegeId(),
                teacher.getPhone(), teacher.getTeacherId());
    }

    public int delete(int teacherId) {
        // 先将该教师教授的课程解除关联，避免外键约束错误
        jdbcTemplate.update("UPDATE course SET teacher_id = NULL WHERE teacher_id = ?", teacherId);
        String sql = "DELETE FROM teacher WHERE teacher_id = ?";
        return jdbcTemplate.update(sql, teacherId);
    }

    public int updatePassword(int teacherId, String newPassword) {
        String sql = "UPDATE teacher SET password = ? WHERE teacher_id = ?";
        return jdbcTemplate.update(sql, SecurityUtil.encryptPassword(newPassword), teacherId);
    }

    public int resetPassword(int teacherId) {
        String defaultPwd = SecurityUtil.encryptPassword(java.util.Objects.requireNonNull(System.getenv("GRADEGUARD_RESET_PASSWORD")));
        String sql = "UPDATE teacher SET password = ? WHERE teacher_id = ?";
        return jdbcTemplate.update(sql, defaultPwd, teacherId);
    }
}
