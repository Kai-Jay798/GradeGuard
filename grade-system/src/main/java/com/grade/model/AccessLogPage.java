package com.grade.model;

import java.util.List;
import java.util.Map;

public final class AccessLogPage {
    private final List<Map<String, Object>> rows;
    private final long total;
    private final long number;
    private final long pages;
    private final long snapshot;

    public AccessLogPage(List<Map<String, Object>> rows, long total, long number, long pages, long snapshot) {
        this.rows = rows;
        this.total = total;
        this.number = number;
        this.pages = pages;
        this.snapshot = snapshot;
    }

    public List<Map<String, Object>> getRows() { return rows; }
    public long getTotal() { return total; }
    public long getNumber() { return number; }
    public long getPages() { return pages; }
    public long getSnapshot() { return snapshot; }
}
