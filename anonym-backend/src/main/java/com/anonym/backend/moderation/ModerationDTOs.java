package com.anonym.backend.moderation;

import java.time.Instant;
import java.util.UUID;
import lombok.Data;

/**
 * Objets de transfert pour la modération des signalements.
 */
public class ModerationDTOs {

    @Data
    public static class MessageReportResponse {
        private UUID id;
        private UUID messageId;
        private UUID reporterId;
        private String reason;
        private String status;
        private Instant createdAt;
    }

    @Data
    public static class ReportRequest {
        private String reason;
    }

    @Data
    public static class ModerationActionRequest {
        private String status;
    }
}
