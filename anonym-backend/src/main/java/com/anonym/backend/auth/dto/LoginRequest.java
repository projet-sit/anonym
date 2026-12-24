package com.anonym.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

/**
 * Requête de connexion.
 */
@Data
public class LoginRequest {

    @NotBlank(message = "L'email ou le username est requis")
    private String emailOrUsername;

    @NotBlank(message = "Le mot de passe est requis")
    private String password;
}
