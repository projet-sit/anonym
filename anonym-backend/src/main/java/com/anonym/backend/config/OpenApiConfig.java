package com.anonym.backend.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Configuration OpenAPI / Swagger pour la documentation de l'API.
 */
@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI anonymOpenAPI() {
        Components components = new Components();
        components.addSecuritySchemes("bearerAuth", new SecurityScheme()
            .type(SecurityScheme.Type.HTTP)
            .scheme("bearer")
            .bearerFormat("JWT")
            .description("JWT Authorization header using the Bearer scheme"));

        return new OpenAPI()
            .info(new Info()
                .title("ANONYM API")
                .version("1.0")
                .description("API REST pour l'application de messagerie anonyme ANONYM"))
            .addSecurityItem(new SecurityRequirement().addList("bearerAuth"))
            .components(components);
    }
}
