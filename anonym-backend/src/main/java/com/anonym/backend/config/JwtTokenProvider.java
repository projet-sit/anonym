package com.anonym.backend.config;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.function.Function;

/**
 * Utilitaire JWT : génération, validation et extraction de claims.
 * Les tokens d'accès et de rafraîchissement portent un claim {@code type}
 * distinct afin qu'un refresh token ne puisse jamais être utilisé comme access token.
 */
@Service
public class JwtTokenProvider {

    public static final String TOKEN_TYPE_ACCESS = "access";
    public static final String TOKEN_TYPE_REFRESH = "refresh";
    private static final String CLAIM_TYPE = "type";

    private final SecretKey key;
    private final long expiration;
    private final long refreshExpiration;

    public JwtTokenProvider(
            @Value("${jwt.secret}") String secret,
            @Value("${jwt.expiration}") long expiration,
            @Value("${jwt.refresh-expiration}") long refreshExpiration) {
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.expiration = expiration;
        this.refreshExpiration = refreshExpiration;
    }

    public String generateAccessToken(String username) {
        return buildToken(username, TOKEN_TYPE_ACCESS, expiration);
    }

    public String generateRefreshToken(String username) {
        return buildToken(username, TOKEN_TYPE_REFRESH, refreshExpiration);
    }

    private String buildToken(String username, String type, long ttlMillis) {
        long now = System.currentTimeMillis();
        return Jwts.builder()
            // jti unique : garantit que deux tokens émis dans la même seconde diffèrent
            .id(java.util.UUID.randomUUID().toString())
            .subject(username)
            .claim(CLAIM_TYPE, type)
            .issuedAt(new Date(now))
            .expiration(new Date(now + ttlMillis))
            .signWith(key, SignatureAlgorithm.HS256)
            .compact();
    }

    public String extractUsername(String token) {
        return extractClaim(token, Claims::getSubject);
    }

    public Date extractExpiration(String token) {
        return extractClaim(token, Claims::getExpiration);
    }

    public <T> T extractClaim(String token, Function<Claims, T> claimsResolver) {
        final Claims claims = extractAllClaims(token);
        return claimsResolver.apply(claims);
    }

    private Claims extractAllClaims(String token) {
        return Jwts.parser()
            .verifyWith(key)
            .build()
            .parseSignedClaims(token)
            .getPayload();
    }

    public long getRefreshExpiration() {
        return refreshExpiration;
    }

    /** Valide un token d'ACCÈS pour l'utilisateur donné. */
    public boolean isTokenValid(String token, String username) {
        return isTokenValid(token, username, TOKEN_TYPE_ACCESS);
    }

    /** Valide un token de RAFRAÎCHISSEMENT pour l'utilisateur donné. */
    public boolean isRefreshTokenValid(String token, String username) {
        return isTokenValid(token, username, TOKEN_TYPE_REFRESH);
    }

    private boolean isTokenValid(String token, String username, String expectedType) {
        try {
            Claims claims = extractAllClaims(token);
            String type = claims.get(CLAIM_TYPE, String.class);
            return username != null
                && username.equals(claims.getSubject())
                && expectedType.equals(type)
                && claims.getExpiration() != null
                && claims.getExpiration().after(new Date());
        } catch (JwtException | IllegalArgumentException ex) {
            return false;
        }
    }
}
