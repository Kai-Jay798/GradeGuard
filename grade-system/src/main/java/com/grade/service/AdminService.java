package com.grade.service;

import com.grade.dao.*;
import com.grade.model.*;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.ZonedDateTime;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 管理员业务逻辑层
 * 负责系统后台管理：学院/专业/班级/学生/教师/课程CRUD，成绩配置和重算
 */
@Service
public class AdminService {

    @Autowired
    private AdminDao adminDao;

    @Autowired
    private AccessLogDao accessLogDao;

    @Autowired
    private LogAnalysisService logAnalysisService;

    @Autowired
    private AccountArchiveDao archive;

    public List<Map<String, Object>> accountHistory(long before, int limit) {
        return archive.findBefore(before, limit);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public AccessLogPage searchAccessLogs(AccessLogQuery query) {
        return accessLogDao.search(query);
    }

    private static AccessLogQuery period(LocalDate firstDay, ZonedDateTime now) {
        // 与列表的结束分钟对齐。统计页返回后写入的新请求由最大日志编号排除。
        Map<String, String> bounds = new LinkedHashMap<>();
        bounds.put("from", firstDay + "T00:00");
        bounds.put("to", now.toLocalDateTime().truncatedTo(ChronoUnit.MINUTES).toString());
        return new AccessLogQuery(bounds);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public Map<String, Object> getAccessLogStatistics() {
        ZonedDateTime now = ZonedDateTime.now(AccessLogQuery.SHANGHAI);
        LocalDate today = now.toLocalDate();
        LocalDate firstDay = today.minusDays(6);
        AccessLogQuery range = period(firstDay, now);
        Map<String, Object> stats = accessLogDao.statisticsBreakdown(range.start, range.endExclusive);
        Map<String, Long> trend = new LinkedHashMap<>();
        for (LocalDate day = firstDay; !day.isAfter(today); day = day.plusDays(1)) {
            trend.put(day.toString(), 0L);
        }
        long total = 0;
        long snapshot = 0;
        for (Map<String, Object> day : accessLogDao.dailyStatistics(range.start, range.endExclusive)) {
            String date = day.get("log_day").toString();
            long hits = ((Number) day.get("hits")).longValue();
            trend.put(date, hits);
            total += hits;
            snapshot = Math.max(snapshot, ((Number) day.get("newest")).longValue());
            if (today.toString().equals(date)) stats.put("today", day);
        }
        stats.put("trend", trend);
        stats.put("total", total);
        stats.put("snapshot", snapshot);
        stats.putAll(range.filters);
        stats.put("todayFrom", today + "T00:00");
        stats.put("updated", Timestamp.from(now.toInstant()));
        return stats;
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public Map<String, Object> getSecurityOverview(int days, long page, long maxLogId) {
        ZonedDateTime now = ZonedDateTime.now(AccessLogQuery.SHANGHAI);
        AccessLogQuery range = period(now.toLocalDate().minusDays(days - 1), now);
        Map<String, Object> stats = new LinkedHashMap<>(range.filters);
        Map<String, Long> counts = new LinkedHashMap<>();
        long snapshot = 0;
        for (Map<String, Object> row : accessLogDao.resultCounts(range.start, range.endExclusive, maxLogId)) {
            counts.put((String) row.get("action_result"), ((Number) row.get("hits")).longValue());
            snapshot = Math.max(snapshot, ((Number) row.get("newest")).longValue());
        }
        Map<String, Long> events = new LinkedHashMap<>();
        long eventCount = 0;
        for (String result : AccessLogQuery.EVENT_RESULTS) {
            long hits = counts.getOrDefault(result, 0L);
            events.put(result, hits);
            eventCount += hits;
        }
        AccessLogPage groups = accessLogDao.events(range.start, range.endExclusive, snapshot, page);
        for (Map<String, Object> group : groups.getRows()) {
            Timestamp first = (Timestamp) group.get("first_at");
            ZonedDateTime hour = first.toInstant().atZone(AccessLogQuery.SHANGHAI).truncatedTo(ChronoUnit.HOURS);
            group.put("from", hour.toLocalDateTime().toString());
            group.put("to", hour.plusHours(1).isAfter(now)
                    ? range.filters.get("to") : hour.plusMinutes(59).toLocalDateTime().toString());
        }
        stats.put("days", days);
        stats.put("updated", Timestamp.from(now.toInstant()));
        stats.put("snapshot", snapshot);
        stats.put("successes", counts.getOrDefault("LOGIN_SUCCESS", 0L));
        stats.put("events", events);
        stats.put("eventCount", eventCount);
        stats.put("groups", groups);
        stats.put("ai", logAnalysisService.riskSummary(range.start, range.endExclusive));
        return stats;
    }

    public Map<String, Object> getAccessLog(long logId) {
        return accessLogDao.findRecent(logId);
    }

    @Autowired
    private StudentDao studentDao;

    @Autowired
    private TeacherDao teacherDao;

    @Autowired
    private CourseDao courseDao;

    @Autowired
    private GradeDao gradeDao;

    // ===== Auth =====

    public Admin login(String username, String password) {
        Admin admin = adminDao.findByUsername(username);
        if (admin != null && SecurityUtil.verifyPassword(password, admin.getPassword())) {
            return admin;
        }
        return null;
    }

    // ===== Dashboard =====

    public Map<String, Object> getDashboardStats() {
        return adminDao.getDashboardStats();
    }

    // ===== College CRUD =====

    public List<College> getAllColleges() { return adminDao.findAllColleges(); }
    public int saveCollege(College college) { return adminDao.saveCollege(college); }
    public int deleteCollege(int id, int adminId) {
        return archive.withActor("admin", adminId, () -> adminDao.deleteCollege(id));
    }

    // ===== Major CRUD =====

    public List<Major> getAllMajors() { return adminDao.findAllMajors(); }
    public int saveMajor(Major major) { return adminDao.saveMajor(major); }
    public int deleteMajor(int id, int adminId) {
        return archive.withActor("admin", adminId, () -> adminDao.deleteMajor(id));
    }

    // ===== Class CRUD =====

    public List<ClassInfo> getAllClasses() { return adminDao.findAllClasses(); }
    public int saveClass(ClassInfo classInfo) { return adminDao.saveClass(classInfo); }
    public int deleteClass(int id, int adminId) {
        return archive.withActor("admin", adminId, () -> adminDao.deleteClass(id));
    }

    // ===== Student CRUD =====

    public List<Student> getAllStudents() { return adminDao.findAllStudents(); }
    public int saveStudent(Student student, int adminId) {
        return archive.withActor("admin", adminId, () -> adminDao.saveStudent(student));
    }

    public int deleteStudent(int id, int adminId) {
        return archive.withActor("admin", adminId, () -> adminDao.deleteStudent(id));
    }

    public int resetPassword(int studentId, int adminId, String password) {
        Student student = studentDao.findById(studentId);
        if (student == null || SecurityUtil.verifyPassword(password, student.getPassword())) return 0;
        return archive.withActor("admin", adminId, () -> studentDao.updatePassword(studentId, password));
    }

    // ===== Teacher CRUD =====

    public List<Teacher> getAllTeachers() { return teacherDao.findAll(); }
    public int saveTeacher(Teacher teacher, int adminId) {
        return archive.withActor("admin", adminId, () -> teacherDao.save(teacher));
    }

    public int updateTeacher(Teacher teacher) { return teacherDao.update(teacher); }

    public int deleteTeacher(int id, int adminId) {
        return archive.withActor("admin", adminId, () -> teacherDao.delete(id));
    }

    public int resetTeacherPassword(int teacherId, int adminId, String password) {
        Teacher teacher = teacherDao.findById(teacherId);
        if (teacher == null || SecurityUtil.verifyPassword(password, teacher.getPassword())) return 0;
        return archive.withActor("admin", adminId, () -> teacherDao.updatePassword(teacherId, password));
    }

    // ===== Course CRUD =====

    public List<Course> getAllCourses() { return courseDao.findAll(); }
    public Course getCourseById(int id) { return courseDao.findById(id); }
    public int saveCourse(Course course) { return courseDao.save(course); }
    public int updateCourse(Course course) { return courseDao.update(course); }
    public int deleteCourse(int id) { return courseDao.delete(id); }

    // ===== Grade Config CRUD =====

    public List<GradeConfig> getAllGradeConfigs() { return adminDao.findAllGradeConfigs(); }
    public int saveGradeConfig(GradeConfig gc) { return adminDao.saveGradeConfig(gc); }
    public int updateGradeConfig(GradeConfig gc) { return adminDao.updateGradeConfig(gc); }
    public int deleteGradeConfig(int id) { return adminDao.deleteGradeConfig(id); }

    // ===== Recalculate =====

    public void recalculateGrades() {
        // 调用存储过程 sp_recalculate_all_grades，根据当前 grade_config 重新计算所有成绩的 grade_level 和 gpa
        adminDao.recalculateAllGrades();
    }
}
