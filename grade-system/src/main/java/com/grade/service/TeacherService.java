package com.grade.service;

import com.grade.dao.AccountArchiveDao;
import com.grade.dao.CourseDao;
import com.grade.dao.TeacherDao;
import com.grade.model.Course;
import com.grade.model.Teacher;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 教师业务逻辑层
 * 负责教师登录认证、课程管理和密码修改
 */
@Service
public class TeacherService {

    @Autowired
    private TeacherDao teacherDao;

    @Autowired
    private AccountArchiveDao archive;

    @Autowired
    private CourseDao courseDao;

    public Teacher login(String username, String password) {
        Teacher teacher = teacherDao.findByUsername(username);
        if (teacher != null && SecurityUtil.verifyPassword(password, teacher.getPassword())) {
            return teacher;
        }
        return null;
    }

    public Teacher getTeacherById(int id) {
        return teacherDao.findById(id);
    }

    public List<Course> getMyCourses(int teacherId) {
        return courseDao.findByTeacherId(teacherId);
    }

    public List<Teacher> getAllTeachers() {
        return teacherDao.findAll();
    }

    public boolean changePassword(int teacherId, String oldPwd, String newPwd) {
        Teacher teacher = teacherDao.findById(teacherId);
        if (teacher == null || !SecurityUtil.verifyPassword(oldPwd, teacher.getPassword())) {
            return false;
        }
        return archive.withActor("teacher", teacherId,
                () -> teacherDao.updatePassword(teacherId, newPwd)) > 0;
    }

    public int saveTeacher(Teacher teacher) {
        return teacherDao.save(teacher);
    }

    public int updateTeacher(Teacher teacher) {
        return teacherDao.update(teacher);
    }

    public int updatePhone(int teacherId, String phone) {
        return teacherDao.updatePhone(teacherId, phone);
    }

    public int deleteTeacher(int teacherId) {
        return teacherDao.delete(teacherId);
    }
}
