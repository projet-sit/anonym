package com.anonym.backend.common;

import lombok.Getter;
import lombok.Setter;
import java.time.Instant;
import java.util.List;

/**
 * Réponse d'erreur standardisée pour l'API.
 */
@Getter
@Setter
public class ErrorResponse {

    private final Instant timestamp;
    private final int status;
    private final String error;
    private final String message;
    private final String path;
    private final List<String> details;

    public ErrorResponse(int status, String error, String message, String path, List<String> details) {
        this.timestamp = Instant.now();
        this.status = status;
        this.error = error;
        this.message = message;
        this.path = path;
        this.details = details;
    }

    public ErrorResponse(int status, String error, String message, String path) {
        this(status, error, message, path, null);
    }
}
