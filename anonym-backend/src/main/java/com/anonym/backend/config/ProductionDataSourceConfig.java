package com.anonym.backend.config;

import com.zaxxer.hikari.HikariDataSource;
import java.net.URI;
import org.springframework.boot.autoconfigure.jdbc.DataSourceProperties;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

/**
 * Adapts Neon's libpq URL format to the JDBC URL format used by the PostgreSQL driver.
 * Neon exposes postgresql://user:password@host/database; JDBC needs
 * jdbc:postgresql://host/database while credentials are supplied separately.
 */
@Configuration
@Profile("prod")
public class ProductionDataSourceConfig {

    @Bean
    @ConfigurationProperties("spring.datasource.hikari")
    public HikariDataSource dataSource(DataSourceProperties properties) {
        properties.setUrl(toJdbcUrl(properties.getUrl()));
        return properties.initializeDataSourceBuilder()
            .type(HikariDataSource.class)
            .build();
    }

    static String toJdbcUrl(String url) {
        if (url == null || url.isBlank() || url.startsWith("jdbc:")) {
            return url;
        }
        try {
            URI parsed = URI.create(url);
            if (!"postgresql".equalsIgnoreCase(parsed.getScheme()) || parsed.getHost() == null) {
                return url;
            }
            StringBuilder jdbcUrl = new StringBuilder("jdbc:postgresql://")
                .append(parsed.getHost());
            if (parsed.getPort() > 0) {
                jdbcUrl.append(':').append(parsed.getPort());
            }
            if (parsed.getRawPath() != null) {
                jdbcUrl.append(parsed.getRawPath());
            }
            if (parsed.getRawQuery() != null && !parsed.getRawQuery().isBlank()) {
                jdbcUrl.append('?').append(parsed.getRawQuery());
            }
            return jdbcUrl.toString();
        } catch (IllegalArgumentException ignored) {
            return url;
        }
    }
}
