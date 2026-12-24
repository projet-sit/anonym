package com.anonym.backend.user.sessions;

import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.transaction.annotation.Transactional;
import java.util.UUID;

/**
 * Requête personnalisée pour révoquer les sessions.
 */
public interface UserSessionRepositoryCustom {

    @Transactional
    @Modifying
    @Query("UPDATE UserSession s SET s.revokedAt = CURRENT_TIMESTAMP WHERE s.user.id = :userId AND s.revokedAt IS NULL")
    void revokeAllExceptCurrent(UUID userId);
}
