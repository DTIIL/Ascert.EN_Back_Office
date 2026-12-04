
package com.ascerten.backofficeapplication.service;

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
        return qdsdDetailsRepository.findQdsdUsageReport();
    }

    public List<ReportRowProjection> getDeviceReport() {
        return qdsdDetailsRepository.findDeviceReport();
    }

    public List<ReportRowProjection> getFailureReport() {
        return qdsdDetailsRepository.findFailureReport();
    }

    public List<ReportRowProjection> getDscDownloadReport() {
        return qdsdDetailsRepository.findDscDownloadReport();
    }

    public List<ReportRowProjection> getSigningReport() {
        return qdsdDetailsRepository.findSigningReport();
    }

    public List<ReportRowProjection> getUserReport() {
        return userRepository.findUserReport();
    }
}
