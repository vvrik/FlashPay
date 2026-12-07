package wraithen.flashpay.m7md.controllers;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import wraithen.flashpay.m7md.dto.EditingRequest;
import wraithen.flashpay.m7md.entities.ClientViewer;
import wraithen.flashpay.m7md.services.ClientService;

import java.util.Map;

@RestController
@RequestMapping("/api")
public class ClientController {

    private final ClientService clientService;

    public ClientController(ClientService clientService) {
        this.clientService = clientService;
    }

    @GetMapping("/me")
    public ClientViewer me(@AuthenticationPrincipal Long clientId) {
        return ClientViewer.fromClient(clientService.getById(clientId));
    }

    @PostMapping("/edit")
    public ResponseEntity<Map<String, String>> edit(
            @AuthenticationPrincipal Long clientId,
            @Valid @RequestBody EditingRequest request) {
        clientService.editData(clientId, request.what(), request.value(), request.current());
        return ResponseEntity.ok(Map.of("message", request.what() + " has been changed!"));
    }

}
