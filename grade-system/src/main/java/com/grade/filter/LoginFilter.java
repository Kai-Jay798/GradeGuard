package com.grade.filter;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * 登录认证过滤器
 * 拦截所有请求，校验用户登录状态和角色权限
 * - 放行静态资源、登录页、注销等公开路径
 * - 保护 /student/* /teacher/* /admin/* 路径，校验对应角色权限
 */
public class LoginFilter implements Filter {

    private static final Set<String> ALLOWED_PATHS = new HashSet<>(Arrays.asList(
            "/", "/login", "/logout", "/static"
    ));

    private static final String[] PROTECTED_PREFIXES = {"/student/", "/teacher/", "/admin/", "/stats/"};

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path = req.getRequestURI().substring(req.getContextPath().length());

        if (!path.startsWith("/static/")) {
            resp.setHeader("Cache-Control", "no-store");
        }

        // Allow static resources and public paths
        for (String allowed : ALLOWED_PATHS) {
            if (path.equals(allowed) || path.startsWith(allowed + "/")) {
                chain.doFilter(request, response);
                return;
            }
        }

        // Allow JSP files and resources under WEB-INF
        if (path.endsWith(".jsp") || path.endsWith(".css") || path.endsWith(".js") ||
            path.endsWith(".png") || path.endsWith(".jpg") || path.endsWith(".ico") ||
            path.endsWith(".woff") || path.endsWith(".ttf")) {
            chain.doFilter(request, response);
            return;
        }

        // Check if path is protected
        boolean isProtected = false;
        for (String prefix : PROTECTED_PREFIXES) {
            if (path.startsWith(prefix)) {
                isProtected = true;
                break;
            }
        }

        if (!isProtected) {
            chain.doFilter(request, response);
            return;
        }

        // Protected area - check session
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("LOGIN_USER") == null) {
            req.setAttribute(AccessLogFilter.RESULT, "LOGIN_REQUIRED");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Check role-based access
        String role = (String) session.getAttribute("ROLE");
        String requiredRole = null;
        if (path.startsWith("/student/")) {
            requiredRole = "student";
        } else if (path.startsWith("/teacher/")) {
            requiredRole = "teacher";
        } else if (path.startsWith("/admin/")) {
            requiredRole = "admin";
        }

        if (requiredRole != null && !requiredRole.equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
