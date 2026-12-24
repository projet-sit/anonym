package com.anonym.backend.anonymouslink;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository pour AnonymousLink.
 */
@Repository
public interface AnonymousLinkRepository extends JpaRepository<AnonymousLink, UUID> {

    Optional<AnonymousLink> findByPublicToken(String publicToken);

    /** Variante avec chargement immédiat du propriétaire (évite LazyInitializationException). */
    @Query("select l from AnonymousLink l join fetch l.user where l.publicToken = :publicToken")
    Optional<AnonymousLink> findByPublicTokenWithUser(@Param("publicToken") String publicToken);

    Optional<AnonymousLink> findByUserId(UUID userId);

    Optional<AnonymousLink> findByUserIdAndIsActiveTrue(UUID userId);

    long countByIsActiveTrue();
}
