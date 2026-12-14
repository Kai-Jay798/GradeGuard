package com.grade.controller;

import com.grade.service.CourseService;
import com.grade.service.GradeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 统计接口控制器
 * 提供JSON格式的统计数据API：成绩分布、分数段统计、院系/专业统计、GPA排名
 */
@Controller
@RequestMapping("/stats")
public class StatsController {

    @Autowired
    private GradeService gradeService;

    @Autowired
    private CourseService courseService;

    private void checkLogin(HttpSession session) {
        Object user = session.getAttribute("LOGIN_USER");
        if (user == null) {
            throw new RuntimeException("Access denied");
        }
    }

    @GetMapping("/api/distribution/{courseId}")
    @ResponseBody
    public List<Map<String, Object>> getDistribution(@PathVariable int courseId, HttpSession session) {
        checkLogin(session);
        return gradeService.getGradeDistribution(courseId);
    }

    @GetMapping("/api/score-distribution/{courseId}")
    @ResponseBody
    public Map<String, Object> getScoreDistribution(@PathVariable int courseId, HttpSession session) {
        checkLogin(session);
        return gradeService.getScoreDistribution(courseId);
    }

    @GetMapping("/api/college-stats")
    @ResponseBody
    public List<Map<String, Object>> getCollegeStats(@RequestParam(defaultValue = "") String semester, HttpSession session) {
        checkLogin(session);
        if (semester.isEmpty()) {
            semester = courseService.getSemesters().isEmpty() ? "" : courseService.getSemesters().iterator().next();
        }
        return gradeService.getCollegeStats(semester);
    }

    @GetMapping("/api/gpa-rank/{classId}")
    @ResponseBody
    public List<Map<String, Object>> getGPARank(@PathVariable int classId, HttpSession session) {
        checkLogin(session);
        return gradeService.getGPARank(classId);
    }

    @GetMapping("/api/major-stats")
    @ResponseBody
    public List<Map<String, Object>> getMajorStats(@RequestParam(defaultValue = "") String semester, HttpSession session) {
        checkLogin(session);
        if (semester.isEmpty()) {
            semester = courseService.getSemesters().isEmpty() ? "" : courseService.getSemesters().iterator().next();
        }
        return gradeService.getMajorStats(semester);
    }

    @GetMapping("/api/pass-rate")
    @ResponseBody
    public Map<String, Object> getPassRate(@RequestParam(defaultValue = "") String semester, HttpSession session) {
        checkLogin(session);
        if (semester.isEmpty()) {
            semester = courseService.getSemesters().isEmpty() ? "" : courseService.getSemesters().iterator().next();
        }
        List<Map<String, Object>> stats = gradeService.getCollegeStats(semester);
        Map<String, Object> result = new HashMap<>();
        if (stats != null && !stats.isEmpty()) {
            result.put("colleges", stats);
            double totalPass = 0;
            double totalCount = 0;
            for (Map<String, Object> row : stats) {
                Object passRate = row.get("pass_rate");
                Object totalGrades = row.get("total_grades");
                if (passRate != null && totalGrades != null) {
                    totalCount += ((Number) totalGrades).doubleValue();
                    totalPass += ((Number) passRate).doubleValue() * ((Number) totalGrades).doubleValue() / 100.0;
                }
            }
            double overallRate = totalCount > 0 ? Math.round(totalPass / totalCount * 1000.0) / 10.0 : 0.0;
            result.put("overallPassRate", overallRate);
        }
        return result;
    }
}
