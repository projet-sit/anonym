package com.anonym.backend.config;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication(scanBasePackages = {"com.anonym.backend"})
@EnableJpaRepositories(basePackages = {"com.anonym.backend"})
@EntityScan(basePackages = {"com.anonym.backend"})
@EnableJpaAuditing
@EnableScheduling
public class AnonymBackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(AnonymBackendApplication.class, args);
    }
}
