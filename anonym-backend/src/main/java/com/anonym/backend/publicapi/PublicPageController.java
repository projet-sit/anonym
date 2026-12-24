package com.anonym.backend.publicapi;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

/**
 * Contrôleur pour servir la page web publique d'envoi de message anonyme.
 * Les URLs sont du type /u/{publicToken} pour correspondre aux liens partagés.
 */
@Controller
public class PublicPageController {

    @GetMapping("/u/{publicToken}")
    public String sendMessagePage(@PathVariable String publicToken, org.springframework.ui.Model model) {
        model.addAttribute("token", publicToken);
        return "forward:/public-message.html?token=" + publicToken;
    }
}
