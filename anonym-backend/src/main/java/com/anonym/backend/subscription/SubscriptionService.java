package com.anonym.backend.subscription;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * Service de gestion des abonnements.
 */
@Service
@Transactional
public class SubscriptionService {

    private final SubscriptionRepository subscriptionRepository;
    private final UserRepository userRepository;

    public SubscriptionService(SubscriptionRepository subscriptionRepository,
                               UserRepository userRepository) {
        this.subscriptionRepository = subscriptionRepository;
        this.userRepository = userRepository;
    }

    /**
     * Retourne la liste des forfaits d'abonnement disponibles.
     */
    @Transactional(readOnly = true)
    public List<SubscriptionPlan> getAvailablePlans() {
        return List.of(
            new SubscriptionPlan("free", "Gratuit", BigDecimal.ZERO, "XOF",
                List.of("Messagerie illimitée", "Profil public")),
            new SubscriptionPlan("premium", "Premium", new BigDecimal("9900"), "XOF",
                List.of("Messages illimités", "Export HD des publications (1080 px)", "Badge Premium sur le profil", "Support prioritaire")),
            new SubscriptionPlan("pro", "Pro", new BigDecimal("19900"), "XOF",
                List.of("Tout le forfait Premium", "QR Code haute définition", "Connexion multi-appareils", "Support dédié", "Facturation entreprise"))
        );
    }

    /**
     * Retourne l'abonnement actuel de l'utilisateur.
     *
     * @throws BusinessException si l'utilisateur ou l'abonnement est introuvable
     */
    @Transactional(readOnly = true)
    public SubscriptionResponse getUserSubscription(UUID userId) {
        userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));

        Subscription subscription = subscriptionRepository.findByUserId(userId)
            .orElseThrow(() -> new BusinessException("Abonnement non trouvé", HttpStatus.NOT_FOUND, "SUBSCRIPTION_NOT_FOUND"));

        return new SubscriptionResponse(
            subscription.getPlan(),
            subscription.getStatus(),
            subscription.getStartedAt(),
            subscription.getExpiresAt(),
            subscription.getAutoRenew()
        );
    }

    /**
     * Active (ou met à jour) l'abonnement d'un utilisateur.
     * <p>
     * Doit être appelé après vérification réussie du paiement associé
     * ({@code PaymentService.verifyPayment}).
     */
    @Transactional
    public void activateSubscription(UUID userId, String plan) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));

        Subscription subscription = subscriptionRepository.findByUserId(userId)
            .orElseGet(() -> {
                Subscription s = new Subscription();
                s.setUser(user);
                return s;
            });

        subscription.setPlan(plan);
        subscription.setStatus("active");
        subscription.setStartedAt(Instant.now());
        subscription.setExpiresAt(Instant.now().plusSeconds(30L * 24 * 60 * 60));
        subscription.setAutoRenew(true);

        subscriptionRepository.save(subscription);
    }
}
