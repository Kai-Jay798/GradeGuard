package com.grade.service;

import com.grade.dao.CourseDao;
import com.grade.model.Course;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * 课程业务逻辑层
 * 负责课程CRUD操作和学期信息查询
 */
@Service
public class CourseService {

    @Autowired
    private CourseDao courseDao;

    public List<Course> getAllCourses() {
        return courseDao.findAll();
    }

    public Course getCourseById(int id) {
        return courseDao.findById(id);
    }

    public List<Course> getCoursesByTeacher(int teacherId) {
        return courseDao.findByTeacherId(teacherId);
    }

    public List<Course> getCoursesBySemester(String semester) {
        return courseDao.findBySemester(semester);
    }

    public List<Course> getCoursesByTeacherAndSemester(int teacherId, String semester) {
        return courseDao.findByTeacherAndSemester(teacherId, semester);
    }

    public List<Course> searchCourses(String keyword) {
        return courseDao.search(keyword);
    }

    public int saveCourse(Course course) {
        return courseDao.save(course);
    }

    public int updateCourse(Course course) {
        return courseDao.update(course);
    }

    public int deleteCourse(int courseId) {
        return courseDao.delete(courseId);
    }

    public Set<String> getSemesters() {
        List<Course> courses = courseDao.findAll();
        Set<String> semesters = new LinkedHashSet<>();
        for (Course c : courses) {
            semesters.add(c.getSemester());
        }
        return semesters;
    }
}
