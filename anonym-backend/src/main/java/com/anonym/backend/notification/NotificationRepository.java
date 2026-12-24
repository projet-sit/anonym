package com.anonym.backend.notification;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository pour l'entit� Notification.
 */
@Repository
public interface NotificationRepository extends JpaRepository<Notification, UUID> {

    List<Notification> findByUserIdOrderByCreatedAtDesc(UUID userId, Pageable pageable);

    Long countByUserIdAndIsReadFalse(UUID userId);

    Optional<Notification> findById(UUID id);

    Optional<Notification> findByIdAndUserId(UUID id, UUID userId);
}
