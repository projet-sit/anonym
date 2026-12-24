package com.anonym.backend.subscription;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Forfait d'abonnement disponible.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SubscriptionPlan {

    private String id;
    private String name;
    private BigDecimal price;
    private String currency;
    private List<String> features;
}
