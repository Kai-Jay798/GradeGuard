package com.grade.controller;

import com.grade.model.AccessLogQuery;
import com.grade.service.LogAnalysisService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Controller
@RequestMapping("/admin/access-logs/analysis")
public class LogAnalysisController {
    private static final String PENDING = LogAnalysisController.class.getName() + ".pending";
    private static final String VIEW = "admin/access_log_analysis";
    private final LogAnalysisService analysis;

    public LogAnalysisController(LogAnalysisService analysis) {
        this.analysis = analysis;
    }

    @ModelAttribute
    public void protect(HttpSession session, HttpServletResponse response) {
        AdminController.checkAdminRole(session);
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Referrer-Policy", "no-referrer");
    }

    @GetMapping
    public String preview(@RequestParam(value = "id", required = false) String[] ids,
                          @RequestParam Map<String, String> params, HttpSession session,
                          HttpServletResponse response, Model model) {
        try {
            AccessLogQuery query = new AccessLogQuery(params);
            model.addAttribute("listParams", query.listParameters(query.page, query.snapshot));
            List<Map<String, Object>> batch = analysis.preview(ids);
            model.addAttribute("batch", batch);
            if (analysis.isConfigured()) {
                String token = UUID.randomUUID().toString();
                synchronized (session) {
                    Map<String, List<Map<String, Object>>> requests = pending(session);
                    if (requests.size() >= 8) requests.remove(requests.keySet().iterator().next());
                    requests.put(token, batch);
                }
                model.addAttribute("confirmation", token);
            }
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("analysisError", invalid.getMessage());
        }
        return VIEW;
    }

    @PostMapping
    public String submit(@RequestParam(value = "confirmation", defaultValue = "") String token,
                         HttpSession session, HttpServletResponse response, Model model,
                         RedirectAttributes redirect) {
        List<Map<String, Object>> batch;
        synchronized (session) {
            batch = pending(session).remove(token);
        }
        if (batch == null) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            model.addAttribute("analysisError", "确认已失效或已提交，请查看分析记录或重新选择日志。");
            return VIEW;
        }
        try {
            String id = analysis.analyze(AdminController.checkAdminRole(session), batch);
            redirect.addAttribute("id", id);
            return "redirect:/admin/access-logs/analysis/history/{id}";
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("analysisError", invalid.getMessage());
        } catch (IllegalStateException limit) {
            response.setStatus(429);
            model.addAttribute("analysisError", limit.getMessage());
        }
        return VIEW;
    }

    // 每个确认码只对应服务端预览过的一批日志，允许同时打开多个预览页。
    @SuppressWarnings("unchecked")
    private Map<String, List<Map<String, Object>>> pending(HttpSession session) {
        if (session.getAttribute(PENDING) == null) {
            session.setAttribute(PENDING, new LinkedHashMap<>());
        }
        return (Map<String, List<Map<String, Object>>>) session.getAttribute(PENDING);
    }

    @GetMapping("/history")
    public String history(Model model) {
        model.addAttribute("records", analysis.recent());
        return "admin/access_log_analysis_history";
    }

    @GetMapping("/history/{id}")
    public String result(@PathVariable("id") String id, HttpServletResponse response, Model model) {
        Map<String, Object> record = analysis.find(id);
        if (record == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("analysisError", "未找到分析记录，记录可能已超过 30 天保留期。");
        } else {
            model.addAttribute("record", record);
        }
        return VIEW;
    }
}
