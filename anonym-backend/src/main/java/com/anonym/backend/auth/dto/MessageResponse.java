package com.anonym.backend.auth.dto;

import lombok.Data;

/**
 * Réponse générique de succès.
 */
@Data
public class MessageResponse {

    private String message;

    public MessageResponse(String message) {
        this.message = message;
    }
}
