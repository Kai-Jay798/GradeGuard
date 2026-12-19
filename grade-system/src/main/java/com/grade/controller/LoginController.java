package com.grade.controller;

import com.grade.filter.AccessLogFilter;
import com.grade.model.Admin;
import com.grade.model.Student;
import com.grade.model.Teacher;
import com.grade.service.AdminService;
import com.grade.service.StudentService;
import com.grade.service.TeacherService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.UUID;

/**
 * 登录控制器
 * 处理三端（学生/教师/管理员）统一登录认证
 */
@Controller
public class LoginController {

    @Autowired
    private StudentService studentService;

    @Autowired
    private TeacherService teacherService;

    @Autowired
    private AdminService adminService;

    @GetMapping("/login")
    public String loginPage() {
        return "login";
    }

    @PostMapping("/login")
    public String login(@RequestParam("username") String username,
                        @RequestParam("password") String password,
                        @RequestParam("role") String role,
                        HttpServletRequest request,
                        HttpSession session,
                        Model model) {
        if ("student".equals(role)) {
            Student student = studentService.login(username, password);
            if (student != null) {
                session.setAttribute("LOGIN_USER", student);
                session.setAttribute("ROLE", "student");
                request.setAttribute(AccessLogFilter.RESULT, "LOGIN_SUCCESS");
                return "redirect:/student/grades";
            }
        } else if ("teacher".equals(role)) {
            Teacher teacher = teacherService.login(username, password);
            if (teacher != null) {
                session.setAttribute("LOGIN_USER", teacher);
                session.setAttribute("ROLE", "teacher");
                request.setAttribute(AccessLogFilter.RESULT, "LOGIN_SUCCESS");
                return "redirect:/teacher/courses";
            }
        } else if ("admin".equals(role)) {
            Admin admin = adminService.login(username, password);
            if (admin != null) {
                session.setAttribute("LOGIN_USER", admin);
                session.setAttribute("ROLE", "admin");
                session.setAttribute("passwordResetToken", UUID.randomUUID().toString());
                request.setAttribute(AccessLogFilter.RESULT, "LOGIN_SUCCESS");
                return "redirect:/admin/dashboard";
            }
        }
        request.setAttribute(AccessLogFilter.RESULT, "LOGIN_FAILED");
        model.addAttribute("error", "用户名或密码错误");
        return "login";
    }

    @RequestMapping(value = "/logout", method = {RequestMethod.GET, RequestMethod.POST})
    public String logout(HttpSession session, HttpServletRequest request) {
        session.invalidate();
        request.setAttribute(AccessLogFilter.RESULT, "LOGOUT");
        return "redirect:/login";
    }
}
