package com.anonym.backend.administration;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Crée (ou promeut) le compte administrateur au démarrage si les variables
 * d'environnement ADMIN_USERNAME et ADMIN_PASSWORD sont définies.
 * Aucun mot de passe par défaut n'est codé en dur : sans ces variables,
 * le bootstrap est simplement désactivé.
 */
@Component
public class AdminBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.admin.email:}")
    private String email;

    @Value("${app.admin.username:}")
    private String username;

    @Value("${app.admin.password:}")
    private String password;

    public AdminBootstrap(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (username == null || username.isBlank() || password == null || password.isBlank()) {
            log.info("Bootstrap admin désactivé (ADMIN_USERNAME / ADMIN_PASSWORD non définis)");
            return;
        }
        String uname = username.trim();
        User existing = userRepository.findByUsername(uname).orElse(null);
        if (existing != null) {
            if (!existing.isAdmin()) {
                existing.setRole("ADMIN");
                userRepository.save(existing);
                log.info("Compte '{}' promu administrateur", uname);
            }
            return;
        }
        String adminEmail = (email != null && !email.isBlank())
            ? email.trim()
            : uname + "@anonym.local";
        if (userRepository.existsByEmail(adminEmail)) {
            log.warn("Bootstrap admin ignoré : l'email {} est déjà utilisé par un autre compte", adminEmail);
            return;
        }
        User admin = new User();
        admin.setUsername(uname);
        admin.setEmail(adminEmail);
        admin.setPasswordHash(passwordEncoder.encode(password));
        admin.setRole("ADMIN");
        admin.setAccountStatus(User.AccountStatus.ACTIVE);
        userRepository.save(admin);
        log.info("Compte administrateur '{}' créé", uname);
    }
}
