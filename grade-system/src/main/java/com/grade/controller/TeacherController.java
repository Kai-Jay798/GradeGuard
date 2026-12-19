package com.grade.controller;

import com.grade.filter.AccessLogFilter;
import com.grade.model.Course;
import com.grade.model.Grade;
import com.grade.model.Student;
import com.grade.model.Teacher;
import com.grade.service.AdminService;
import com.grade.service.CourseService;
import com.grade.service.GradeService;
import com.grade.service.StudentService;
import com.grade.service.TeacherService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 教师控制器
 * 负责教师端功能：课程管理、成绩录入、成绩查看、课程统计
 */
@Controller
@RequestMapping("/teacher")
public class TeacherController {

    @Autowired
    private TeacherService teacherService;

    @Autowired
    private CourseService courseService;

    @Autowired
    private GradeService gradeService;

    @Autowired
    private StudentService studentService;

    @Autowired
    private AdminService adminService;

    private void checkTeacherRole(HttpSession session) {
        Object role = session.getAttribute("ROLE");
        if (role == null || !"teacher".equals(role.toString())) {
            throw new RuntimeException("Access denied");
        }
    }

    private Teacher getLoginTeacher(HttpSession session) {
        checkTeacherRole(session);
        return (Teacher) session.getAttribute("LOGIN_USER");
    }

    @GetMapping("/courses")
    public String courses(HttpSession session, Model model) {
        Teacher teacher = getLoginTeacher(session);
        model.addAttribute("courses", teacherService.getMyCourses(teacher.getTeacherId()));
        model.addAttribute("semesters", courseService.getSemesters());
        return "teacher/courses";
    }

    @GetMapping("/grades/input/{courseId}")
    public String inputGradesPage(@PathVariable int courseId, HttpSession session, Model model) {
        getLoginTeacher(session);
        Course course = courseService.getCourseById(courseId);
        // 获取该课程所属学院的所有学生
        List<Student> students = studentService.getStudentsByCollegeId(course.getCollegeId());
        // 获取已有成绩，用于预填
        List<Grade> existingGrades = gradeService.getGradesByCourseId(courseId);
        Map<Integer, Double> existingScoreMap = new HashMap<>();
        for (Grade g : existingGrades) {
            existingScoreMap.put(g.getStudentId(), g.getScore());
        }
        model.addAttribute("course", course);
        model.addAttribute("students", students);
        model.addAttribute("existingScores", existingScoreMap);
        model.addAttribute("gradeConfigs", adminService.getAllGradeConfigs());
        return "teacher/input_grades";
    }

    @PostMapping("/grades/input/{courseId}")
    public String inputGrades(@PathVariable int courseId,
                              @RequestParam(value = "studentIds", required = false) int[] studentIds,
                              @RequestParam(value = "scores", required = false) String[] scores,
                              HttpServletRequest request,
                              HttpSession session,
                              RedirectAttributes ra) {
        getLoginTeacher(session);
        if (studentIds == null || scores == null || studentIds.length == 0) {
            request.setAttribute(AccessLogFilter.RESULT, "GRADE_EMPTY");
            ra.addFlashAttribute("msg", "没有可录入的成绩");
            return "redirect:/teacher/courses";
        }
        int count = 0;
        try {
            for (int i = 0; i < studentIds.length && i < scores.length; i++) {
                // 跳过空的或无效的分数
                if (scores[i] == null || scores[i].trim().isEmpty()) continue;
                double score;
                try {
                    score = Double.parseDouble(scores[i].trim());
                } catch (NumberFormatException e) {
                    continue;
                }
                if (score < 0 || score > 100) continue;
                Grade grade = new Grade();
                grade.setCourseId(courseId);
                grade.setStudentId(studentIds[i]);
                grade.setScore(score);
                grade.setExamType("final");
                gradeService.inputGrade(grade);
                count++;
            }
            request.setAttribute(AccessLogFilter.RESULT, count > 0 ? "GRADE_SAVED" : "GRADE_EMPTY");
            ra.addFlashAttribute("msg", "成绩录入成功，共 " + count + " 条记录");
        } catch (Exception e) {
            request.setAttribute(AccessLogFilter.RESULT, count > 0 ? "GRADE_PARTIAL" : "GRADE_FAILED");
            ra.addFlashAttribute("error", "成绩录入失败: " + e.getMessage());
        }
        return "redirect:/teacher/courses";
    }

    @GetMapping("/grades/view/{courseId}")
    public String viewGrades(@PathVariable int courseId, HttpSession session, Model model) {
        getLoginTeacher(session);
        model.addAttribute("course", courseService.getCourseById(courseId));
        model.addAttribute("gradeList", gradeService.getGradesByCourseId(courseId));
        return "teacher/view_grades";
    }

    @GetMapping("/stats/{courseId}")
    public String courseStats(@PathVariable int courseId, HttpSession session, Model model) {
        getLoginTeacher(session);
        Course course = courseService.getCourseById(courseId);
        model.addAttribute("course", course);
        List<Grade> grades = gradeService.getGradesByCourseId(courseId);
        model.addAttribute("distribution", GradeService.getScoreDistribution(grades));
        model.addAttribute("levels", GradeService.countByLevel(grades));
        if (grades != null && !grades.isEmpty()) {
            double total = 0, max = 0, min = 100;
            int passCount = 0;
            for (Grade g : grades) {
                double s = g.getScore();
                total += s;
                if (s > max) max = s;
                if (s < min) min = s;
                if (s >= 60) passCount++;
            }
            Map<String, Object> stats = new HashMap<>();
            stats.put("avgScore", Math.round(total / grades.size() * 10.0) / 10.0);
            stats.put("maxScore", max);
            stats.put("minScore", min);
            stats.put("passRate", Math.round(passCount * 1000.0 / grades.size()) / 10.0);
            model.addAttribute("stats", stats);
        }
        return "teacher/course_stats";
    }

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        Teacher teacher = getLoginTeacher(session);
        model.addAttribute("teacher", teacherService.getTeacherById(teacher.getTeacherId()));
        return "teacher/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(HttpSession session, Teacher form, RedirectAttributes ra) {
        Teacher loginUser = getLoginTeacher(session);
        teacherService.updatePhone(loginUser.getTeacherId(), form.getPhone());
        Teacher updated = teacherService.getTeacherById(loginUser.getTeacherId());
        session.setAttribute("LOGIN_USER", updated);
        ra.addFlashAttribute("msg", "个人信息更新成功");
        return "redirect:/teacher/profile";
    }

    @GetMapping("/password")
    public String passwordPage() {
        return "teacher/password";
    }

    @PostMapping("/password")
    public String changePassword(HttpSession session,
                                 @RequestParam("oldPassword") String oldPwd,
                                 @RequestParam("newPassword") String newPwd,
                                 RedirectAttributes ra) {
        Teacher teacher = getLoginTeacher(session);
        boolean success = teacherService.changePassword(teacher.getTeacherId(), oldPwd, newPwd);
        if (success) {
            ra.addFlashAttribute("msg", "密码修改成功");
        } else {
            ra.addFlashAttribute("error", "原密码错误");
        }
        return "redirect:/teacher/password";
    }
}
