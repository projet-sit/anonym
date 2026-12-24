package com.anonym.backend.user.settings;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.UUID;

@RestController
@RequiredArgsConstructor
@RequestMapping("/users/me/settings")
public class SettingsController {

    private final UserRepository userRepository;
    private final UserSettingsRepository settingsRepository;
    private final ObjectMapper objectMapper;

    @GetMapping
    public SettingsResponse get(@AuthenticationPrincipal UserDetails details) {
        UserSettings settings = settings(details);
        return response(settings);
    }

    @PatchMapping
    public SettingsResponse update(@AuthenticationPrincipal UserDetails details,
                                   @Valid @RequestBody SettingsUpdateRequest request) {
        UserSettings settings = settings(details);
        if (request.getTheme() != null) settings.setTheme(request.getTheme());
        if (request.getNotificationPreferences() != null) settings.setNotificationPreferences(json(request.getNotificationPreferences()));
        if (request.getPrivacyPreferences() != null) settings.setPrivacyPreferences(json(request.getPrivacyPreferences()));
        return response(settingsRepository.save(settings));
    }

    private UserSettings settings(UserDetails details) {
        User user = userRepository.findByUsername(details.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND));
        return settingsRepository.findByUserId(user.getId())
            .orElseThrow(() -> new BusinessException("Paramètres non trouvés", HttpStatus.NOT_FOUND));
    }

    private SettingsResponse response(UserSettings settings) {
        try {
            return new SettingsResponse(settings.getTheme(), objectMapper.readTree(settings.getNotificationPreferences()), objectMapper.readTree(settings.getPrivacyPreferences()));
        } catch (JsonProcessingException exception) {
            throw new BusinessException("Paramètres invalides", HttpStatus.INTERNAL_SERVER_ERROR, "INVALID_SETTINGS");
        }
    }

    private String json(Map<String, Boolean> values) {
        try { return objectMapper.writeValueAsString(values); }
        catch (JsonProcessingException exception) { throw new BusinessException("Paramètres invalides", HttpStatus.BAD_REQUEST, "INVALID_SETTINGS"); }
    }

    public record SettingsResponse(String theme, JsonNode notificationPreferences, JsonNode privacyPreferences) {}

    @Data
    public static class SettingsUpdateRequest {
        @Pattern(regexp = "light|dark|system", message = "Le thème doit être light, dark ou system")
        private String theme;
        private Map<String, Boolean> notificationPreferences;
        private Map<String, Boolean> privacyPreferences;
    }
}
