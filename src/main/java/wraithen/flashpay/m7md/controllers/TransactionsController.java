package wraithen.flashpay.m7md.controllers;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import wraithen.flashpay.m7md.dto.TransactionView;
import wraithen.flashpay.m7md.dto.TransferRequest;
import wraithen.flashpay.m7md.services.TransactionsService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/wallet")
public class TransactionsController {

    private final TransactionsService transactionsService;

    public TransactionsController(TransactionsService transactionsService) {
        this.transactionsService = transactionsService;
    }

    @PostMapping("/transfer")
    public ResponseEntity<Map<String, String>> transfer(@AuthenticationPrincipal Long senderId, @Valid @RequestBody TransferRequest request) {
        transactionsService.transfer(senderId, request.emailOrPhone(), request.amount());
        return ResponseEntity.ok(Map.of("message", "Transfer successful"));
    }

    @GetMapping("/transactions")
    public ResponseEntity<Map<String, List<TransactionView>>> history(@AuthenticationPrincipal Long cliendId) {
        return ResponseEntity.ok(Map.of("result", transactionsService.history(cliendId)));
    }



}
