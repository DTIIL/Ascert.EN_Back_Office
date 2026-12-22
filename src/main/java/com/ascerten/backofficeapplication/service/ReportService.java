
package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.dto.MaskedReportRow;
import com.ascerten.backofficeapplication.dto.QdsdReportProjection;
import com.ascerten.backofficeapplication.dto.ReportRowProjection;
import com.ascerten.backofficeapplication.repository.QdsdDetailsRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ReportService {

    private final QdsdDetailsRepository qdsdDetailsRepository;
    private final UserRepository userRepository;

    public ReportService(
            QdsdDetailsRepository qdsdDetailsRepository,
            UserRepository userRepository) {
        this.qdsdDetailsRepository = qdsdDetailsRepository;
        this.userRepository = userRepository;
    }

    public List<QdsdReportProjection> getQdsdReport() {
        return qdsdDetailsRepository.findQdsdReport();
    }

    public List<ReportRowProjection> getQdsdUsageReport() {
        return maskRows(qdsdDetailsRepository.findQdsdUsageReport());
    }

    public List<ReportRowProjection> getDeviceReport() {
        return maskRows(qdsdDetailsRepository.findDeviceReport());
    }

    public List<ReportRowProjection> getFailureReport() {
        return maskRows(qdsdDetailsRepository.findFailureReport());
    }

    public List<ReportRowProjection> getDscDownloadReport() {
        return maskRows(qdsdDetailsRepository.findDscDownloadReport());
    }

    public List<ReportRowProjection> getSigningReport() {
        return maskRows(qdsdDetailsRepository.findSigningReport());
    }

    public List<ReportRowProjection> getUserReport() {
        // Back Office user names stay visible. Emails are masked on the report page.
        return userRepository.findUserReport();
    }

    public List<ReportRowProjection> getAuditReport() {
        return maskRows(qdsdDetailsRepository.findAuditReport());
    }

    public List<ReportRowProjection> getFileDownloadReport() {
        return maskRows(qdsdDetailsRepository.findFileDownloadReport());
    }

    private static List<ReportRowProjection> maskRows(List<ReportRowProjection> rows) {
        return rows.stream()
                .map(MaskedReportRow::from)
                .map(ReportRowProjection.class::cast)
                .toList();
    }
}
