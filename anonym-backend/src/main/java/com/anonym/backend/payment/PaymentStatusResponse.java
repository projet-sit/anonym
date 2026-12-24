package com.anonym.backend.payment;

import java.math.BigDecimal;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse du statut d'un paiement.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentStatusResponse {

    private String transactionReference;
    private String status;
    private BigDecimal amount;
    private String currency;
}
