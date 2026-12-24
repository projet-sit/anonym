package com.anonym.backend.payment;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Requête d'initiation d'un paiement Mobile Money.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentInitiateRequest {

    @NotNull(message = "Le montant est requis")
    @DecimalMin(value = "0.01", message = "Le montant doit être supérieur à zéro")
    private BigDecimal amount;

    @NotBlank(message = "Le fournisseur est requis")
    @Size(max = 50, message = "Le fournisseur ne doit pas dépasser 50 caractères")
    private String provider;

    @NotBlank(message = "Le numéro de téléphone est requis")
    @Size(max = 20, message = "Le numéro de téléphone est trop long")
    private String phoneNumber;
}
