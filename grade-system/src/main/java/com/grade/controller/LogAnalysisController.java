package com.grade.controller;

import com.grade.model.AccessLogQuery;
import com.grade.model.AnalysisPreview;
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
                confirm(session, model, new AnalysisPreview(AdminController.checkAdminRole(session), batch));
            }
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("analysisError", invalid.getMessage());
        }
        return VIEW;
    }

    @PostMapping
    public String submit(@RequestParam(value = "confirmation", defaultValue = "") String token,
                         @RequestParam(value = "question", required = false) String question,
                         HttpSession session, HttpServletResponse response, Model model,
                         RedirectAttributes redirect) {
        AnalysisPreview preview;
        synchronized (session) {
            preview = pending(session).remove(token);
        }
        if (preview == null || preview.isExpired() || preview.adminId != AdminController.checkAdminRole(session)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            model.addAttribute("analysisError", "确认已过期或已提交，请从分析记录重新打开结果，或重新选择日志。");
            return VIEW;
        }
        try {
            String id = analysis.analyze(preview, question);
            if (preview.rootId != null) {
                redirect.addAttribute("id", preview.rootId);
                return "redirect:/admin/access-logs/analysis/history/{id}#turn-" + preview.turnNo;
            }
            redirect.addAttribute("id", id);
            return "redirect:/admin/access-logs/analysis/history/{id}";
        } catch (IllegalArgumentException | IllegalStateException error) {
            response.setStatus(error instanceof IllegalArgumentException ? HttpServletResponse.SC_BAD_REQUEST : 429);
            if (preview.rootId != null) {
                model.addAttribute("questionError", error.getMessage());
                return result(preview.rootId, session, response, model);
            }
            model.addAttribute("analysisError", error.getMessage());
        }
        return VIEW;
    }

    private void confirm(HttpSession session, Model model, AnalysisPreview preview) {
        String token = UUID.randomUUID().toString();
        synchronized (session) {
            Map<String, AnalysisPreview> requests = pending(session);
            requests.values().removeIf(AnalysisPreview::isExpired);
            if (requests.size() >= 8) requests.remove(requests.keySet().iterator().next());
            requests.put(token, preview);
        }
        model.addAttribute("confirmation", token);
    }

    // 每个确认码只对应服务端预览过的一批日志，允许同时打开多个预览页。
    @SuppressWarnings("unchecked")
    private Map<String, AnalysisPreview> pending(HttpSession session) {
        if (session.getAttribute(PENDING) == null) {
            session.setAttribute(PENDING, new LinkedHashMap<>());
        }
        return (Map<String, AnalysisPreview>) session.getAttribute(PENDING);
    }

    @GetMapping("/history")
    public String history(Model model) {
        model.addAttribute("records", analysis.recent());
        return "admin/access_log_analysis_history";
    }

    @GetMapping("/history/{id}")
    public String result(@PathVariable("id") String id, HttpSession session, HttpServletResponse response, Model model) {
        Map<String, Object> record = analysis.find(id);
        if (record == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("analysisError", "未找到分析记录，记录可能已超过 30 天保留期。");
        } else {
            model.addAttribute("record", record);
            if (record.get("report") != null) {
                if (!analysis.isConfigured()) {
                    model.addAttribute("questionNotice", "本机尚未配置 DeepSeek API Key。");
                } else {
                    try {
                        AnalysisPreview preview = analysis.followUp(AdminController.checkAdminRole(session), record);
                        model.addAttribute("questionLogs", preview.logsJson);
                        model.addAttribute("previous", preview.previous);
                        confirm(session, model, preview);
                    } catch (IllegalArgumentException unavailable) {
                        model.addAttribute("questionNotice", unavailable.getMessage());
                    }
                }
            }
        }
        return VIEW;
    }
}
