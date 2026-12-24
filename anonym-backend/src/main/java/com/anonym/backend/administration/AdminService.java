package com.anonym.backend.administration;

import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.message.MessageRepository;
import com.anonym.backend.message.ReportRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

/**
 * Administration service: user management, statistics and reports.
 */
@Service
@Transactional(readOnly = true)
public class AdminService {

    private final UserRepository userRepository;
    private final AnonymousLinkRepository anonymousLinkRepository;
    private final MessageRepository messageRepository;
    private final ReportRepository reportRepository;

    public AdminService(UserRepository userRepository,
                        AnonymousLinkRepository anonymousLinkRepository,
                        MessageRepository messageRepository,
                        ReportRepository reportRepository) {
        this.userRepository = userRepository;
        this.anonymousLinkRepository = anonymousLinkRepository;
        this.messageRepository = messageRepository;
        this.reportRepository = reportRepository;
    }

    public Page<UserDTO> getAllUsers(Pageable pageable) {
        return userRepository.findAll(pageable).map(user -> {
            UserDTO dto = new UserDTO();
            dto.setId(user.getId());
            dto.setUsername(user.getUsername());
            dto.setEmail(user.getEmail());
            dto.setAccountStatus(user.getAccountStatus() != null ? user.getAccountStatus().name() : null);
            dto.setEmailVerified(user.getEmailVerified());
            dto.setCreatedAt(user.getCreatedAt());
            return dto;
        });
    }

    @Transactional
    public void suspendUser(UUID userId) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("User not found", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));
        user.setAccountStatus(User.AccountStatus.SUSPENDED);
        userRepository.save(user);
    }

    @Transactional
    public void activateUser(UUID userId) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("User not found", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));
        user.setAccountStatus(User.AccountStatus.ACTIVE);
        userRepository.save(user);
    }

    public AdminStats getStats() {
        AdminStats stats = new AdminStats();
        stats.setTotalUsers(userRepository.count());
        stats.setTotalMessages(messageRepository.count());
        stats.setTotalReports(reportRepository.count());
        stats.setActiveLinks(anonymousLinkRepository.countByIsActiveTrue());
        return stats;
    }

    public Page<ReportDTO> getAllReports(Pageable pageable) {
        return reportRepository.findAll(pageable).map(report -> {
            ReportDTO dto = new ReportDTO();
            dto.setId(report.getId());
            dto.setReporterUsername(report.getReporter() != null ? report.getReporter().getUsername() : null);
            dto.setReason(report.getReason());
            dto.setStatus(report.getStatus());
            dto.setTargetType(report.getTargetType());
            dto.setTargetId(report.getTargetId());
            dto.setCreatedAt(report.getCreatedAt());
            return dto;
        });
    }

    @Transactional
    public void moderateReport(UUID reportId, String status, UUID moderatorId) {
        com.anonym.backend.message.Report report = reportRepository.findById(reportId)
            .orElseThrow(() -> new BusinessException("Report not found", HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND"));
        report.setStatus(status);
        reportRepository.save(report);
    }
}
