package com.grade.controller;

import com.grade.model.*;
import com.grade.service.AdminService;
import com.grade.service.CourseService;
import com.grade.service.GradeService;
import com.grade.service.LogAnalysisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.List;
import java.util.Map;

/**
 * 管理员控制器
 * 负责系统后台管理：学院/专业/班级/学生/教师/课程的CRUD操作，
 * 以及成绩等级配置管理和成绩重算功能
 */
@Controller
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private AdminService adminService;

    @Autowired
    private GradeService gradeService;

    @Autowired
    private CourseService courseService;

    static int checkAdminRole(HttpSession session) {
        Object role = session.getAttribute("ROLE");
        Object user = session.getAttribute("LOGIN_USER");
        if (!"admin".equals(role) || !(user instanceof Admin)) {
            throw new RuntimeException("Access denied");
        }
        return ((Admin) user).getAdminId();
    }

    static void protectLogs(HttpSession session, HttpServletResponse response) {
        checkAdminRole(session);
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Referrer-Policy", "no-referrer");
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("stats", adminService.getDashboardStats());
        model.addAttribute("semesters", courseService.getSemesters());
        return "admin/dashboard";
    }

    @GetMapping("/access-logs")
    public String accessLogs(@RequestParam Map<String, String> params, HttpSession session,
                             HttpServletResponse response, Model model) {
        protectLogs(session, response);
        return showAccessLogs(params, false, response, model);
    }

    @GetMapping("/access-logs/timeline")
    public String accessTimeline(@RequestParam Map<String, String> params, HttpSession session,
                                 HttpServletResponse response, Model model) {
        protectLogs(session, response);
        model.addAttribute("eventResults", AccessLogQuery.EVENT_RESULTS);
        return showAccessLogs(params, true, response, model);
    }

    private String showAccessLogs(Map<String, String> params, boolean timeline,
                                  HttpServletResponse response, Model model) {
        String view = timeline ? "admin/access_log_timeline" : "admin/access_logs";
        AccessLogQuery query;
        try {
            query = new AccessLogQuery(params, timeline);
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("filterError", invalid.getMessage());
            model.addAttribute("filters", params);
            model.addAttribute("pageSize", params.getOrDefault("size", "50"));
            return view;
        }
        AccessLogPage page = adminService.searchAccessLogs(query);
        model.addAttribute("filters", query.filters);
        model.addAttribute("pageSize", query.size);
        model.addAttribute("logPage", page);
        model.addAttribute("analysisLimit", LogAnalysisService.MAX_LOGS);
        model.addAttribute("listParams", query.listParameters(page.getNumber(), page.getSnapshot()));
        return view;
    }

    @GetMapping("/access-logs/statistics")
    public String accessLogStatistics(HttpSession session, HttpServletResponse response, Model model) {
        protectLogs(session, response);
        model.addAttribute("stats", adminService.getAccessLogStatistics());
        return "admin/access_log_statistics";
    }

    @GetMapping("/access-logs/security")
    public String securityOverview(@RequestParam(value = "days", defaultValue = "7") String days,
                                   @RequestParam(value = "page", defaultValue = "1") long page,
                                   @RequestParam(value = "snapshot", required = false) Long snapshot,
                                   HttpSession session, HttpServletResponse response, Model model) {
        protectLogs(session, response);
        if (!days.matches("1|7|30") || page < 1 || (snapshot != null && snapshot < 1)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("filterError", "统计时段或页码无效，请重新选择今天、近 7 天或近 30 天。");
        } else {
            model.addAttribute("stats", adminService.getSecurityOverview(Integer.parseInt(days), page,
                    snapshot == null ? Long.MAX_VALUE : snapshot));
        }
        return "admin/access_log_security";
    }

    @GetMapping("/access-logs/{logId}")
    public String accessLogDetail(@PathVariable("logId") String logId, @RequestParam Map<String, String> params,
                                  HttpSession session, HttpServletResponse response, Model model) {
        protectLogs(session, response);
        long id;
        try {
            boolean fromTimeline = "timeline".equals(params.get("back"));
            AccessLogQuery query = new AccessLogQuery(params, fromTimeline);
            model.addAttribute("fromTimeline", fromTimeline);
            model.addAttribute("listParams", query.listParameters(query.page, query.snapshot));
            id = AccessLogQuery.parseLogId(logId);
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("detailError", invalid.getMessage());
            return "admin/access_log_detail";
        }
        Map<String, Object> entry = adminService.getAccessLog(id);
        if (entry == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("detailError", "未找到这条日志。记录可能已超过 30 天保留期。");
        } else {
            model.addAttribute("entry", entry);
        }
        return "admin/access_log_detail";
    }

    @GetMapping("/account-archive")
    public String accountArchive(@RequestParam(value = "before", required = false) Long before,
                                 HttpSession session, HttpServletResponse response, Model model) {
        checkAdminRole(session);
        response.setHeader("Cache-Control", "no-store");
        int pageSize = 50;
        List<Map<String, Object>> events = adminService.accountHistory(
                before == null ? Long.MAX_VALUE : before, pageSize + 1);
        if (events.size() > pageSize) {
            events = events.subList(0, pageSize);
            model.addAttribute("nextBefore", events.get(pageSize - 1).get("event_id"));
        }
        model.addAttribute("events", events);
        model.addAttribute("latest", before == null);
        return "admin/account_archive";
    }

    // ===== Colleges =====

    @GetMapping("/colleges")
    public String colleges(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("colleges", adminService.getAllColleges());
        return "admin/colleges";
    }

    @PostMapping("/college/save")
    public String saveCollege(HttpSession session, College college, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.saveCollege(college);
        ra.addFlashAttribute("msg", "学院添加成功");
        return "redirect:/admin/colleges";
    }

    @GetMapping("/college/delete/{id}")
    public String deleteCollege(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        adminService.deleteCollege(id, adminId);
        ra.addFlashAttribute("msg", "学院删除成功");
        return "redirect:/admin/colleges";
    }

    // ===== Majors =====

    @GetMapping("/majors")
    public String majors(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("majors", adminService.getAllMajors());
        model.addAttribute("colleges", adminService.getAllColleges());
        return "admin/majors";
    }

    @PostMapping("/major/save")
    public String saveMajor(HttpSession session, Major major, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.saveMajor(major);
        ra.addFlashAttribute("msg", "专业添加成功");
        return "redirect:/admin/majors";
    }

    @GetMapping("/major/delete/{id}")
    public String deleteMajor(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        adminService.deleteMajor(id, adminId);
        ra.addFlashAttribute("msg", "专业删除成功");
        return "redirect:/admin/majors";
    }

    // ===== Classes =====

    @GetMapping("/classes")
    public String classes(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("classes", adminService.getAllClasses());
        model.addAttribute("majors", adminService.getAllMajors());
        return "admin/classes";
    }

    @PostMapping("/class/save")
    public String saveClass(HttpSession session, ClassInfo classInfo, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.saveClass(classInfo);
        ra.addFlashAttribute("msg", "班级添加成功");
        return "redirect:/admin/classes";
    }

    @GetMapping("/class/delete/{id}")
    public String deleteClass(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        adminService.deleteClass(id, adminId);
        ra.addFlashAttribute("msg", "班级删除成功");
        return "redirect:/admin/classes";
    }

    // ===== Students =====

    @GetMapping("/students")
    public String students(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("students", adminService.getAllStudents());
        model.addAttribute("classes", adminService.getAllClasses());
        return "admin/students";
    }

    @PostMapping("/student/save")
    public String saveStudent(HttpSession session, Student student, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        if (!validInitialPassword(student.getPassword())) {
            ra.addFlashAttribute("error", "请设置至少 6 位的初始密码");
            return "redirect:/admin/students";
        }
        try {
            adminService.saveStudent(student, adminId);
            ra.addFlashAttribute("msg", "学生添加成功");
        } catch (Exception e) {
            ra.addFlashAttribute("error", "添加失败: 学号已存在或其他错误");
        }
        return "redirect:/admin/students";
    }

    @GetMapping("/student/delete/{id}")
    public String deleteStudent(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        adminService.deleteStudent(id, adminId);
        ra.addFlashAttribute("msg", "学生删除成功");
        return "redirect:/admin/students";
    }

    private static boolean validInitialPassword(String password) {
        return password != null && password.length() >= 6 && !password.trim().isEmpty();
    }

    @PostMapping("/{accountType:student|teacher}/reset-pwd/{id}")
    public String resetPassword(@PathVariable String accountType, @PathVariable int id,
                                @RequestParam String resetToken, @RequestParam String newPassword,
                                @RequestParam String confirmPassword, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        boolean student = "student".equals(accountType);
        String redirect = student ? "redirect:/admin/students" : "redirect:/admin/teachers";
        if (!resetToken.equals(session.getAttribute("passwordResetToken"))) {
            ra.addFlashAttribute("error", "请重新登录后重试");
        } else if (!validInitialPassword(newPassword) || !newPassword.equals(confirmPassword)) {
            ra.addFlashAttribute("error", "请两次输入相同的新密码，至少 6 位");
        } else {
            int updated = student ? adminService.resetPassword(id, adminId, newPassword)
                    : adminService.resetTeacherPassword(id, adminId, newPassword);
            if (updated == 1) {
                ra.addFlashAttribute("msg", "密码已重置");
            } else {
                ra.addFlashAttribute("error", "账号不存在或密码未变更");
            }
        }
        return redirect;
    }

    // ===== Teachers =====

    @GetMapping("/teachers")
    public String teachers(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("teachers", adminService.getAllTeachers());
        model.addAttribute("colleges", adminService.getAllColleges());
        return "admin/teachers";
    }

    @PostMapping("/teacher/save")
    public String saveTeacher(HttpSession session, Teacher teacher, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        if (!validInitialPassword(teacher.getPassword())) {
            ra.addFlashAttribute("error", "请设置至少 6 位的初始密码");
            return "redirect:/admin/teachers";
        }
        try {
            adminService.saveTeacher(teacher, adminId);
            ra.addFlashAttribute("msg", "教师添加成功");
        } catch (Exception e) {
            ra.addFlashAttribute("error", "添加失败: 工号已存在或其他错误");
        }
        return "redirect:/admin/teachers";
    }

    @PostMapping("/teacher/update")
    public String updateTeacher(HttpSession session, Teacher teacher, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.updateTeacher(teacher);
        ra.addFlashAttribute("msg", "教师更新成功");
        return "redirect:/admin/teachers";
    }

    @GetMapping("/teacher/delete/{id}")
    public String deleteTeacher(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        int adminId = checkAdminRole(session);
        adminService.deleteTeacher(id, adminId);
        ra.addFlashAttribute("msg", "教师删除成功");
        return "redirect:/admin/teachers";
    }

    // ===== Courses =====

    @GetMapping("/courses")
    public String courses(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("courses", adminService.getAllCourses());
        model.addAttribute("teachers", adminService.getAllTeachers());
        model.addAttribute("colleges", adminService.getAllColleges());
        return "admin/courses";
    }

    @PostMapping("/course/save")
    public String saveCourse(HttpSession session, Course course, RedirectAttributes ra) {
        checkAdminRole(session);
        try {
            adminService.saveCourse(course);
            ra.addFlashAttribute("msg", "课程添加成功");
        } catch (Exception e) {
            ra.addFlashAttribute("error", "添加失败: 课程编号已存在或其他错误");
        }
        return "redirect:/admin/courses";
    }

    @PostMapping("/course/update")
    public String updateCourse(HttpSession session, Course course, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.updateCourse(course);
        ra.addFlashAttribute("msg", "课程更新成功");
        return "redirect:/admin/courses";
    }

    @GetMapping("/course/delete/{id}")
    public String deleteCourse(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.deleteCourse(id);
        ra.addFlashAttribute("msg", "课程删除成功");
        return "redirect:/admin/courses";
    }

    // ===== Grade Config =====

    @GetMapping("/gradeConfig")
    public String gradeConfig(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("configs", adminService.getAllGradeConfigs());
        return "admin/gradeConfig";
    }

    @PostMapping("/gradeConfig/save")
    public String saveGradeConfig(HttpSession session, GradeConfig gc, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.saveGradeConfig(gc);
        ra.addFlashAttribute("msg", "成绩等级配置添加成功");
        return "redirect:/admin/gradeConfig";
    }

    @PostMapping("/gradeConfig/update")
    public String updateGradeConfig(HttpSession session, GradeConfig gc, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.updateGradeConfig(gc);
        ra.addFlashAttribute("msg", "成绩等级配置更新成功");
        return "redirect:/admin/gradeConfig";
    }

    @GetMapping("/gradeConfig/delete/{id}")
    public String deleteGradeConfig(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.deleteGradeConfig(id);
        ra.addFlashAttribute("msg", "成绩等级配置删除成功");
        return "redirect:/admin/gradeConfig";
    }

    // ===== Recalculate =====

    @GetMapping("/recalculate")
    public String recalculate(HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.recalculateGrades();
        ra.addFlashAttribute("msg", "成绩重算完成");
        return "redirect:/admin/dashboard";
    }
}
