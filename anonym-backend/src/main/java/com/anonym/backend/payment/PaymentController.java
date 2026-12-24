package com.anonym.backend.payment;

import com.anonym.backend.auth.UserRepository;
import com.anonym.backend.common.BusinessException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import jakarta.validation.Valid;
import java.util.UUID;

/**
 * Contrôleur REST des paiements.
 */
@RestController
@RequestMapping("/payments")
public class PaymentController {

    private final PaymentService paymentService;
    private final UserRepository userRepository;

    public PaymentController(PaymentService paymentService,
                             UserRepository userRepository) {
        this.paymentService = paymentService;
        this.userRepository = userRepository;
    }

    /**
     * Initialise un paiement pour l'utilisateur authentifié.
     */
    @PostMapping("/initiate")
    public ResponseEntity<PaymentInitiateResponse> initiate(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody PaymentInitiateRequest request) {
        UUID userId = resolveUserId(userDetails);
        PaymentInitiateResponse response = paymentService.initiatePayment(userId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    /**
     * Consulte le statut d'un paiement via sa référence de transaction.
     */
    @GetMapping("/{reference}/status")
    public ResponseEntity<PaymentStatusResponse> status(@PathVariable String reference) {
        PaymentStatusResponse response = paymentService.verifyPayment(reference);
        return ResponseEntity.ok(response);
    }

    /**
     * Liste les transactions de paiement de l'utilisateur authentifié.
     */
    @GetMapping
    public ResponseEntity<Page<PaymentTransactionResponse>> list(
            @AuthenticationPrincipal UserDetails userDetails,
            @PageableDefault(size = 20) Pageable pageable) {
        UUID userId = resolveUserId(userDetails);
        Page<PaymentTransactionResponse> transactions = paymentService.getUserTransactions(userId, pageable);
        return ResponseEntity.ok(transactions);
    }

    private UUID resolveUserId(UserDetails userDetails) {
        return userRepository.findByUsername(userDetails.getUsername())
            .orElseThrow(() -> new BusinessException("Utilisateur non trouvé", HttpStatus.NOT_FOUND, "USER_NOT_FOUND"))
            .getId();
    }
}
