package com.anonym.backend.user.sessions;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository pour UserSession.
 */
@Repository
public interface UserSessionRepository extends JpaRepository<UserSession, UUID>, UserSessionRepositoryCustom {

    Optional<UserSession> findByRefreshTokenHash(String refreshTokenHash);

    void revokeAllExceptCurrent(UUID userId);
}
