package com.anonym.backend.publicapi;

import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.user.profile.UserProfile;
import com.anonym.backend.user.profile.UserProfileRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.message.MessageResponse;
import com.anonym.backend.message.MessageService;
import com.anonym.backend.message.SendMessageRequest;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;
import java.util.UUID;

/**
 * Contrôleur API publique (accès sans authentification).
 * Gère la page publique d'envoi de messages anonymes via un lien.
 * Aucune donnée privée du destinataire (email, etc.) n'est exposée ici.
 */
@RestController
@RequestMapping("/public")
public class PublicMessageController {

    private final AnonymousLinkRepository anonymousLinkRepository;
    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final MessageService messageService;

    @Value("${app.frontend-base-url:http://localhost:3000}")
    private String publicBaseUrl;

    public PublicMessageController(AnonymousLinkRepository anonymousLinkRepository,
                                   UserRepository userRepository,
                                   UserProfileRepository userProfileRepository,
                                   MessageService messageService) {
        this.anonymousLinkRepository = anonymousLinkRepository;
        this.userRepository = userRepository;
        this.userProfileRepository = userProfileRepository;
        this.messageService = messageService;
    }

    /**
     * Récupère les infos publiques d'un lien (pour la page d'envoi).
     */
    @GetMapping("/links/{publicToken}")
    public ResponseEntity<PublicLinkInfo> getLinkInfo(@PathVariable String publicToken) {
        AnonymousLink link = resolveLink(publicToken);

        return ResponseEntity.ok(new PublicLinkInfo(link.getUser().getUsername(), link.getIsActive()));
    }

    /**
     * Profil public utilisé par le frontend Web et les crawlers sociaux.
     * Aucun email, identifiant technique ou donnée d'expéditeur n'est renvoyé.
     */
    @GetMapping("/profiles/{username}")
    public ResponseEntity<PublicProfile> getPublicProfile(@PathVariable String username) {
        User user = userRepository.findByUsername(username)
            .orElseThrow(() -> new BusinessException("Profil introuvable", HttpStatus.NOT_FOUND, "PROFILE_NOT_FOUND"));
        AnonymousLink link = anonymousLinkRepository.findByUserId(user.getId())
            .orElseThrow(() -> new BusinessException("Lien introuvable", HttpStatus.NOT_FOUND, "LINK_NOT_FOUND"));
        UserProfile profile = userProfileRepository.findByUserId(user.getId()).orElse(null);
        return ResponseEntity.ok(new PublicProfile(
            user.getUsername(),
            profile == null ? null : profile.getDisplayName(),
            profile == null ? null : profile.getAvatarUrl(),
            profile == null ? null : profile.getBiography(),
            Boolean.TRUE.equals(link.getIsActive())
        ));
    }

    /**
     * Envoie un message anonyme (visiteur sans compte).
     * Limites : 500 caractères (DTO) + anti-spam par IP et par lien (MessageService).
     */
    @PostMapping("/messages/{publicToken}")
    public ResponseEntity<MessageSendConfirmation> sendMessage(
            @PathVariable String publicToken,
            @Valid @RequestBody SendMessageRequest request,
            HttpServletRequest httpRequest) {

        MessageResponse response = messageService.sendMessage(
            resolveLink(publicToken).getPublicToken(), request, hashClientIp(httpRequest));
        return ResponseEntity.status(HttpStatus.CREATED).body(
            new MessageSendConfirmation("Message envoyé avec succès", response.getId())
        );
    }

    /**
     * Données pour la page web publique (nom, etc.).
     */
    @GetMapping("/messages/{publicToken}/page")
    public ResponseEntity<PublicPageData> getPageData(@PathVariable String publicToken) {
        AnonymousLink link = resolveLink(publicToken);

        if (!Boolean.TRUE.equals(link.getIsActive())) {
            throw new BusinessException("Lien désactivé", HttpStatus.FORBIDDEN, "LINK_INACTIVE");
        }

        User user = link.getUser();
        String base = publicBaseUrl == null ? "" : publicBaseUrl.replaceAll("/+$", "");
        PublicPageData page = new PublicPageData(
            user.getUsername(),
            null,
            base + "/u/" + user.getUsername()
        );
        return ResponseEntity.ok(page);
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

    private AnonymousLink resolveLink(String identifier) {
        return anonymousLinkRepository.findByPublicTokenWithUser(identifier)
            .orElseGet(() -> userRepository.findByUsername(identifier)
                .flatMap(user -> anonymousLinkRepository.findByUserId(user.getId()))
                .orElseThrow(() -> new BusinessException("Lien introuvable", HttpStatus.NOT_FOUND, "LINK_NOT_FOUND")));
    }

    // DTOs publics (aucune donnée sensible)
    public record PublicLinkInfo(String username, Boolean isActive) {}
    public record PublicProfile(String username, String displayName, String avatarUrl, String biography, Boolean isActive) {}
    public record MessageSendConfirmation(String message, UUID messageId) {}
    public record PublicPageData(String recipientName, String avatarUrl, String linkUrl) {}
}
