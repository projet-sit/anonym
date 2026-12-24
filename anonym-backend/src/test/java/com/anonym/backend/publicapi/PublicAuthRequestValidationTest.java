package com.anonym.backend.publicapi;

import com.anonym.backend.auth.dto.RegisterRequest;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class PublicAuthRequestValidationTest {

    private static Validator validator;

    @BeforeAll
    static void setUpValidator() {
        validator = Validation.buildDefaultValidatorFactory().getValidator();
    }

    @Test
    void registrationOnlyNeedsUsernameAndNonEmptyPassword() {
        RegisterRequest request = new RegisterRequest();
        request.setUsername("alice");
        request.setPassword("a");

        assertThat(validator.validate(request)).isEmpty();
    }
}
