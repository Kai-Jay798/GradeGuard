package com.grade.util;

import org.apache.commons.codec.digest.DigestUtils;

/**
 * 安全工具类
 * 使用 MD5 + 盐值 方式进行密码加密和验证
 */
public class SecurityUtil {
    private static final String SALT = java.util.Objects.requireNonNull(System.getenv("GRADEGUARD_LEGACY_SALT"));
    public static String encryptPassword(String password) {
        return DigestUtils.md5Hex(password + SALT);
    }
    public static boolean verifyPassword(String input, String encrypted) {
        return encryptPassword(input).equals(encrypted);
    }
}
