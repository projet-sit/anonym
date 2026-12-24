package com.anonym.backend.message;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Requête d'envoi de message anonyme.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SendMessageRequest {

    @NotBlank(message = "Le contenu du message est requis")
    @Size(max = 500, message = "Le message ne doit pas dépasser 500 caractères")
    private String content;

    @Size(max = 100, message = "La signature ne doit pas dépasser 100 caractères")
    private String senderSignature;
}
