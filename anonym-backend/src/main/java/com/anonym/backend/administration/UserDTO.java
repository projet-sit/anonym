package com.anonym.backend.administration;

import lombok.Data;

import java.time.Instant;
import java.util.UUID;

/**
 * Read-only user DTO for administration (password excluded).
 */
@Data
public class UserDTO {

    private UUID id;
    private String username;
    private String email;
    private String accountStatus;
    private Boolean emailVerified;
    private Instant createdAt;
}
