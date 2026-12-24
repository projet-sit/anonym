package com.anonym.backend.moderation;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.message.Message;
import com.anonym.backend.message.MessageRepository;
import com.anonym.backend.message.Report;
import com.anonym.backend.message.ReportRepository;
import jakarta.validation.Valid;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

/**
 * Contrôleur REST pour la modération des signalements.
 */
@RestController
@RequestMapping("/moderation")
public class ModerationController {

    private final ModerationService moderationService;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;

    public ModerationController(ModerationService moderationService,
                                MessageRepository messageRepository,
                                UserRepository userRepository) {
        this.moderationService = moderationService;
        this.messageRepository = messageRepository;
        this.userRepository = userRepository;
    }

    @PostMapping("/messages/{messageId}/report")
    public ResponseEntity<ModerationDTOs.MessageReportResponse> report(
            @PathVariable UUID messageId,
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ModerationDTOs.ReportRequest request) {

        UUID reporterId = null;
        if (userDetails != null) {
            User reporter = userRepository.findByUsername(userDetails.getUsername())
                .orElse(null);
            if (reporter != null) {
                reporterId = reporter.getId();
            }
        }

        ModerationDTOs.MessageReportResponse response = moderationService.reportMessage(messageId, reporterId, request.getReason());
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/reports")
    public ResponseEntity<org.springframework.data.domain.Page<ModerationDTOs.MessageReportResponse>> listReports(
            Pageable pageable,
            @RequestParam(required = false) String status) {
        return ResponseEntity.ok(moderationService.getReports(pageable, status));
    }

    @PatchMapping("/reports/{reportId}/action")
    public ResponseEntity<Void> moderateReport(
            @PathVariable UUID reportId,
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ModerationDTOs.ModerationActionRequest request) {

        UUID moderatorId = null;
        if (userDetails != null) {
            moderatorId = userRepository.findByUsername(userDetails.getUsername())
                .map(User::getId)
                .orElse(null);
        }
        moderationService.moderateReport(reportId, request.getStatus(), moderatorId);
        return ResponseEntity.ok().build();
    }
}
