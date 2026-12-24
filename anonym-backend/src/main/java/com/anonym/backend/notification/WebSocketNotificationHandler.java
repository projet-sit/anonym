package com.anonym.backend.notification;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Gestionnaire WebSocket des notifications, authentifié par JWT au handshake
 * (voir WebSocketConfig). Les sessions sont indexées par nom d'utilisateur afin
 * de pousser les notifications uniquement au destinataire concerné.
 */
@Component
public class WebSocketNotificationHandler extends TextWebSocketHandler {

    private static final Logger log = LoggerFactory.getLogger(WebSocketNotificationHandler.class);
    public static final String ATTR_USERNAME = "username";

    private final Map<String, Set<WebSocketSession>> sessionsByUser = new ConcurrentHashMap<>();
    private final ObjectMapper objectMapper;

    public WebSocketNotificationHandler(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        String username = usernameOf(session);
        if (username == null) {
            session.close(CloseStatus.NOT_ACCEPTABLE.withReason("Non authentifié"));
            return;
        }
        sessionsByUser.computeIfAbsent(username, k -> ConcurrentHashMap.newKeySet()).add(session);
        log.info("WebSocket connecté pour l'utilisateur {}", username);
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
        removeSession(session);
    }

    @Override
    public void handleTransportError(WebSocketSession session, Throwable exception) {
        log.warn("Erreur de transport WebSocket : {}", exception.getMessage());
        removeSession(session);
    }

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
        if ("ping".equalsIgnoreCase(message.getPayload())) {
            session.sendMessage(new TextMessage("pong"));
        }
    }

    /**
     * Pousse une notification (sérialisée en JSON) à toutes les sessions ouvertes
     * de l'utilisateur cible.
     */
    public void pushToUser(String username, Object payload) {
        if (username == null) {
            return;
        }
        Set<WebSocketSession> sessions = sessionsByUser.get(username);
        if (sessions == null || sessions.isEmpty()) {
            return;
        }
        String json;
        try {
            json = objectMapper.writeValueAsString(payload);
        } catch (Exception e) {
            log.warn("Sérialisation de la notification impossible : {}", e.getMessage());
            return;
        }
        for (WebSocketSession session : sessions) {
            if (session.isOpen()) {
                try {
                    synchronized (session) {
                        session.sendMessage(new TextMessage(json));
                    }
                } catch (Exception e) {
                    log.debug("Envoi WebSocket échoué ({}), nettoyage de la session", e.getMessage());
                    removeSession(session);
                }
            } else {
                removeSession(session);
            }
        }
    }

    private String usernameOf(WebSocketSession session) {
        Object value = session.getAttributes().get(ATTR_USERNAME);
        return value == null ? null : value.toString();
    }

    private void removeSession(WebSocketSession session) {
        String username = usernameOf(session);
        if (username == null) {
            return;
        }
        Set<WebSocketSession> sessions = sessionsByUser.get(username);
        if (sessions != null) {
            sessions.remove(session);
            if (sessions.isEmpty()) {
                sessionsByUser.remove(username);
            }
        }
    }
}
