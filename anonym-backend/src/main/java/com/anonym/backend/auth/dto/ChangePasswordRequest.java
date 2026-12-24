package com.anonym.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * Requête de changement de mot de passe (utilisateur connecté).
 */
@Data
public class ChangePasswordRequest {

    @NotBlank(message = "L'ancien mot de passe est requis")
    private String currentPassword;

    @NotBlank(message = "Le nouveau mot de passe est requis")
    @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
    private String newPassword;
}
