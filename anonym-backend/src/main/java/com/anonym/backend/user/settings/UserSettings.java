package com.anonym.backend.user.settings;

import com.anonym.backend.auth.User;
import com.anonym.backend.common.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * Entité de paramètres utilisateur.
 */
@Entity
@Table(name = "user_settings")
@Getter
@Setter
public class UserSettings extends BaseEntity {

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "theme", nullable = false, length = 20)
    private String theme = "system";

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "notification_preferences", nullable = false, columnDefinition = "jsonb")
    private String notificationPreferences = "{}";

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "privacy_preferences", nullable = false, columnDefinition = "jsonb")
    private String privacyPreferences = "{}";
}
