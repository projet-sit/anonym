package com.anonym.backend.message;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse paginée de messages.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class MessagePageResponse {

    private List<MessageResponse> content;
    private int totalPages;
    private long totalElements;
    private int currentPage;
}
