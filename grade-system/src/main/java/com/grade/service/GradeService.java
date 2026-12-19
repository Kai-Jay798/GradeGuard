package com.grade.service;

import com.grade.dao.GradeDao;
import com.grade.model.Grade;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 成绩业务逻辑层
 * 负责成绩的录入、统计、分布分析等核心业务功能
 */
@Service
public class GradeService {

    @Autowired
    private GradeDao gradeDao;

    public Map<String, Object> inputGrade(Grade grade) {
        return gradeDao.inputGrade(grade);
    }

    public void inputGrades(Integer courseId, List<Map<String, Object>> grades) {
        for (Map<String, Object> item : grades) {
            Grade grade = new Grade();
            grade.setCourseId(courseId);
            grade.setStudentId((Integer) item.get("studentId"));
            grade.setScore(Double.valueOf(item.get("score").toString()));
            grade.setExamType(item.get("examType") != null ? item.get("examType").toString() : "final");
            gradeDao.inputGrade(grade);
        }
    }

    public List<Map<String, Object>> getCourseStats(int courseId, int classId) {
        return gradeDao.getCourseStats(courseId, classId);
    }

    public List<Map<String, Object>> getCollegeStats(String semester) {
        return gradeDao.getCollegeStats(semester);
    }

    public List<Map<String, Object>> getGPARank(int classId) {
        return gradeDao.getGPARank(classId);
    }

    public List<Map<String, Object>> getGradeDistribution(int courseId) {
        return gradeDao.getGradeDistribution(courseId);
    }

    public Map<String, Object> getScoreDistribution(int courseId) {
        return getScoreDistribution(gradeDao.findByCourseId(courseId));
    }

    public static Map<String, Integer> countByLevel(List<Grade> grades) {
        Map<String, Integer> levels = new LinkedHashMap<>();
        grades.stream().sorted(Comparator.comparing(Grade::getScore).reversed()).forEach(grade -> {
            String level = grade.getGradeLevel();
            levels.merge(level == null || level.isEmpty() ? "未定级" : level, 1, Integer::sum);
        });
        return levels;
    }

    public static Map<String, Object> getScoreDistribution(List<Grade> grades) {
        Map<String, Object> distribution = new HashMap<>();
        int excellent = 0, good = 0, medium = 0, pass = 0, fail = 0;
        for (Grade g : grades) {
            double score = g.getScore();
            if (score >= 90) excellent++;
            else if (score >= 80) good++;
            else if (score >= 70) medium++;
            else if (score >= 60) pass++;
            else fail++;
        }
        distribution.put("excellent", excellent);
        distribution.put("good", good);
        distribution.put("medium", medium);
        distribution.put("pass", pass);
        distribution.put("fail", fail);
        distribution.put("total", grades.size());
        return distribution;
    }

    public List<Map<String, Object>> getMajorStats(String semester) {
        return gradeDao.getMajorStats(semester);
    }

    public List<Grade> getGradesByCourseId(int courseId) {
        return gradeDao.findByCourseId(courseId);
    }
}
