package com.anonym.backend.profile;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.user.profile.UserProfile;
import com.anonym.backend.user.profile.UserProfileRepository;
import java.time.Instant;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.transaction.annotation.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

/**
 * Service m\u00e9tier pour la gestion des profils utilisateur et des liens anonymes publics.
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ProfileService {

    @Value("${app.frontend-base-url:http://localhost:3000}")
    private String publicBaseUrl;

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final AnonymousLinkRepository anonymousLinkRepository;

    public ProfileResponse getProfile(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("Utilisateur non trouv\u00e9", HttpStatus.NOT_FOUND));
        UserProfile profile = userProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new BusinessException("Profil non trouv\u00e9", HttpStatus.NOT_FOUND));
        String publicLink = anonymousLinkRepository.findByUserIdAndIsActiveTrue(userId)
                .map(link -> buildPublicUrl(link.getPublicToken()))
                .orElse(null);
        return mapToProfileResponse(user, profile, publicLink);
    }

    @Transactional
    public ProfileResponse updateProfile(UUID userId, UpdateProfileRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("Utilisateur non trouv\u00e9", HttpStatus.NOT_FOUND));
        UserProfile profile = userProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new BusinessException("Profil non trouv\u00e9", HttpStatus.NOT_FOUND));
        if (request.getUsername() != null && !request.getUsername().isBlank()
                && !request.getUsername().equals(user.getUsername())) {
            if (userRepository.existsByUsername(request.getUsername())) {
                throw new BusinessException("Ce nom d'utilisateur est déjà pris", HttpStatus.CONFLICT, "USERNAME_EXISTS");
            }
            user.setUsername(request.getUsername());
            userRepository.save(user);
        }
        profile.setDisplayName(request.getDisplayName());
        profile.setBiography(request.getBiography());
        profile.setAvatarUrl(request.getAvatarUrl());
        userProfileRepository.save(profile);
        String publicLink = anonymousLinkRepository.findByUserIdAndIsActiveTrue(userId)
                .map(link -> buildPublicUrl(link.getPublicToken()))
                .orElse(null);
        return mapToProfileResponse(user, profile, publicLink);
    }

    public PublicLinkResponse getPublicLink(UUID userId) {
        AnonymousLink link = anonymousLinkRepository.findByUserIdAndIsActiveTrue(userId)
                .orElseThrow(() -> new BusinessException("Lien anonyme non trouv\u00e9", HttpStatus.NOT_FOUND));
        return mapToPublicLinkResponse(link);
    }

    @Transactional
    public PublicLinkResponse toggleLinkStatus(UUID userId, boolean active) {
        AnonymousLink link = anonymousLinkRepository.findByUserId(userId)
                .orElseThrow(() -> new BusinessException("Lien anonyme non trouv\u00e9", HttpStatus.NOT_FOUND));
        link.setIsActive(active);
        if (active) {
            link.setDeactivatedAt(null);
        } else {
            link.setDeactivatedAt(Instant.now());
        }
        anonymousLinkRepository.save(link);
        return mapToPublicLinkResponse(link);
    }

    private ProfileResponse mapToProfileResponse(User user, UserProfile profile, String publicLink) {
        ProfileResponse response = new ProfileResponse();
        response.setId(user.getId());
        response.setUsername(user.getUsername());
        response.setEmail(user.getEmail());
        response.setDisplayName(profile.getDisplayName());
        response.setAvatarUrl(profile.getAvatarUrl());
        response.setBiography(profile.getBiography());
        response.setPublicLink(publicLink);
        response.setCreatedAt(user.getCreatedAt());
        return response;
    }

    private PublicLinkResponse mapToPublicLinkResponse(AnonymousLink link) {
        PublicLinkResponse response = new PublicLinkResponse();
        response.setPublicToken(link.getPublicToken());
        response.setLinkUrl(buildPublicUrl(link.getPublicToken()));
        response.setIsActive(link.getIsActive());
        return response;
    }

    private String buildPublicUrl(String token) {
        String base = publicBaseUrl == null ? "" : publicBaseUrl.replaceAll("/+$", "");
        return base + "/u/" + token;
    }
}
