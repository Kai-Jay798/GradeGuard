package com.grade.controller;

import com.grade.model.AccessLogQuery;
import com.grade.model.AnalysisPreview;
import com.grade.model.EvaluationCase;
import com.grade.service.AnalysisCheck;
import com.grade.service.EvaluationService;
import com.grade.service.LogAnalysisService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Controller
@RequestMapping("/admin/access-logs/analysis")
public class LogAnalysisController {
    private static final String PENDING = LogAnalysisController.class.getName() + ".pending";
    private static final String REVIEW_TOKEN = LogAnalysisController.class.getName() + ".review";
    private static final String VIEW = "admin/access_log_analysis";
    private static final String EVALUATION_REDIRECT = "redirect:/admin/access-logs/analysis/evaluation";
    private final LogAnalysisService analysis;
    private final EvaluationService evaluations;

    public LogAnalysisController(LogAnalysisService analysis, EvaluationService evaluations) {
        this.analysis = analysis;
        this.evaluations = evaluations;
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
            if (preview.sample != null) {
                redirect.addAttribute("run", id);
                return EVALUATION_REDIRECT + "#answer";
            }
            if (preview.rootId != null) {
                redirect.addAttribute("id", preview.rootId);
                return "redirect:/admin/access-logs/analysis/history/{id}#turn-" + preview.turnNo;
            }
            redirect.addAttribute("id", id);
            return "redirect:/admin/access-logs/analysis/history/{id}";
        } catch (IllegalArgumentException | IllegalStateException error) {
            response.setStatus(error instanceof IllegalArgumentException ? HttpServletResponse.SC_BAD_REQUEST : 429);
            if (preview.sample != null) {
                model.addAttribute("evaluationError", error.getMessage());
                return evaluation(preview.sample.getKey(), null, session, response, model);
            }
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

    // 预览仅在当前进程有效。避免 Tomcat 将含有预览的可序列化 Map 写入会话文件。
    private static final class PendingPreviews {
        final Map<String, AnalysisPreview> requests = new LinkedHashMap<>();
    }

    private Map<String, AnalysisPreview> pending(HttpSession session) {
        Object existing = session.getAttribute(PENDING);
        if (existing instanceof PendingPreviews) return ((PendingPreviews) existing).requests;
        PendingPreviews previews = new PendingPreviews();
        session.setAttribute(PENDING, previews);
        return previews.requests;
    }

    @GetMapping("/evaluation")
    public String evaluation(@RequestParam(value = "sample", required = false) String key,
                             @RequestParam(value = "run", required = false) String id,
                             HttpSession session, HttpServletResponse response, Model model) {
        Map<String, Map<String, Object>> latest = evaluations.latest();
        EvaluationCase sample = EvaluationCase.LOGIN_PAGE_V1;
        Map<String, Object> run;
        try {
            if (id != null) {
                run = evaluations.find(id);
                sample = EvaluationCase.valueOf((String) run.get("evaluation_case"));
            } else {
                if (key != null) sample = EvaluationCase.valueOf(key);
                run = latest.get(sample.getKey());
            }
        } catch (IllegalArgumentException invalid) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("analysisError", "找不到对应的评测样例或记录，请从 AI 评测页重新选择。");
            return VIEW;
        }

        List<AnalysisCheck> checks = AnalysisCheck.run();
        model.addAttribute("checks", checks);
        model.addAttribute("checkedAt", new Date());
        model.addAttribute("passed", checks.stream().filter(AnalysisCheck::isPassed).count());
        model.addAttribute("samples", EvaluationCase.values());
        model.addAttribute("sample", sample);
        model.addAttribute("run", run);
        model.addAttribute("latest", latest);
        model.addAttribute("stats", evaluations.summarize(latest.values()));
        if (analysis.isConfigured()) {
            confirm(session, model, new AnalysisPreview(AdminController.checkAdminRole(session), sample));
        }
        if (run != null && run.get("report") != null) {
            synchronized (session) {
                if (session.getAttribute(REVIEW_TOKEN) == null) session.setAttribute(REVIEW_TOKEN, UUID.randomUUID().toString());
                model.addAttribute("reviewToken", session.getAttribute(REVIEW_TOKEN));
            }
        }
        return "admin/access_log_evaluation";
    }

    @PostMapping("/evaluation/review")
    public String review(@RequestParam("run") String id, @RequestParam("verdict") String verdict,
                         @RequestParam(value = "previous", defaultValue = "") String previous,
                         @RequestParam(value = "reviewToken", defaultValue = "") String token,
                         HttpSession session, HttpServletResponse response, Model model, RedirectAttributes redirect) {
        if (!token.equals(session.getAttribute(REVIEW_TOKEN))) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            model.addAttribute("analysisError", "复核页面已失效，请重新打开评测记录。");
            return VIEW;
        }
        try {
            evaluations.review(id, AdminController.checkAdminRole(session), verdict, previous);
            redirect.addAttribute("run", id);
            return EVALUATION_REDIRECT + "#review";
        } catch (IllegalArgumentException | IllegalStateException error) {
            response.setStatus(error instanceof IllegalArgumentException ? 400 : 409);
            model.addAttribute("evaluationError", error.getMessage());
            return evaluation(null, id, session, response, model);
        }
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
