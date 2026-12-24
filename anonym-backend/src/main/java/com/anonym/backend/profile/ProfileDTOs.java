package com.anonym.backend.profile;

import java.time.Instant;
import java.util.UUID;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

/**
 * Objets de transfert de donn\u00e9es pour le module de profil.
 */
@Data
class ProfileResponse {

    private UUID id;
    private String username;
    private String email;
    private String displayName;
    private String avatarUrl;
    private String biography;
    private String publicLink;
    private Instant createdAt;
}

@Data
class UpdateProfileRequest {

    @Pattern(regexp = "^[A-Za-z0-9_]{3,50}$", message = "Le nom d'utilisateur doit contenir 3 à 50 caractères alphanumériques ou underscore")
    private String username;
    private String displayName;
    private String biography;
    private String avatarUrl;
}

@Data
class PublicLinkResponse {

    private String publicToken;
    private String linkUrl;
    private Boolean isActive;
}

@Data
class ToggleLinkStatusRequest {

    private boolean active;
}
