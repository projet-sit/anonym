package com.anonym.backend.profile;

import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import jakarta.validation.Valid;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

/**
 * Contr\u00f4leur REST pour la gestion des profils et des liens anonymes publics.
 */
@RestController
@RequiredArgsConstructor
public class ProfileController {

    private final ProfileService profileService;
    private final UserRepository userRepository;

    @GetMapping("/users/me")
    public ResponseEntity<ProfileResponse> getMyProfile(@AuthenticationPrincipal UserDetails userDetails) {
        UUID userId = resolveUserId(userDetails);
        return ResponseEntity.ok(profileService.getProfile(userId));
    }

    @PutMapping("/users/me")
    public ResponseEntity<ProfileResponse> updateMyProfile(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody UpdateProfileRequest request) {
        UUID userId = resolveUserId(userDetails);
        return ResponseEntity.ok(profileService.updateProfile(userId, request));
    }

    @GetMapping("/anonymous-links/me")
    public ResponseEntity<PublicLinkResponse> getMyPublicLink(@AuthenticationPrincipal UserDetails userDetails) {
        UUID userId = resolveUserId(userDetails);
        return ResponseEntity.ok(profileService.getPublicLink(userId));
    }

    @PatchMapping("/anonymous-links/status")
    public ResponseEntity<PublicLinkResponse> toggleLinkStatus(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ToggleLinkStatusRequest request) {
        UUID userId = resolveUserId(userDetails);
        return ResponseEntity.ok(profileService.toggleLinkStatus(userId, request.isActive()));
    }

    private UUID resolveUserId(UserDetails userDetails) {
        User user = userRepository.findByUsername(userDetails.getUsername())
                .orElseThrow(() -> new BusinessException("Utilisateur non trouv\u00e9", HttpStatus.NOT_FOUND));
        return user.getId();
    }
}
