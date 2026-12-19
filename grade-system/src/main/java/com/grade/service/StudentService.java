package com.grade.service;

import com.grade.dao.AccountArchiveDao;
import com.grade.dao.GradeDao;
import com.grade.dao.StudentDao;
import com.grade.model.Grade;
import com.grade.model.Student;
import com.grade.util.SecurityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 学生业务逻辑层
 * 负责学生登录认证、成绩查询、个人信息管理和密码修改
 */
@Service
public class StudentService {

    @Autowired
    private StudentDao studentDao;

    @Autowired
    private AccountArchiveDao archive;

    @Autowired
    private GradeDao gradeDao;

    public Student login(String studentNo, String password) {
        Student student = studentDao.findByNo(studentNo);
        if (student != null && SecurityUtil.verifyPassword(password, student.getPassword())) {
            return student;
        }
        return null;
    }

    public List<Grade> getGrades(String studentNo) {
        return gradeDao.findByStudentNo(studentNo);
    }

    public List<Grade> getGradesBySemester(String studentNo, String semester) {
        List<Grade> allGrades = gradeDao.findByStudentNo(studentNo);
        allGrades.removeIf(g -> !semester.equals(g.getSemester()));
        return allGrades;
    }

    public boolean changePassword(String studentNo, String oldPwd, String newPwd) {
        Student student = studentDao.findByNo(studentNo);
        if (student == null || !SecurityUtil.verifyPassword(oldPwd, student.getPassword())) {
            return false;
        }
        return archive.withActor("student", student.getStudentId(),
                () -> studentDao.updatePassword(student.getStudentId(), newPwd)) > 0;
    }

    public Student getProfile(String studentNo) {
        return studentDao.findByNo(studentNo);
    }

    public int updateProfile(Student student) {
        return studentDao.updateContact(student.getStudentId(), student.getPhone(), student.getEmail());
    }

    public List<Student> getAllStudents() {
        return studentDao.findAll();
    }

    public List<Student> getStudentsByCollegeId(int collegeId) {
        return studentDao.findByCollegeId(collegeId);
    }
}
