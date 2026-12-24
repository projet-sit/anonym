package com.anonym.backend.payment;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse détaillée d'une transaction de paiement.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentTransactionResponse {

    private UUID id;
    private BigDecimal amount;
    private String currency;
    private String provider;
    private String status;
    private Instant createdAt;
    private Instant verifiedAt;
}
