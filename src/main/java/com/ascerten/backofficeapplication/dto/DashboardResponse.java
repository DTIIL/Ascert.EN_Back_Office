package com.ascerten.backofficeapplication.dto;

import java.util.List;

public class DashboardResponse {

    private final long downloadSucceeded;
    private final long downloadFailed;
    private final long signed;
    private final long signingFailed;
    private final int successRate;

    private final long qdsdTotal;
    private final long paired;
    private final long notPaired;
    private final long waitingForDsc;
    private final long downloadFailedStatus;
    private final long ready;
    private final long suspended;

    private final int readyPercent;
    private final int waitingPercent;
    private final int downloadFailedPercent;
    private final int notPairedPercent;
    private final int suspendedPercent;

    private final List<String> weekLabels;
    private final List<Long> downloadSucceededByWeek;
    private final List<Long> downloadFailedByWeek;
    private final List<Long> signedByWeek;
    private final List<Long> signingFailedByWeek;

    private final List<DashboardAttentionItem> attention;

    private final String salutation;
    private final String rangeSentence;
    private final String rangeButtonLabel;
    private final String fromIso;
    private final String toIso;

    public DashboardResponse(
            long downloadSucceeded,
            long downloadFailed,
            long signed,
            long signingFailed,
            int successRate,
            long qdsdTotal,
            long paired,
            long notPaired,
            long waitingForDsc,
            long downloadFailedStatus,
            long ready,
            long suspended,
            int readyPercent,
            int waitingPercent,
            int downloadFailedPercent,
            int notPairedPercent,
            int suspendedPercent,
            List<String> weekLabels,
            List<Long> downloadSucceededByWeek,
            List<Long> downloadFailedByWeek,
            List<Long> signedByWeek,
            List<Long> signingFailedByWeek,
            List<DashboardAttentionItem> attention,
            String salutation,
            String rangeSentence,
            String rangeButtonLabel,
            String fromIso,
            String toIso) {

        this.downloadSucceeded = downloadSucceeded;
        this.downloadFailed = downloadFailed;
        this.signed = signed;
        this.signingFailed = signingFailed;
        this.successRate = successRate;
        this.qdsdTotal = qdsdTotal;
        this.paired = paired;
        this.notPaired = notPaired;
        this.waitingForDsc = waitingForDsc;
        this.downloadFailedStatus = downloadFailedStatus;
        this.ready = ready;
        this.suspended = suspended;
        this.readyPercent = readyPercent;
        this.waitingPercent = waitingPercent;
        this.downloadFailedPercent = downloadFailedPercent;
        this.notPairedPercent = notPairedPercent;
        this.suspendedPercent = suspendedPercent;
        this.weekLabels = weekLabels;
        this.downloadSucceededByWeek = downloadSucceededByWeek;
        this.downloadFailedByWeek = downloadFailedByWeek;
        this.signedByWeek = signedByWeek;
        this.signingFailedByWeek = signingFailedByWeek;
        this.attention = attention;
        this.salutation = salutation;
        this.rangeSentence = rangeSentence;
        this.rangeButtonLabel = rangeButtonLabel;
        this.fromIso = fromIso;
        this.toIso = toIso;
    }

    public long getDownloadSucceeded() {
        return downloadSucceeded;
    }

    public long getDownloadFailed() {
        return downloadFailed;
    }

    public long getDownloadTotal() {
        return downloadSucceeded + downloadFailed;
    }

    public long getSigned() {
        return signed;
    }

    public long getSigningFailed() {
        return signingFailed;
    }

    public long getSigningTotal() {
        return signed + signingFailed;
    }

    public long getFailureTotal() {
        return downloadFailed + signingFailed;
    }

    public long getOperationsSucceeded() {
        return downloadSucceeded + signed;
    }

    public long getOperationsTotal() {
        return getOperationsSucceeded() + getFailureTotal();
    }

    public int getSuccessRate() {
        return successRate;
    }

    public long getQdsdTotal() {
        return qdsdTotal;
    }

    public long getPaired() {
        return paired;
    }

    public long getNotPaired() {
        return notPaired;
    }

    public long getWaitingForDsc() {
        return waitingForDsc;
    }

    public long getDownloadFailedStatus() {
        return downloadFailedStatus;
    }

    public long getReady() {
        return ready;
    }

    public long getSuspended() {
        return suspended;
    }

    public int getReadyPercent() {
        return readyPercent;
    }

    public int getWaitingPercent() {
        return waitingPercent;
    }

    public int getDownloadFailedPercent() {
        return downloadFailedPercent;
    }

    public int getNotPairedPercent() {
        return notPairedPercent;
    }

    public int getSuspendedPercent() {
        return suspendedPercent;
    }

    public List<String> getWeekLabels() {
        return weekLabels;
    }

    public List<Long> getDownloadSucceededByWeek() {
        return downloadSucceededByWeek;
    }

    public List<Long> getDownloadFailedByWeek() {
        return downloadFailedByWeek;
    }

    public List<Long> getSignedByWeek() {
        return signedByWeek;
    }

    public List<Long> getSigningFailedByWeek() {
        return signingFailedByWeek;
    }

    public List<DashboardAttentionItem> getAttention() {
        return attention;
    }

    public String getSalutation() {
        return salutation;
    }

    public String getRangeSentence() {
        return rangeSentence;
    }

    public String getRangeButtonLabel() {
        return rangeButtonLabel;
    }

    public String getFromIso() {
        return fromIso;
    }

    public String getToIso() {
        return toIso;
    }
}
