package com.grade.model;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.codec.digest.DigestUtils;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/** 一次确认对应的服务端快照。浏览器只提交确认码和本轮问题。 */
public final class AnalysisPreview {
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final int CONTEXT_TURNS = 3;

    public final int adminId;
    public final List<Long> ids;
    public final String logsJson;
    public final String batchHash;
    public final String rootId;
    public final Integer turnNo;
    public final String initialReport;
    public final EvaluationCase sample;
    public final List<Map<String, Object>> previous = new ArrayList<>();
    private final Instant expiresAt = Instant.now().plusSeconds(900);

    public AnalysisPreview(int adminId, List<Map<String, Object>> batch) {
        this(adminId, batch, null, Collections.emptyList());
    }

    public AnalysisPreview(int adminId, EvaluationCase sample) {
        this(adminId, sample.getLogs(), null, Collections.emptyList(), sample);
    }

    public AnalysisPreview(int adminId, List<Map<String, Object>> batch,
                           Map<String, Object> root, List<Map<String, Object>> turns) {
        this(adminId, batch, root, turns, null);
    }

    private AnalysisPreview(int adminId, List<Map<String, Object>> batch, Map<String, Object> root,
                            List<Map<String, Object>> turns, EvaluationCase sample) {
        this.adminId = adminId;
        this.sample = sample;
        ids = batch.stream().map(row -> (Long) row.get("id")).collect(Collectors.toList());
        logsJson = JSON.valueToTree(batch).toString();
        batchHash = DigestUtils.sha256Hex(logsJson);
        rootId = root == null ? null : (String) root.get("analysis_id");
        initialReport = root == null ? null : (String) root.get("report_json");
        turnNo = root == null ? null : turns.size() + 1;
        for (int i = turns.size() - 1; i >= 0 && previous.size() < CONTEXT_TURNS; i--) {
            Map<String, Object> turn = turns.get(i);
            if (turn.get("report") != null) previous.add(0, turn);
        }
    }

    public boolean isExpired() {
        return !Instant.now().isBefore(expiresAt);
    }
}
