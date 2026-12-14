package com.grade.controller;

import com.grade.model.*;
import com.grade.service.AdminService;
import com.grade.service.GradeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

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

    private void checkAdminRole(HttpSession session) {
        Object role = session.getAttribute("ROLE");
        if (role == null || !"admin".equals(role.toString())) {
            throw new RuntimeException("Access denied");
        }
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("stats", adminService.getDashboardStats());
        return "admin/dashboard";
    }

    @GetMapping("/access-logs")
    public String accessLogs(HttpSession session, Model model) {
        checkAdminRole(session);
        model.addAttribute("logs", adminService.recentAccessLogs());
        return "admin/access_logs";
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
        checkAdminRole(session);
        adminService.deleteCollege(id);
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
        checkAdminRole(session);
        adminService.deleteMajor(id);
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
        checkAdminRole(session);
        adminService.deleteClass(id);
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
        checkAdminRole(session);
        try {
            adminService.saveStudent(student);
            ra.addFlashAttribute("msg", "学生添加成功");
        } catch (Exception e) {
            ra.addFlashAttribute("error", "添加失败: 学号已存在或其他错误");
        }
        return "redirect:/admin/students";
    }

    @GetMapping("/student/delete/{id}")
    public String deleteStudent(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.deleteStudent(id);
        ra.addFlashAttribute("msg", "学生删除成功");
        return "redirect:/admin/students";
    }

    @GetMapping("/student/reset-pwd/{id}")
    public String resetPassword(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.resetPassword(id);
        ra.addFlashAttribute("msg", "密码已重置");
        return "redirect:/admin/students";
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
        checkAdminRole(session);
        try {
            adminService.saveTeacher(teacher);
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
        checkAdminRole(session);
        adminService.deleteTeacher(id);
        ra.addFlashAttribute("msg", "教师删除成功");
        return "redirect:/admin/teachers";
    }

    @GetMapping("/teacher/reset-pwd/{id}")
    public String resetTeacherPassword(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        checkAdminRole(session);
        adminService.resetTeacherPassword(id);
        ra.addFlashAttribute("msg", "密码已重置");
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
