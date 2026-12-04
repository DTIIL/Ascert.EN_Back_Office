package com.ascerten.backofficeapplication.dto;

public class DashboardAttentionItem {

    private final String href;
    private final String tone;
    private final String title;
    private final String detail;
    private final String chip;

    public DashboardAttentionItem(
            String href,
            String tone,
            String title,
            String detail,
            String chip) {

        this.href = href;
        this.tone = tone;
        this.title = title;
        this.detail = detail;
        this.chip = chip;
    }

    public String getHref() {
        return href;
    }

    public String getTone() {
        return tone;
    }

    public String getTitle() {
        return title;
    }

    public String getDetail() {
        return detail;
    }

    public String getChip() {
        return chip;
    }
}
