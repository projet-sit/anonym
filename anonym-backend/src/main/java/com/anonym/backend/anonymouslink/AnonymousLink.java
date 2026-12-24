package com.anonym.backend.anonymouslink;

import com.anonym.backend.auth.User;
import com.anonym.backend.common.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

/**
 * Entité de lien anonyme public.
 */
@Entity
@Table(name = "anonymous_links")
@Getter
@Setter
public class AnonymousLink extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "public_token", nullable = false, unique = true, length = 100)
    private String publicToken;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "max_messages_per_day", nullable = false)
    private Integer maxMessagesPerDay = 100;

    @Column(name = "deactivated_at")
    private java.time.Instant deactivatedAt;
}
