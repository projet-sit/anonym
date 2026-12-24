package com.anonym.backend.payment;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

/**
 * Service de gestion des paiements Mobile Money (MTN MoMo / Moov Money).
 * <p>
 * L'intégration réelle n'est activée que lorsque les clés API du fournisseur sont
 * configurées via les variables d'environnement ({@code MTN_MOMO_API_KEY},
 * {@code MOOV_MONEY_API_KEY}). Tant qu'elles sont absentes, toute initiation de
 * paiement est refusée avec le statut 503 (aucune URL de paiement factice n'est générée).
 */
@Service
@Transactional
public class PaymentService {

    private static final Logger log = LoggerFactory.getLogger(PaymentService.class);

    private final UserRepository userRepository;
    private final PaymentTransactionRepository transactionRepository;

    @Value("${payment.mtn.api-key:}")
    private String mtnApiKey;

    @Value("${payment.moov.api-key:}")
    private String moovApiKey;

    @Value("${payment.mtn.base-url:}")
    private String mtnBaseUrl;

    @Value("${payment.moov.base-url:}")
    private String moovBaseUrl;

    public PaymentService(UserRepository userRepository,
                          PaymentTransactionRepository transactionRepository) {
        this.userRepository = userRepository;
        this.transactionRepository = transactionRepository;
    }

    /**
     * Initie un paiement Mobile Money. Désactivé tant que le fournisseur n'est pas configuré.
     */
    public PaymentInitiateResponse initiatePayment(UUID userId, PaymentInitiateRequest request) {
        userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));

        String provider = request.getProvider() == null ? "" : request.getProvider().trim().toUpperCase();
        boolean mtn = "MTN".equals(provider) || "MTN_MOMO".equals(provider);
        boolean moov = "MOOV".equals(provider) || "MOOV_MONEY".equals(provider);
        if (!mtn && !moov) {
            throw new BusinessException("Fournisseur de paiement non supporté (MTN ou MOOV)",
                HttpStatus.BAD_REQUEST, "UNSUPPORTED_PROVIDER");
        }

        String apiKey = mtn ? mtnApiKey : moovApiKey;
        String baseUrl = mtn ? mtnBaseUrl : moovBaseUrl;
        if (apiKey == null || apiKey.isBlank() || baseUrl == null || baseUrl.isBlank()) {
            throw new BusinessException(
                "Le paiement Mobile Money n'est pas encore configuré. Aucun paiement n'a été initié.",
                HttpStatus.SERVICE_UNAVAILABLE, "PAYMENT_NOT_CONFIGURED");
        }

        // Les identifiants sont présents mais l'appel réel au fournisseur (création de
        // la demande de paiement + webhook de confirmation) n'est pas encore implémenté :
        // on refuse explicitement plutôt que de simuler un paiement.
        log.warn("Paiement {} demandé mais l'appel fournisseur n'est pas implémenté", provider);
        throw new BusinessException(
            "L'intégration de paiement " + provider + " n'est pas encore finalisée.",
            HttpStatus.NOT_IMPLEMENTED, "PAYMENT_NOT_IMPLEMENTED");
    }

    /**
     * Vérifie le statut d'une transaction via sa référence de transaction.
     */
    public PaymentStatusResponse verifyPayment(String transactionReference) {
        PaymentTransaction transaction = transactionRepository.findByTransactionReference(transactionReference)
            .orElseThrow(() -> new BusinessException("Transaction introuvable", HttpStatus.NOT_FOUND, "TRANSACTION_NOT_FOUND"));

        return new PaymentStatusResponse(
            transaction.getTransactionReference(),
            transaction.getStatus(),
            transaction.getAmount(),
            transaction.getCurrency()
        );
    }

    /**
     * Récupère les transactions paginées d'un utilisateur.
     */
    @Transactional(readOnly = true)
    public Page<PaymentTransactionResponse> getUserTransactions(UUID userId, Pageable pageable) {
        userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));

        return transactionRepository.findByUserIdOrderByCreatedAtDesc(userId, pageable)
            .map(this::toResponse);
    }

    private PaymentTransactionResponse toResponse(PaymentTransaction transaction) {
        return new PaymentTransactionResponse(
            transaction.getId(),
            transaction.getAmount(),
            transaction.getCurrency(),
            transaction.getProvider(),
            transaction.getStatus(),
            transaction.getCreatedAt(),
            transaction.getVerifiedAt()
        );
    }
}
