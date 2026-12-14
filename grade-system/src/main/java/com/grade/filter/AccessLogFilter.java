package com.grade.filter;

import com.grade.dao.AccessLogDao;
import org.apache.commons.codec.digest.DigestUtils;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.HandlerMapping;

import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.UUID;
import java.util.concurrent.TimeUnit;

@Component
public class AccessLogFilter extends OncePerRequestFilter {
    public static final String RESULT = AccessLogFilter.class.getName() + ".result";
    private static final String SESSION_REF = AccessLogFilter.class.getName() + ".session";
    private final AccessLogDao logs;
    // 每次应用启动生成新的随机前缀，来源标识仅在本次运行期间可关联。
    private final String salt = UUID.randomUUID().toString();

    public AccessLogFilter(AccessLogDao logs) {
        this.logs = logs;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return request.getServletPath().startsWith("/static/");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        Timestamp started = new Timestamp(System.currentTimeMillis());
        long startNanos = System.nanoTime();
        String role = "anonymous";
        String sessionRef = null;
        try {
            HttpSession before = request.getSession(false);
            role = roleOf(before);
            sessionRef = referenceOf(before);
        } catch (IllegalStateException expired) {
            // 另一请求可能已注销该会话，继续交给登录过滤器处理。
        }
        boolean completed = false;
        try {
            chain.doFilter(request, response);
            completed = true;
        } finally {
            long elapsed = TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - startNanos);
            try {
                HttpSession after = request.getSession(false);
                if (after != null) {
                    role = roleOf(after);
                    sessionRef = referenceOf(after);
                }
                int status = !completed && !response.isCommitted() ? 500 : response.getStatus();
                String source = DigestUtils.sha256Hex(salt + request.getRemoteAddr()).substring(0, 32);
                logs.record(started, source, sessionRef, role, request.getMethod(),
                        request.getProtocol(), routeOf(request), status, elapsed,
                        resultOf(request, status, completed));
            } catch (RuntimeException failure) {
                // 不能把含有 SQL 参数的异常文本写入容器日志。
                logger.warn("访问日志写入失败 " + failure.getClass().getSimpleName());
            }
        }
    }

    private static String roleOf(HttpSession session) {
        if (session == null) return "anonymous";
        Object role = session.getAttribute("ROLE");
        return role == null ? "anonymous" : role.toString();
    }

    private static String referenceOf(HttpSession session) {
        if (session == null) return null;
        synchronized (session) {
            String ref = (String) session.getAttribute(SESSION_REF);
            if (ref == null) {
                ref = UUID.randomUUID().toString();
                session.setAttribute(SESSION_REF, ref);
            }
            return ref;
        }
    }

    private static String routeOf(HttpServletRequest request) {
        // 仅记录控制器的映射模板，避免原始 URL 中携带学号、参数或会话标识。
        Object pattern = request.getAttribute(HandlerMapping.BEST_MATCHING_PATTERN_ATTRIBUTE);
        if (pattern != null) return pattern.toString();
        String path = request.getServletPath();
        for (String group : new String[]{"/student/", "/teacher/", "/admin/", "/stats/"}) {
            if (path.startsWith(group)) return group + "*";
        }
        return "/".equals(path) || "/index.jsp".equals(path) ? "/" : "(unmapped)";
    }

    private static String resultOf(HttpServletRequest request, int status, boolean completed) {
        if (!completed || status >= 500) return "SERVER_ERROR";
        if (status == 403) return "DENIED";
        if (status >= 400) return "REQUEST_ERROR";
        Object businessResult = request.getAttribute(RESULT);
        if (businessResult != null) return businessResult.toString();
        return status >= 300 ? "REDIRECT" : "HTTP_OK";
    }
}
