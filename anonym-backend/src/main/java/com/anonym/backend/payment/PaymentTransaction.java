package com.anonym.backend.payment;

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

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Entité représentant une transaction de paiement Mobile Money (MTN, Moov).
 */
@Entity
@Table(name = "payment_transactions")
@Getter
@Setter
public class PaymentTransaction extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "amount", nullable = false, precision = 12, scale = 2)
    private BigDecimal amount;

    @Column(name = "currency", nullable = false, length = 3)
    private String currency = "XOF";

    @Column(name = "provider", nullable = false, length = 50)
    private String provider;

    @Column(name = "transaction_reference", nullable = false, unique = true, length = 255)
    private String transactionReference;

    @Column(name = "status", nullable = false, length = 20)
    private String status = "PENDING";

    @Column(name = "verified_at")
    private Instant verifiedAt;
}
