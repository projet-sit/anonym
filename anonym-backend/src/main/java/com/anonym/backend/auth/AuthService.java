package com.anonym.backend.auth;

import com.anonym.backend.auth.dto.*;
import com.anonym.backend.common.BusinessException;
import com.anonym.backend.config.JwtTokenProvider;
import com.anonym.backend.user.sessions.UserSessionRepository;
import com.anonym.backend.user.sessions.UserSession;
import com.anonym.backend.user.profile.UserProfile;
import com.anonym.backend.user.profile.UserProfileRepository;
import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.user.settings.UserSettings;
import com.anonym.backend.user.settings.UserSettingsRepository;
import com.anonym.backend.subscription.Subscription;
import com.anonym.backend.subscription.SubscriptionRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import org.springframework.http.HttpStatus;

/**
 * Service d'authentification : inscription, connexion, tokens, gestion du compte.
 */
@Service
@Transactional
public class AuthService {

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final AnonymousLinkRepository anonymousLinkRepository;
    private final UserSettingsRepository userSettingsRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final UserSessionRepository userSessionRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;

    @Value("${app.base-url:http://localhost:8080}")
    private String baseUrl;

    public AuthService(UserRepository userRepository,
                       UserProfileRepository userProfileRepository,
                       AnonymousLinkRepository anonymousLinkRepository,
                       UserSettingsRepository userSettingsRepository,
                       SubscriptionRepository subscriptionRepository,
                       UserSessionRepository userSessionRepository,
                       PasswordEncoder passwordEncoder,
                       JwtTokenProvider jwtTokenProvider) {
        this.userRepository = userRepository;
        this.userProfileRepository = userProfileRepository;
        this.anonymousLinkRepository = anonymousLinkRepository;
        this.userSettingsRepository = userSettingsRepository;
        this.subscriptionRepository = subscriptionRepository;
        this.userSessionRepository = userSessionRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenProvider = jwtTokenProvider;
    }

    public AuthResponse register(RegisterRequest request) {
        String registrationEmail = request.getEmail();
        if (registrationEmail == null || registrationEmail.isBlank()) {
            registrationEmail = request.getUsername().toLowerCase(Locale.ROOT) + "@accounts.anonym.local";
        }
        if (userRepository.existsByEmail(registrationEmail)) {
            throw new BusinessException("Cet email est déjà utilisé", HttpStatus.CONFLICT, "EMAIL_EXISTS");
        }
        if (userRepository.existsByUsername(request.getUsername())) {
            throw new BusinessException("Ce nom d'utilisateur est déjà pris", HttpStatus.CONFLICT, "USERNAME_EXISTS");
        }

        User user = new User();
        user.setEmail(registrationEmail);
        user.setUsername(request.getUsername());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setAccountStatus(User.AccountStatus.ACTIVE);
        user = userRepository.save(user);

        // Créer le profil associé
        UserProfile profile = new UserProfile();
        profile.setUser(user);
        profile.setDisplayName(request.getUsername());
        userProfileRepository.save(profile);

        // Créer le lien anonyme automatique
        String publicToken = generatePublicToken(request.getUsername());
        AnonymousLink link = new AnonymousLink();
        link.setUser(user);
        link.setPublicToken(publicToken);
        link.setIsActive(true);
        anonymousLinkRepository.save(link);

        // Créer les paramètres par défaut
        UserSettings settings = new UserSettings();
        settings.setUser(user);
        userSettingsRepository.save(settings);

        // Créer l'abonnement gratuit par défaut
        Subscription subscription = new Subscription();
        subscription.setUser(user);
        subscription.setPlan("free");
        subscription.setStatus("active");
        subscription.setStartedAt(Instant.now());
        subscription.setAutoRenew(false);
        subscriptionRepository.save(subscription);

        String accessToken = jwtTokenProvider.generateAccessToken(user.getUsername());
        String refreshToken = jwtTokenProvider.generateRefreshToken(user.getUsername());

        // Enregistrer la session (refresh token hash)
        UserSession session = new UserSession();
        session.setUser(user);
        session.setRefreshTokenHash(hashToken(refreshToken));
        session.setExpiresAt(Instant.now().plusMillis(jwtTokenProvider.getRefreshExpiration()));
        userSessionRepository.save(session);

        return new AuthResponse(accessToken, refreshToken, "Bearer", user.getUsername(), user.getEmail(), user.getRole());
    }

    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmailOrUsername())
            .or(() -> userRepository.findByUsername(request.getEmailOrUsername()))
            .orElseThrow(() -> new BusinessException("Identifiants invalides", HttpStatus.UNAUTHORIZED));

        if (user.getAccountStatus() == User.AccountStatus.SUSPENDED) {
            throw new BusinessException("Compte suspendu", HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED");
        }
        if (user.getDeletedAt() != null) {
            throw new BusinessException("Compte désactivé", HttpStatus.FORBIDDEN, "ACCOUNT_DELETED");
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new BusinessException("Identifiants invalides", HttpStatus.UNAUTHORIZED);
        }

        String accessToken = jwtTokenProvider.generateAccessToken(user.getUsername());
        String refreshToken = jwtTokenProvider.generateRefreshToken(user.getUsername());

        UserSession session = new UserSession();
        session.setUser(user);
        session.setRefreshTokenHash(hashToken(refreshToken));
        session.setExpiresAt(Instant.now().plusMillis(jwtTokenProvider.getRefreshExpiration()));
        userSessionRepository.save(session);

        return new AuthResponse(accessToken, refreshToken, "Bearer", user.getUsername(), user.getEmail(), user.getRole());
    }

    public AuthResponse refresh(String refreshToken) {
        // Vérifier la signature, le type "refresh" et l'expiration du JWT
        String tokenUsername;
        try {
            tokenUsername = jwtTokenProvider.extractUsername(refreshToken);
        } catch (Exception e) {
            throw new BusinessException("Refresh token invalide", HttpStatus.UNAUTHORIZED, "INVALID_REFRESH");
        }
        if (tokenUsername == null || !jwtTokenProvider.isRefreshTokenValid(refreshToken, tokenUsername)) {
            throw new BusinessException("Refresh token invalide ou expiré", HttpStatus.UNAUTHORIZED, "INVALID_REFRESH");
        }

        // Vérifier que le refresh token existe et n'est pas révoqué
        String tokenHash = hashToken(refreshToken);
        UserSession session = userSessionRepository.findByRefreshTokenHash(tokenHash)
            .orElseThrow(() -> new BusinessException("Refresh token invalide", HttpStatus.UNAUTHORIZED, "INVALID_REFRESH"));

        if (session.getRevokedAt() != null || session.getExpiresAt().isBefore(Instant.now())) {
            throw new BusinessException("Refresh token expiré ou révoqué", HttpStatus.UNAUTHORIZED, "EXPIRED_REFRESH");
        }

        User user = session.getUser();
        if (!user.getUsername().equals(tokenUsername)) {
            throw new BusinessException("Refresh token invalide", HttpStatus.UNAUTHORIZED, "INVALID_REFRESH");
        }
        String newAccessToken = jwtTokenProvider.generateAccessToken(user.getUsername());
        String newRefreshToken = jwtTokenProvider.generateRefreshToken(user.getUsername());

        // Rotation : révoquer l'ancien, créer le nouveau
        session.setRevokedAt(Instant.now());
        userSessionRepository.save(session);

        UserSession newSession = new UserSession();
        newSession.setUser(user);
        newSession.setRefreshTokenHash(hashToken(newRefreshToken));
        newSession.setExpiresAt(Instant.now().plusMillis(jwtTokenProvider.getRefreshExpiration()));
        userSessionRepository.save(newSession);

        return new AuthResponse(newAccessToken, newRefreshToken, "Bearer", user.getUsername(), user.getEmail(), user.getRole());
    }

    public void logout(String refreshToken) {
        String tokenHash = hashToken(refreshToken);
        userSessionRepository.findByRefreshTokenHash(tokenHash).ifPresent(session -> {
            session.setRevokedAt(Instant.now());
            userSessionRepository.save(session);
        });
    }

    public void forgotPassword(ForgotPasswordRequest request) {
        // Aucun email n'est envoyé pour le moment : on ne génère ni n'expose de token
        // tant qu'un service d'emailing transactionnel n'est pas configuré.
        // La réponse reste générique pour ne pas révéler si l'email existe.
        userRepository.findByEmail(request.getEmail());
    }

    public void resetPassword(ResetPasswordRequest request) {
        // Valider le token de réinitialisation et mettre à jour le mot de passe
        throw new BusinessException("Réinitialisation non implémentée sans service email", HttpStatus.NOT_IMPLEMENTED);
    }

    public void changePassword(String username, ChangePasswordRequest request) {
        User user = userRepository.findByUsername(username)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND));

        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPasswordHash())) {
            throw new BusinessException("Mot de passe actuel incorrect", HttpStatus.BAD_REQUEST, "WRONG_PASSWORD");
        }

        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        // Révoquer toutes les sessions sauf la courante (optionnel)
        userSessionRepository.revokeAllExceptCurrent(user.getId());
    }

    @Transactional
    public void deleteAccount(String username) {
        User user = userRepository.findByUsername(username)
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND));
        user.setDeletedAt(Instant.now());
        user.setAccountStatus(User.AccountStatus.DELETED);
        userRepository.save(user);
    }

    private String generatePublicToken(String username) {
        return username.toLowerCase().replaceAll("[^a-z0-9]", "") + "-" + UUID.randomUUID().toString().substring(0, 8);
    }

    private String hashToken(String token) {
        try {
            return java.util.Base64.getEncoder().encodeToString(
                java.security.MessageDigest.getInstance("SHA-256").digest(token.getBytes(java.nio.charset.StandardCharsets.UTF_8))
            );
        } catch (Exception e) {
            throw new RuntimeException("Erreur de hachage du token", e);
        }
    }
}
