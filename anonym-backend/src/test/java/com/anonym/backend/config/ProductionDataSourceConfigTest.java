package com.anonym.backend.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class ProductionDataSourceConfigTest {

    @Test
    void normalizesNeonUrlWithoutExposingCredentialsInJdbcUrl() {
        String url = "postgresql://neondb_owner:secret@ep-example-pooler.us-east-2.aws.neon.tech/neondb?sslmode=require";

        assertThat(ProductionDataSourceConfig.toJdbcUrl(url))
            .isEqualTo("jdbc:postgresql://ep-example-pooler.us-east-2.aws.neon.tech/neondb?sslmode=require")
            .doesNotContain("secret")
            .doesNotContain("neondb_owner:");
    }

    @Test
    void preservesAlreadyJdbcUrl() {
        String url = "jdbc:postgresql://localhost:5432/anonym_db";

        assertThat(ProductionDataSourceConfig.toJdbcUrl(url)).isEqualTo(url);
    }
}
