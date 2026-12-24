package com.anonym.backend.auth;

import com.anonym.backend.auth.dto.*;
import com.anonym.backend.user.sessions.UserSessionRepository;
import jakarta.validation.Valid;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

/**
 * Contrôleur d'authentification.
 */
@RestController
@RequestMapping("/auth")
public class AuthController {

    private final AuthService authService;
    private final boolean secureCookie;
    private final String sameSite;

    public AuthController(AuthService authService,
                          @org.springframework.beans.factory.annotation.Value("${app.auth-cookie.secure:false}") boolean secureCookie,
                          @org.springframework.beans.factory.annotation.Value("${app.auth-cookie.same-site:Lax}") String sameSite) {
        this.authService = authService;
        this.secureCookie = secureCookie;
        this.sameSite = sameSite;
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.register(request);
        return withRefreshCookie(response);
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.login(request);
        return withRefreshCookie(response);
    }

    @PostMapping("/refresh")
    public ResponseEntity<AuthResponse> refresh(@RequestBody(required = false) RefreshTokenRequest request,
                                                HttpServletRequest httpRequest) {
        AuthResponse response = authService.refresh(resolveRefreshToken(request, httpRequest));
        return withRefreshCookie(response);
    }

    @PostMapping("/logout")
    public ResponseEntity<MessageResponse> logout(@RequestBody(required = false) RefreshTokenRequest request,
                                                  HttpServletRequest httpRequest) {
        authService.logout(resolveRefreshToken(request, httpRequest));
        return ResponseEntity.ok().header(HttpHeaders.SET_COOKIE, clearRefreshCookie().toString())
            .body(new MessageResponse("Déconnecté avec succès"));
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<MessageResponse> forgotPassword(@Valid @RequestBody ForgotPasswordRequest request) {
        authService.forgotPassword(request);
        return ResponseEntity.ok(new MessageResponse("Si l'email existe, un lien de réinitialisation a été envoyé"));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<MessageResponse> resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        authService.resetPassword(request);
        return ResponseEntity.ok(new MessageResponse("Mot de passe réinitialisé"));
    }

    @PostMapping("/change-password")
    public ResponseEntity<MessageResponse> changePassword(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ChangePasswordRequest request) {
        authService.changePassword(userDetails.getUsername(), request);
        return ResponseEntity.ok(new MessageResponse("Mot de passe mis à jour"));
    }

    @DeleteMapping("/me")
    public ResponseEntity<MessageResponse> deleteAccount(@AuthenticationPrincipal UserDetails userDetails) {
        authService.deleteAccount(userDetails.getUsername());
        return ResponseEntity.ok(new MessageResponse("Compte supprimé"));
    }

    private ResponseEntity<AuthResponse> withRefreshCookie(AuthResponse response) {
        return ResponseEntity.ok()
            .header(HttpHeaders.SET_COOKIE, refreshCookie(response.getRefreshToken()).toString())
            .body(response);
    }

    private String resolveRefreshToken(RefreshTokenRequest request, HttpServletRequest httpRequest) {
        if (request != null && request.getRefreshToken() != null && !request.getRefreshToken().isBlank()) {
            return request.getRefreshToken();
        }
        if (httpRequest.getCookies() != null) {
            for (Cookie cookie : httpRequest.getCookies()) {
                if ("anonym_refresh".equals(cookie.getName())) return cookie.getValue();
            }
        }
        throw new com.anonym.backend.common.BusinessException("Refresh token invalide", org.springframework.http.HttpStatus.UNAUTHORIZED, "INVALID_REFRESH");
    }

    private ResponseCookie refreshCookie(String value) {
        return ResponseCookie.from("anonym_refresh", value)
            .httpOnly(true).secure(secureCookie).sameSite(sameSite).path("/api/v1/auth")
            .maxAge(java.time.Duration.ofDays(7)).build();
    }

    private ResponseCookie clearRefreshCookie() {
        return ResponseCookie.from("anonym_refresh", "")
            .httpOnly(true).secure(secureCookie).sameSite(sameSite).path("/api/v1/auth")
            .maxAge(java.time.Duration.ZERO).build();
    }
}
