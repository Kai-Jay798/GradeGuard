package com.grade.controller;

import com.grade.model.Student;
import com.grade.service.StudentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

/**
 * 学生控制器
 * 负责学生端功能：成绩查询、个人信息管理、密码修改
 */
@Controller
@RequestMapping("/student")
public class StudentController {

    @Autowired
    private StudentService studentService;

    private void checkStudentRole(HttpSession session) {
        Object role = session.getAttribute("ROLE");
        if (role == null || !"student".equals(role.toString())) {
            throw new RuntimeException("Access denied");
        }
    }

    private Student getLoginStudent(HttpSession session) {
        checkStudentRole(session);
        return (Student) session.getAttribute("LOGIN_USER");
    }

    @GetMapping("/grades")
    public String grades(HttpSession session, Model model) {
        Student student = getLoginStudent(session);
        model.addAttribute("grades", studentService.getGrades(student.getStudentNo()));
        model.addAttribute("student", student);
        return "student/grades";
    }

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        Student student = getLoginStudent(session);
        model.addAttribute("student", studentService.getProfile(student.getStudentNo()));
        return "student/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(HttpSession session, Student form, RedirectAttributes ra) {
        Student loginUser = getLoginStudent(session);
        form.setStudentId(loginUser.getStudentId());
        form.setStudentNo(loginUser.getStudentNo());
        studentService.updateProfile(form);
        // Update session
        Student updated = studentService.getProfile(loginUser.getStudentNo());
        session.setAttribute("LOGIN_USER", updated);
        ra.addFlashAttribute("msg", "个人信息更新成功");
        return "redirect:/student/profile";
    }

    @GetMapping("/password")
    public String passwordPage() {
        return "student/password";
    }

    @PostMapping("/password")
    public String changePassword(HttpSession session,
                                 @RequestParam("oldPassword") String oldPwd,
                                 @RequestParam("newPassword") String newPwd,
                                 RedirectAttributes ra) {
        Student student = getLoginStudent(session);
        boolean success = studentService.changePassword(student.getStudentNo(), oldPwd, newPwd);
        if (success) {
            ra.addFlashAttribute("msg", "密码修改成功");
        } else {
            ra.addFlashAttribute("error", "原密码错误");
        }
        return "redirect:/student/password";
    }
}
