package com.anonym.backend.administration;

import lombok.Data;

import java.time.Instant;
import java.util.UUID;

/**
 * Read-only moderation report DTO.
 */
@Data
public class ReportDTO {

    private UUID id;
    private String reporterUsername;
    private String reason;
    private String status;
    private String targetType;
    private UUID targetId;
    private Instant createdAt;
}
