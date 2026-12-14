package com.grade.dao;

import com.grade.model.Grade;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;
import java.util.Map;

/**
 * 成绩数据访问层
 * 封装所有成绩相关的数据库操作，包括CRUD、存储过程调用、统计查询等
 */
@Repository
public class GradeDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Autowired
    private DataSource dataSource;

    private static final class GradeRowMapper implements RowMapper<Grade> {
        @Override
        public Grade mapRow(ResultSet rs, int rowNum) throws SQLException {
            Grade g = new Grade();
            g.setGradeId(rs.getInt("grade_id"));
            g.setStudentId(rs.getInt("student_id"));
            g.setCourseId(rs.getInt("course_id"));
            g.setScore(rs.getDouble("score"));
            g.setGradeLevel(rs.getString("grade_level"));
            g.setGpa(rs.getObject("gpa") != null ? rs.getDouble("gpa") : null);
            g.setExamType(rs.getString("exam_type"));
            g.setInputTime(rs.getTimestamp("input_time"));
            g.setUpdateTime(rs.getTimestamp("update_time"));
            try { g.setStudentNo(rs.getString("student_no")); } catch (SQLException ignored) {}
            try { g.setStudentName(rs.getString("student_name")); } catch (SQLException ignored) {}
            try { g.setCourseName(rs.getString("course_name")); } catch (SQLException ignored) {}
            try { g.setCourseNo(rs.getString("course_no")); } catch (SQLException ignored) {}
            try { g.setCredit(rs.getDouble("credit")); } catch (SQLException ignored) {}
            try { g.setSemester(rs.getString("semester")); } catch (SQLException ignored) {}
            try { g.setClassName(rs.getString("class_name")); } catch (SQLException ignored) {}
            return g;
        }
    }

    private static final String GRADE_JOIN_SQL =
        "SELECT g.*, s.student_no, s.name AS student_name, " +
        "co.course_name, co.course_no, co.credit, co.semester, " +
        "cl.class_name " +
        "FROM grade g " +
        "JOIN student s ON g.student_id = s.student_id " +
        "JOIN course co ON g.course_id = co.course_id " +
        "JOIN class_info cl ON s.class_id = cl.class_id";

    public List<Grade> findByStudentId(int studentId) {
        String sql = GRADE_JOIN_SQL + " WHERE g.student_id = ? ORDER BY co.semester DESC, co.course_no";
        return jdbcTemplate.query(sql, new GradeRowMapper(), studentId);
    }

    public List<Grade> findByStudentNo(String studentNo) {
        String sql = GRADE_JOIN_SQL + " WHERE s.student_no = ? ORDER BY co.semester DESC, co.course_no";
        return jdbcTemplate.query(sql, new GradeRowMapper(), studentNo);
    }

    public List<Grade> findByCourseId(int courseId) {
        String sql = GRADE_JOIN_SQL + " WHERE g.course_id = ? ORDER BY s.student_no";
        return jdbcTemplate.query(sql, new GradeRowMapper(), courseId);
    }

    public Grade findByStudentAndCourse(int studentId, int courseId, String examType) {
        String sql = GRADE_JOIN_SQL + " WHERE g.student_id = ? AND g.course_id = ? AND g.exam_type = ?";
        List<Grade> list = jdbcTemplate.query(sql, new GradeRowMapper(), studentId, courseId, examType);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<Grade> findByClassIdAndCourseId(int classId, int courseId) {
        String sql = GRADE_JOIN_SQL + " WHERE s.class_id = ? AND g.course_id = ? ORDER BY s.student_no";
        return jdbcTemplate.query(sql, new GradeRowMapper(), classId, courseId);
    }

    public Map<String, Object> inputGrade(Grade grade) {
        SimpleJdbcCall jdbcCall = new SimpleJdbcCall(dataSource)
                .withProcedureName("sp_input_grade");
        MapSqlParameterSource params = new MapSqlParameterSource();
        params.addValue("p_student_id", grade.getStudentId());
        params.addValue("p_course_id", grade.getCourseId());
        params.addValue("p_score", grade.getScore());
        params.addValue("p_exam_type", grade.getExamType() != null ? grade.getExamType() : "final");
        Map<String, Object> result = jdbcCall.execute(params);
        return result;
    }

    public void batchInput(List<Grade> grades) {
        for (Grade grade : grades) {
            inputGrade(grade);
        }
    }

    public int delete(int gradeId) {
        String sql = "DELETE FROM grade WHERE grade_id = ?";
        return jdbcTemplate.update(sql, gradeId);
    }

    public List<Map<String, Object>> getCourseStats(int courseId, int classId) {
        SimpleJdbcCall jdbcCall = new SimpleJdbcCall(dataSource)
                .withProcedureName("sp_course_stats_by_class");
        MapSqlParameterSource params = new MapSqlParameterSource();
        params.addValue("p_course_id", courseId);
        params.addValue("p_class_id", classId);
        Map<String, Object> result = jdbcCall.execute(params);
        // SimpleJdbcCall with result set returns a list under the first result key
        for (Object value : result.values()) {
            if (value instanceof List) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> list = (List<Map<String, Object>>) value;
                return list;
            }
        }
        return null;
    }

    public List<Map<String, Object>> getCollegeStats(String semester) {
        SimpleJdbcCall jdbcCall = new SimpleJdbcCall(dataSource)
                .withProcedureName("sp_stats_by_college");
        MapSqlParameterSource params = new MapSqlParameterSource();
        params.addValue("p_semester", semester);
        Map<String, Object> result = jdbcCall.execute(params);
        for (Object value : result.values()) {
            if (value instanceof List) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> list = (List<Map<String, Object>>) value;
                return list;
            }
        }
        return null;
    }

    public List<Map<String, Object>> getGPARank(int classId) {
        SimpleJdbcCall jdbcCall = new SimpleJdbcCall(dataSource)
                .withProcedureName("sp_student_gpa_rank");
        MapSqlParameterSource params = new MapSqlParameterSource();
        params.addValue("p_class_id", classId);
        Map<String, Object> result = jdbcCall.execute(params);
        for (Object value : result.values()) {
            if (value instanceof List) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> list = (List<Map<String, Object>>) value;
                return list;
            }
        }
        return null;
    }

    public List<Map<String, Object>> getMajorStats(String semester) {
        SimpleJdbcCall jdbcCall = new SimpleJdbcCall(dataSource)
                .withProcedureName("sp_stats_by_major");
        MapSqlParameterSource params = new MapSqlParameterSource();
        params.addValue("p_semester", semester);
        Map<String, Object> result = jdbcCall.execute(params);
        for (Object value : result.values()) {
            if (value instanceof List) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> list = (List<Map<String, Object>>) value;
                return list;
            }
        }
        return null;
    }

    public List<Map<String, Object>> getGradeDistribution(int courseId) {
        String sql = "SELECT g.grade_level, COUNT(*) AS count, " +
                     "ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM grade WHERE course_id = ?), 1) AS percentage " +
                     "FROM grade g WHERE g.course_id = ? " +
                     "GROUP BY g.grade_level ORDER BY g.grade_level";
        return jdbcTemplate.queryForList(sql, courseId, courseId);
    }
}
