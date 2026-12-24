package com.anonym.backend.moderation;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.message.Message;
import com.anonym.backend.message.MessageRepository;
import com.anonym.backend.message.Report;
import com.anonym.backend.message.ReportRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

/**
 * Service métier pour la modération des signalements de messages.
 */
@Service
@Transactional
public class ModerationService {

    private static final Set<String> MODERABLE_STATUSES = Set.of("REVIEWED", "RESOLVED", "DISMISSED");

    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final ReportRepository reportRepository;

    public ModerationService(MessageRepository messageRepository,
                             UserRepository userRepository,
                             ReportRepository reportRepository) {
        this.messageRepository = messageRepository;
        this.userRepository = userRepository;
        this.reportRepository = reportRepository;
    }

    /**
     * Crée un signalement pour un message.
     */
    public ModerationDTOs.MessageReportResponse reportMessage(UUID messageId, UUID reporterId, String reason) {
        Message message = messageRepository.findById(messageId)
            .orElseThrow(() -> new BusinessException("Message introuvable", HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"));

        User reporter = null;
        if (reporterId != null) {
            reporter = userRepository.findById(reporterId).orElse(null);
        }

        String cleanReason = (reason == null || reason.isBlank()) ? "Signalement sans motif" : reason.trim();
        if (cleanReason.length() > 1000) {
            cleanReason = cleanReason.substring(0, 1000);
        }

        Report report = new Report();
        report.setMessageId(messageId);
        report.setTargetId(messageId);
        report.setReporter(reporter);
        report.setReason(cleanReason);
        report.setStatus("PENDING");
        report.setTargetType("message");

        report = reportRepository.save(report);

        message.setIsReported(true);
        messageRepository.save(message);

        return toResponse(report);
    }

    /**
     * Liste les signalements, filtrée par statut si fourni (pagination en base).
     */
    public Page<ModerationDTOs.MessageReportResponse> getReports(Pageable pageable, String status) {
        Page<Report> reports = (status == null || status.isBlank())
            ? reportRepository.findAll(pageable)
            : reportRepository.findByStatus(status.trim().toUpperCase(), pageable);
        return reports.map(this::toResponse);
    }

    /**
     * Applique une action de modération sur un signalement.
     */
    public void moderateReport(UUID reportId, String newStatus, UUID moderatorId) {
        if (newStatus == null || !MODERABLE_STATUSES.contains(newStatus)) {
            throw new BusinessException("Statut invalide", HttpStatus.BAD_REQUEST, "INVALID_STATUS");
        }

        Report report = reportRepository.findById(reportId)
            .orElseThrow(() -> new BusinessException("Signalement introuvable", HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND"));

        report.setStatus(newStatus);
        report.setReviewedAt(Instant.now());
        report.setReviewedBy(moderatorId);
        reportRepository.save(report);
    }

    private ModerationDTOs.MessageReportResponse toResponse(Report report) {
        ModerationDTOs.MessageReportResponse dto = new ModerationDTOs.MessageReportResponse();
        dto.setId(report.getId());
        dto.setMessageId(report.getMessageId() != null ? report.getMessageId() : report.getTargetId());
        dto.setReporterId(report.getReporter() != null ? report.getReporter().getId() : null);
        dto.setReason(report.getReason());
        dto.setStatus(report.getStatus());
        dto.setCreatedAt(report.getCreatedAt());
        return dto;
    }
}
