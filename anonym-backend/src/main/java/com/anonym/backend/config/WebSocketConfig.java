package com.anonym.backend.config;

import com.anonym.backend.notification.WebSocketNotificationHandler;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.ServerHttpRequest;
import org.springframework.http.server.ServerHttpResponse;
import org.springframework.http.server.ServletServerHttpRequest;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.config.annotation.EnableWebSocket;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;
import org.springframework.web.socket.server.HandshakeInterceptor;

import java.util.Map;

/**
 * Configuration WebSocket pour les notifications temps réel.
 * URL (avec context-path) : ws(s)://host/api/v1/ws/notifications?token=ACCESS_TOKEN
 */
@Configuration
@EnableWebSocket
public class WebSocketConfig implements WebSocketConfigurer {

    private final WebSocketNotificationHandler notificationHandler;
    private final JwtTokenProvider jwtTokenProvider;

    public WebSocketConfig(WebSocketNotificationHandler notificationHandler,
                           JwtTokenProvider jwtTokenProvider) {
        this.notificationHandler = notificationHandler;
        this.jwtTokenProvider = jwtTokenProvider;
    }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(notificationHandler, "/ws/notifications")
            .setAllowedOriginPatterns("*")
            .addInterceptors(new HandshakeInterceptor() {
                @Override
                public boolean beforeHandshake(ServerHttpRequest request, ServerHttpResponse response,
                                               WebSocketHandler wsHandler, Map<String, Object> attributes) {
                    String token = null;
                    if (request instanceof ServletServerHttpRequest servletRequest) {
                        token = servletRequest.getServletRequest().getParameter("token");
                    }
                    if (token != null) {
                        try {
                            String username = jwtTokenProvider.extractUsername(token);
                            if (username != null && jwtTokenProvider.isTokenValid(token, username)) {
                                attributes.put(WebSocketNotificationHandler.ATTR_USERNAME, username);
                                return true;
                            }
                        } catch (Exception ignored) {
                            // token invalide -> refus ci-dessous
                        }
                    }
                    response.setStatusCode(HttpStatus.UNAUTHORIZED);
                    return false;
                }

                @Override
                public void afterHandshake(ServerHttpRequest request, ServerHttpResponse response,
                                           WebSocketHandler wsHandler, Exception exception) {
                    // rien à faire
                }
            });
    }
}
