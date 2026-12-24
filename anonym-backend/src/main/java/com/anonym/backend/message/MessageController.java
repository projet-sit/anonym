package com.anonym.backend.message;

import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;
import java.util.UUID;

/**
 * Contrôleur REST pour les messages.
 */
@RestController
@RequestMapping("/messages")
public class MessageController {

    private final MessageService messageService;
    private final UserRepository userRepository;
    private final AnonymousLinkRepository anonymousLinkRepository;

    public MessageController(MessageService messageService,
                             UserRepository userRepository,
                             AnonymousLinkRepository anonymousLinkRepository) {
        this.messageService = messageService;
        this.userRepository = userRepository;
        this.anonymousLinkRepository = anonymousLinkRepository;
    }

    @PostMapping
    public ResponseEntity<MessageResponse> send(@Valid @RequestBody SendMessageRequest request,
                                                @AuthenticationPrincipal UserDetails userDetails,
                                                HttpServletRequest httpRequest) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));

        AnonymousLink link = anonymousLinkRepository.findByUserIdAndIsActiveTrue(user.getId())
            .orElseThrow(() -> new BusinessException("Aucun lien actif", HttpStatus.NOT_FOUND, "NO_ACTIVE_LINK"));

        MessageResponse response = messageService.sendMessage(
            link.getPublicToken(),
            request,
            hashClientIp(httpRequest)
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping
    public ResponseEntity<MessagePageResponse> list(@AuthenticationPrincipal UserDetails userDetails,
                                                    Pageable pageable,
                                                    @RequestParam(required = false) Boolean unreadOnly,
                                                    @RequestParam(required = false) Boolean readOnly) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));

        MessagePageResponse response = messageService.getMessagesForLink(user.getId(), pageable, unreadOnly, readOnly);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{id}")
    public ResponseEntity<MessageResponse> getOne(@PathVariable UUID id,
                                                  @AuthenticationPrincipal UserDetails userDetails) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));

        // Vérifie la propriété du message et charge les relations dans la transaction du service
        return ResponseEntity.ok(messageService.getMessageForUser(id, user.getId()));
    }

    @PatchMapping("/{id}/read")
    public ResponseEntity<Void> markAsRead(@PathVariable UUID id,
                                           @AuthenticationPrincipal UserDetails userDetails) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));
        messageService.markAsRead(id, user.getId());
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable UUID id,
                                       @AuthenticationPrincipal UserDetails userDetails) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));
        messageService.deleteMessage(id, user.getId());
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/report")
    public ResponseEntity<Void> report(@PathVariable UUID id,
                                       @AuthenticationPrincipal UserDetails userDetails,
                                       @RequestParam String reason) {
        User user = userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur introuvable", HttpStatus.NOT_FOUND));
        messageService.reportMessage(id, user.getId(), reason);
        return ResponseEntity.ok().build();
    }

    private String hashClientIp(HttpServletRequest request) {
        String forwarded = request.getHeader("X-Forwarded-For");
        String ip = (forwarded != null && !forwarded.isBlank())
            ? forwarded.split(",")[0].trim()
            : request.getRemoteAddr();
        try {
            return Base64.getEncoder().encodeToString(
                MessageDigest.getInstance("SHA-256").digest(ip.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            return "unknown";
        }
    }
}
