package com.grade.util;

import org.apache.commons.codec.digest.DigestUtils;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

public class SecurityUtil {
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final int ITERATIONS = 600_000;
    private static final String PREFIX = "pbkdf2-sha256$" + ITERATIONS + "$";

    public static String encryptPassword(String password) {
        if (password == null || password.trim().isEmpty()) {
            throw new IllegalArgumentException("密码不能为空");
        }
        byte[] salt = new byte[16];
        RANDOM.nextBytes(salt);
        Base64.Encoder encoder = Base64.getEncoder().withoutPadding();
        return PREFIX + encoder.encodeToString(salt) + "$" + encoder.encodeToString(derive(password, salt));
    }

    public static boolean verifyPassword(String input, String encrypted) {
        if (input == null || encrypted == null) return false;
        if (encrypted.startsWith(PREFIX)) {
            String[] parts = encrypted.substring(PREFIX.length()).split("\\$", -1);
            if (parts.length != 2) return false;
            try {
                byte[] salt = Base64.getDecoder().decode(parts[0]);
                byte[] expected = Base64.getDecoder().decode(parts[1]);
                return salt.length == 16 && expected.length == 32
                        && MessageDigest.isEqual(expected, derive(input, salt));
            } catch (IllegalArgumentException invalidEncoding) {
                return false;
            }
        }

        // 建库脚本只为随机生成的 128 位演示凭据使用 seed$ 格式。
        if (encrypted.startsWith("seed$")) {
            return input.matches("[0-9A-F]{32}") && matches(encrypted, "seed$" + DigestUtils.sha256Hex(input));
        }

        // 旧数据库的固定盐仅从本机加载，新增和重置密码都使用独立随机盐。
        String legacySalt = System.getenv("GRADEGUARD_LEGACY_SALT");
        return legacySalt != null && !legacySalt.isEmpty() && encrypted.length() == 32
                && matches(encrypted, DigestUtils.md5Hex(input + legacySalt));
    }

    private static boolean matches(String expected, String actual) {
        return MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), actual.getBytes(StandardCharsets.UTF_8));
    }

    private static byte[] derive(String password, byte[] salt) {
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, ITERATIONS, 256);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("无法计算密码摘要", e);
        } finally {
            spec.clearPassword();
        }
    }
}
