package com.anonym.backend.payment;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Réponse d'initiation de paiement.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentInitiateResponse {

    private String transactionReference;
    private String status;
    private String paymentUrl;
}
