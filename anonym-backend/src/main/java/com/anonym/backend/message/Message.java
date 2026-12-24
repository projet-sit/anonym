package com.anonym.backend.message;

import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.common.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

import java.time.Instant;

/**
 * Entité de message anonyme.
 */
@Entity
@Table(name = "messages")
@Getter
@Setter
public class Message extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "anonymous_link_id", nullable = false)
    private AnonymousLink anonymousLink;

    @Column(name = "content", nullable = false, columnDefinition = "TEXT")
    private String content;

    @Column(name = "sender_signature", length = 100)
    private String senderSignature;

    @Column(name = "sender_ip_hash", length = 64)
    private String senderIpHash;

    @Column(name = "is_read", nullable = false)
    private Boolean isRead = false;

    @Column(name = "is_reported", nullable = false)
    private Boolean isReported = false;

    @Column(name = "read_at")
    private Instant readAt;

    @Column(name = "deleted_at")
    private Instant deletedAt;
}
