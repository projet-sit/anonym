package com.anonym.backend.message;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.UUID;

/**
 * Repository pour l'entité Message.
 */
@Repository
public interface MessageRepository extends JpaRepository<Message, UUID> {

    Page<Message> findByAnonymousLinkIdAndDeletedAtIsNullOrderByCreatedAtDesc(UUID linkId, Pageable pageable);

    Page<Message> findByAnonymousLinkIdAndIsReadFalseAndDeletedAtIsNullOrderByCreatedAtDesc(UUID linkId, Pageable pageable);

    Page<Message> findByAnonymousLinkIdAndIsReadTrueAndDeletedAtIsNullOrderByCreatedAtDesc(UUID linkId, Pageable pageable);

    long countByAnonymousLinkIdAndIsReadFalseAndDeletedAtIsNull(UUID linkId);

    long countByAnonymousLinkIdAndDeletedAtIsNull(UUID linkId);

    long countByAnonymousLinkIdAndCreatedAtAfter(UUID linkId, Instant since);

    long countByAnonymousLinkIdAndSenderIpHashAndCreatedAtAfter(UUID linkId, String senderIpHash, Instant since);

    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query("UPDATE Message m SET m.isRead = true, m.readAt = CURRENT_TIMESTAMP WHERE m.id = :id")
    void markAsRead(@Param("id") UUID id);
}
