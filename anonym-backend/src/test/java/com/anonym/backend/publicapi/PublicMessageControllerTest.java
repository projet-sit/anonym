package com.anonym.backend.publicapi;

import com.anonym.backend.anonymouslink.AnonymousLink;
import com.anonym.backend.anonymouslink.AnonymousLinkRepository;
import com.anonym.backend.auth.User;
import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.message.MessageResponse;
import com.anonym.backend.message.MessageService;
import com.anonym.backend.message.SendMessageRequest;
import com.anonym.backend.user.profile.UserProfile;
import com.anonym.backend.user.profile.UserProfileRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.ResponseEntity;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PublicMessageControllerTest {

    @Mock AnonymousLinkRepository linkRepository;
    @Mock UserRepository userRepository;
    @Mock UserProfileRepository profileRepository;
    @Mock MessageService messageService;
    @Mock HttpServletRequest request;

    @InjectMocks PublicMessageController controller;

    @Test
    void publicProfileContainsOnlyApprovedPublicFields() {
        UUID id = UUID.randomUUID();
        User user = new User();
        user.setId(id);
        user.setUsername("alice");
        user.setEmail("private@example.com");
        AnonymousLink link = new AnonymousLink();
        link.setUser(user);
        link.setIsActive(true);
        UserProfile profile = new UserProfile();
        profile.setUser(user);
        profile.setDisplayName("Alice publique");
        profile.setAvatarUrl("https://cdn.example/avatar.png");
        profile.setBiography("Une bio publique");
        when(userRepository.findByUsername("alice")).thenReturn(Optional.of(user));
        when(linkRepository.findByUserId(id)).thenReturn(Optional.of(link));
        when(profileRepository.findByUserId(id)).thenReturn(Optional.of(profile));

        ResponseEntity<PublicMessageController.PublicProfile> result = controller.getPublicProfile("alice");

        assertThat(result.getBody()).isNotNull();
        assertThat(result.getBody().username()).isEqualTo("alice");
        assertThat(result.getBody().displayName()).isEqualTo("Alice publique");
        assertThat(result.getBody().avatarUrl()).isEqualTo("https://cdn.example/avatar.png");
        assertThat(result.getBody().biography()).isEqualTo("Une bio publique");
        assertThat(result.getBody().isActive()).isTrue();
        assertThat(result.getBody().toString()).doesNotContain("private@example.com");
    }

    @Test
    void usernameIdentifierResolvesToTechnicalTokenBeforeSending() {
        UUID id = UUID.randomUUID();
        User user = new User();
        user.setId(id);
        user.setUsername("alice");
        AnonymousLink link = new AnonymousLink();
        link.setUser(user);
        link.setPublicToken("alice-legacy-token");
        when(linkRepository.findByPublicTokenWithUser("alice")).thenReturn(Optional.empty());
        when(userRepository.findByUsername("alice")).thenReturn(Optional.of(user));
        when(linkRepository.findByUserId(id)).thenReturn(Optional.of(link));
        when(messageService.sendMessage(anyString(), any(SendMessageRequest.class), anyString())).thenReturn(new MessageResponse(UUID.randomUUID(), "hello", null, false, null, null));
        when(request.getRemoteAddr()).thenReturn("127.0.0.1");

        controller.sendMessage("alice", new SendMessageRequest("hello", null), request);

        ArgumentCaptor<String> identifier = ArgumentCaptor.forClass(String.class);
        verify(messageService).sendMessage(identifier.capture(), any(SendMessageRequest.class), anyString());
        assertThat(identifier.getValue()).isEqualTo("alice-legacy-token");
    }
}
