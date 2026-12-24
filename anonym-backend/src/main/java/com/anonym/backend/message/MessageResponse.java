package com.anonym.backend.message;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse de message.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class MessageResponse {

    private UUID id;
    private String content;
    private String senderSignature;
    private Boolean isRead;
    private Instant createdAt;
    private Instant readAt;
}
