package com.grade.dao;

import com.grade.model.Course;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 课程数据访问层
 * 封装课程相关的数据库操作：按教师/学期查询、搜索、CRUD
 */
@Repository
public class CourseDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class CourseRowMapper implements RowMapper<Course> {
        @Override
        public Course mapRow(ResultSet rs, int rowNum) throws SQLException {
            Course c = new Course();
            c.setCourseId(rs.getInt("course_id"));
            c.setCourseName(rs.getString("course_name"));
            c.setCourseNo(rs.getString("course_no"));
            c.setCredit(rs.getDouble("credit"));
            c.setHours(rs.getInt("hours"));
            c.setTeacherId(rs.getObject("teacher_id") != null ? rs.getInt("teacher_id") : null);
            c.setSemester(rs.getString("semester"));
            c.setCollegeId(rs.getObject("college_id") != null ? rs.getInt("college_id") : null);
            c.setExamType(rs.getString("exam_type"));
            try { c.setTeacherName(rs.getString("teacher_name")); } catch (SQLException ignored) {}
            try { c.setCollegeName(rs.getString("college_name")); } catch (SQLException ignored) {}
            return c;
        }
    }

    private static final String COURSE_JOIN_SQL =
        "SELECT c.*, t.name AS teacher_name, col.college_name " +
        "FROM course c " +
        "LEFT JOIN teacher t ON c.teacher_id = t.teacher_id " +
        "LEFT JOIN college col ON c.college_id = col.college_id";

    public List<Course> findAll() {
        return jdbcTemplate.query(COURSE_JOIN_SQL + " ORDER BY c.semester DESC, c.course_no", new CourseRowMapper());
    }

    public Course findById(int id) {
        String sql = COURSE_JOIN_SQL + " WHERE c.course_id = ?";
        List<Course> list = jdbcTemplate.query(sql, new CourseRowMapper(), id);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<Course> findByTeacherId(int teacherId) {
        String sql = COURSE_JOIN_SQL + " WHERE c.teacher_id = ? ORDER BY c.semester DESC";
        return jdbcTemplate.query(sql, new CourseRowMapper(), teacherId);
    }

    public List<Course> findBySemester(String semester) {
        String sql = COURSE_JOIN_SQL + " WHERE c.semester = ? ORDER BY c.course_no";
        return jdbcTemplate.query(sql, new CourseRowMapper(), semester);
    }

    public List<Course> findByTeacherAndSemester(int teacherId, String semester) {
        String sql = COURSE_JOIN_SQL + " WHERE c.teacher_id = ? AND c.semester = ? ORDER BY c.course_no";
        return jdbcTemplate.query(sql, new CourseRowMapper(), teacherId, semester);
    }

    public List<Course> search(String keyword) {
        String sql = COURSE_JOIN_SQL + " WHERE c.course_name LIKE ? OR c.course_no LIKE ? ORDER BY c.semester DESC";
        String kw = "%" + keyword + "%";
        return jdbcTemplate.query(sql, new CourseRowMapper(), kw, kw);
    }

    public int save(Course course) {
        String sql = "INSERT INTO course (course_name, course_no, credit, hours, teacher_id, semester, college_id, exam_type) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        return jdbcTemplate.update(sql,
                course.getCourseName(), course.getCourseNo(), course.getCredit(), course.getHours(),
                course.getTeacherId(), course.getSemester(), course.getCollegeId(),
                course.getExamType() != null ? course.getExamType() : "exam");
    }

    public int update(Course course) {
        String sql = "UPDATE course SET course_name=?, course_no=?, credit=?, hours=?, teacher_id=?, semester=?, college_id=?, exam_type=? " +
                     "WHERE course_id=?";
        return jdbcTemplate.update(sql,
                course.getCourseName(), course.getCourseNo(), course.getCredit(), course.getHours(),
                course.getTeacherId(), course.getSemester(), course.getCollegeId(), course.getExamType(),
                course.getCourseId());
    }

    public int delete(int courseId) {
        // 先删除该课程的所有成绩，避免外键约束错误
        jdbcTemplate.update("DELETE FROM grade WHERE course_id = ?", courseId);
        String sql = "DELETE FROM course WHERE course_id = ?";
        return jdbcTemplate.update(sql, courseId);
    }
}
