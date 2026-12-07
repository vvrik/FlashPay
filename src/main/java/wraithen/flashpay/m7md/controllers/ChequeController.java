package wraithen.flashpay.m7md.controllers;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import wraithen.flashpay.m7md.dto.ChequeProducer;
import wraithen.flashpay.m7md.dto.ChequeRedeemRequest;
import wraithen.flashpay.m7md.dto.ChequeView;
import wraithen.flashpay.m7md.entities.Cheque;
import wraithen.flashpay.m7md.services.ChequeService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/wallet")
public class ChequeController {

    private final ChequeService chequeService;

    public ChequeController(ChequeService chequeService) {
        this.chequeService = chequeService;
    }

    @PostMapping("/cheque")
    public ResponseEntity<Map<String, String>> produce(@AuthenticationPrincipal Long ownerId, @RequestBody @Valid ChequeProducer chequeProducer) {
        Cheque cheque = chequeService.produceCheque(ownerId, chequeProducer);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of("key", cheque.getChequeKey()));
    }

    @PostMapping("/redeem")
    public ResponseEntity<Map<String, String>> redeem(@AuthenticationPrincipal Long receiverId, @RequestBody @Valid ChequeRedeemRequest key) {
        chequeService.useCheque(receiverId, key.key());
        return ResponseEntity.ok()
                .body(Map.of("message", "Successful operation"));
    }

    @GetMapping("/cheques")
    public ResponseEntity<Map<String, List<ChequeView>>> history(@AuthenticationPrincipal Long ownerId) {
        return ResponseEntity.ok(Map.of("result", chequeService.findAllById(ownerId)));
    }

    @PostMapping("/deactivate")
    public ResponseEntity<Map<String, String>> deactivate(@AuthenticationPrincipal Long ownerId, @RequestBody @Valid ChequeRedeemRequest key) {
        var x = chequeService.deactivate(ownerId, key.key());
        return x ?
                ResponseEntity.ok(Map.of("result", "Cheque deactivated!")) :
                ResponseEntity.badRequest()
                        .body(Map.of("result", "Cheque already deactivated or invalid."));
    }


}
