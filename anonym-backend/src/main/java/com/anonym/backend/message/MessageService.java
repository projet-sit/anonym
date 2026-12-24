package com.anonym.backend.message;

import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.notification.FcmService;
import com.anonym.backend.notification.NotificationDTOs;
import com.anonym.backend.notification.NotificationService;
import com.anonym.backend.notification.WebSocketNotificationHandler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

/**
 * Service métier pour les messages anonymes.
 */
@Service
@Transactional
public class MessageService {

    private static final Logger log = LoggerFactory.getLogger(MessageService.class);

    /** Anti-spam : nombre max de messages d'une même IP vers un même lien sur 10 minutes. */
    private static final int MAX_MESSAGES_PER_IP_PER_WINDOW = 10;
    private static final long IP_RATE_WINDOW_MINUTES = 10;

    private final AnonymousLinkRepository anonymousLinkRepository;
    private final UserRepository userRepository;
    private final MessageRepository messageRepository;
    private final ReportRepository reportRepository;
    private final NotificationService notificationService;
    private final WebSocketNotificationHandler webSocketHandler;
    private final FcmService fcmService;

    public MessageService(AnonymousLinkRepository anonymousLinkRepository,
                          UserRepository userRepository,
                          MessageRepository messageRepository,
                          ReportRepository reportRepository,
                          NotificationService notificationService,
                          WebSocketNotificationHandler webSocketHandler,
                          FcmService fcmService) {
        this.anonymousLinkRepository = anonymousLinkRepository;
        this.userRepository = userRepository;
        this.messageRepository = messageRepository;
        this.reportRepository = reportRepository;
        this.notificationService = notificationService;
        this.webSocketHandler = webSocketHandler;
        this.fcmService = fcmService;
    }

    public MessageResponse sendMessage(String publicToken, SendMessageRequest request, String senderIpHash) {
        AnonymousLink link = anonymousLinkRepository.findByPublicToken(publicToken)
            .orElseThrow(() -> new BusinessException("Lien introuvable", HttpStatus.NOT_FOUND, "LINK_NOT_FOUND"));

        if (!Boolean.TRUE.equals(link.getIsActive())) {
            throw new BusinessException("Le lien est désactivé", HttpStatus.FORBIDDEN, "LINK_INACTIVE");
        }

        String content = request.getContent() == null ? "" : request.getContent().trim();
        if (content.isEmpty()) {
            throw new BusinessException("Le message ne peut pas être vide", HttpStatus.BAD_REQUEST, "EMPTY_MESSAGE");
        }

        Instant now = Instant.now();

        // Anti-spam 1 : limitation par IP (hashée) et par lien
        if (senderIpHash != null && !"unknown".equals(senderIpHash)) {
            Instant windowStart = now.minus(IP_RATE_WINDOW_MINUTES, ChronoUnit.MINUTES);
            long sentFromIp = messageRepository.countByAnonymousLinkIdAndSenderIpHashAndCreatedAtAfter(
                link.getId(), senderIpHash, windowStart);
            if (sentFromIp >= MAX_MESSAGES_PER_IP_PER_WINDOW) {
                throw new BusinessException(
                    "Trop de messages envoyés. Veuillez réessayer dans quelques minutes.",
                    HttpStatus.TOO_MANY_REQUESTS, "RATE_LIMITED");
            }
        }

        // Anti-spam 2 : quota quotidien configuré sur le lien
        int maxPerDay = link.getMaxMessagesPerDay() == null ? 100 : link.getMaxMessagesPerDay();
        long sentToday = messageRepository.countByAnonymousLinkIdAndCreatedAtAfter(
            link.getId(), now.minus(24, ChronoUnit.HOURS));
        if (sentToday >= maxPerDay) {
            throw new BusinessException(
                "Ce lien a atteint sa limite de messages pour aujourd'hui.",
                HttpStatus.TOO_MANY_REQUESTS, "DAILY_LIMIT_REACHED");
        }

        String signature = request.getSenderSignature() == null ? null : request.getSenderSignature().trim();
        if (signature != null && signature.isEmpty()) {
            signature = null;
        }

        Message message = new Message();
        message.setAnonymousLink(link);
        message.setContent(content);
        message.setSenderSignature(signature);
        message.setSenderIpHash(senderIpHash);
        message.setIsRead(false);
        message.setIsReported(false);

        message = messageRepository.save(message);

        // Notification du destinataire (temps réel + historique + push si configuré)
        try {
            User recipient = link.getUser();
            NotificationDTOs.NotificationResponse notification = notificationService.createNotification(
                recipient.getId(),
                "Nouveau message anonyme",
                "Vous avez reçu un nouveau message anonyme.",
                "MESSAGE",
                "{\"messageId\":\"" + message.getId() + "\"}");
            webSocketHandler.pushToUser(recipient.getUsername(), notification);
            fcmService.sendNotification(recipient.getUsername(), notification.getTitle(), notification.getBody());
        } catch (Exception e) {
            log.warn("Notification non envoyée pour le message {} : {}", message.getId(), e.getMessage());
        }

        return toResponse(message);
    }

    public MessagePageResponse getMessagesForLink(UUID userId, Pageable pageable, Boolean unreadOnly, Boolean readOnly) {
        // Le lien peut être désactivé : la boîte de réception reste consultable.
        AnonymousLink link = anonymousLinkRepository.findByUserId(userId)
            .orElseThrow(() -> new BusinessException("Lien introuvable", HttpStatus.NOT_FOUND, "LINK_NOT_FOUND"));

        Page<Message> page;
        if (Boolean.TRUE.equals(unreadOnly) && !Boolean.TRUE.equals(readOnly)) {
            page = messageRepository.findByAnonymousLinkIdAndIsReadFalseAndDeletedAtIsNullOrderByCreatedAtDesc(
                link.getId(), pageable);
        } else if (Boolean.TRUE.equals(readOnly) && !Boolean.TRUE.equals(unreadOnly)) {
            page = messageRepository.findByAnonymousLinkIdAndIsReadTrueAndDeletedAtIsNullOrderByCreatedAtDesc(
                link.getId(), pageable);
        } else {
            page = messageRepository.findByAnonymousLinkIdAndDeletedAtIsNullOrderByCreatedAtDesc(
                link.getId(), pageable);
        }

        return new MessagePageResponse(
            page.getContent().stream().map(this::toResponse).toList(),
            page.getTotalPages(),
            page.getTotalElements(),
            page.getNumber());
    }

    public void markAsRead(UUID messageId, UUID userId) {
        Message message = messageRepository.findById(messageId)
            .orElseThrow(() -> new BusinessException("Message introuvable", HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"));

        if (!message.getAnonymousLink().getUser().getId().equals(userId)) {
            throw new BusinessException("Accès non autorisé", HttpStatus.FORBIDDEN, "UNAUTHORIZED");
        }

        messageRepository.markAsRead(messageId);
    }

    public void deleteMessage(UUID messageId, UUID userId) {
        Message message = messageRepository.findById(messageId)
            .orElseThrow(() -> new BusinessException("Message introuvable", HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"));

        if (!message.getAnonymousLink().getUser().getId().equals(userId)) {
            throw new BusinessException("Accès non autorisé", HttpStatus.FORBIDDEN, "UNAUTHORIZED");
        }

        message.setDeletedAt(Instant.now());
        messageRepository.save(message);
    }

    public void reportMessage(UUID messageId, UUID reporterId, String reason) {
        Message message = messageRepository.findById(messageId)
            .orElseThrow(() -> new BusinessException("Message introuvable", HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"));

        User reporter = reporterId == null ? null : userRepository.findById(reporterId).orElse(null);
        String cleanReason = (reason == null || reason.isBlank()) ? "Signalement sans motif" : reason.trim();
        if (cleanReason.length() > 1000) {
            cleanReason = cleanReason.substring(0, 1000);
        }

        Report report = new Report();
        report.setMessageId(messageId);
        report.setTargetId(messageId);
        report.setTargetType("message");
        report.setReporter(reporter);
        report.setReason(cleanReason);
        report.setStatus("PENDING");
        reportRepository.save(report);

        message.setIsReported(true);
        messageRepository.save(message);
    }

    public Message getMessage(UUID messageId) {
        return messageRepository.findById(messageId)
            .orElseThrow(() -> new BusinessException("Message introuvable", HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"));
    }

    /**
     * Retourne un message uniquement s'il appartient au propriétaire du lien.
     * Le chargement du lien et de l'utilisateur se fait dans la transaction du service.
     */
    @Transactional(readOnly = true)
    public MessageResponse getMessageForUser(UUID messageId, UUID userId) {
        Message message = getMessage(messageId);
        if (!message.getAnonymousLink().getUser().getId().equals(userId)) {
            throw new BusinessException("Accès non autorisé", HttpStatus.FORBIDDEN, "UNAUTHORIZED");
        }
        return toResponse(message);
    }

    private MessageResponse toResponse(Message message) {
        return new MessageResponse(
            message.getId(),
            message.getContent(),
            message.getSenderSignature(),
            message.getIsRead(),
            message.getCreatedAt(),
            message.getReadAt()
        );
    }
}
