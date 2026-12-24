package com.anonym.backend.notification;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/**
 * Passerelle Firebase Cloud Messaging.
 * <p>
 * Tant que {@code FCM_SERVER_KEY} et {@code FCM_PROJECT_ID} ne sont pas configurés,
 * aucune requête réseau n'est émise (mode désactivé). L'enregistrement des jetons
 * d'appareils et l'appel réel à l'API HTTP v1 de Firebase restent à brancher lorsque
 * les identifiants Firebase seront fournis.
 */
@Service
public class FcmService {

    private static final Logger log = LoggerFactory.getLogger(FcmService.class);

    private final boolean configured;

    public FcmService(@Value("${fcm.server-key:}") String serverKey,
                      @Value("${fcm.project-id:}") String projectId) {
        this.configured = serverKey != null && !serverKey.isBlank()
            && projectId != null && !projectId.isBlank();
        if (this.configured) {
            log.info("FCM configuré (mode passerelle)");
        } else {
            log.info("FCM non configuré : les notifications push sont désactivées (WebSocket actif)");
        }
    }

    public boolean isConfigured() {
        return configured;
    }

    public void sendNotification(String username, String title, String body) {
        if (!configured) {
            log.debug("FCM désactivé : notification push ignorée pour {}", username);
            return;
        }
        // Aucun jeton d'appareil n'est encore stocké : pas d'envoi réel tant que
        // l'enregistrement des tokens (et l'API HTTP v1) n'est pas implémenté.
        log.info("FCM configuré mais aucun jeton d'appareil enregistré pour {}", username);
    }
}
