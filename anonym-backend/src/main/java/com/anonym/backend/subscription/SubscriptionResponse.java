package com.anonym.backend.subscription;

import java.time.Instant;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse d'abonnement utilisateur.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SubscriptionResponse {

    private String plan;
    private String status;
    private Instant startedAt;
    private Instant expiresAt;
    private Boolean autoRenew;
}
