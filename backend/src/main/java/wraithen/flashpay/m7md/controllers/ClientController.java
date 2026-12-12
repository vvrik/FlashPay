package wraithen.flashpay.m7md.controllers;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import wraithen.flashpay.m7md.dto.EditingRequest;
import wraithen.flashpay.m7md.entities.ClientViewer;
import wraithen.flashpay.m7md.services.ChequeService;
import wraithen.flashpay.m7md.services.ClientService;
import wraithen.flashpay.m7md.services.TransactionsService;

import java.util.Map;

@RestController
@RequestMapping("/api")
public class ClientController {

    private final ClientService clientService;
    private final ChequeService chequeService;
    private final TransactionsService transactionsService;

    public ClientController(ClientService clientService,
                            ChequeService chequeService,
                            TransactionsService transactionsService) {
        this.clientService = clientService;
        this.chequeService = chequeService;
        this.transactionsService = transactionsService;
    }

    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> me(@AuthenticationPrincipal Long clientId) {
        ClientViewer viewer = ClientViewer.fromClient(clientService.getById(clientId));
        var chList = chequeService.findAllById(clientId);
        if(chList != null)
            viewer.setTotalCheques(chList.size());
        var tcList = transactionsService.history(clientId);
        if(tcList != null)
            viewer.setTotalTransactions(tcList.size());
        return ResponseEntity.ok(Map.of(
                "viewer", viewer
        ));
    }

    @PostMapping("/edit")
    public ResponseEntity<Map<String, String>> edit(
            @AuthenticationPrincipal Long clientId,
            @Valid @RequestBody EditingRequest request) {
        clientService.editData(clientId, request.what(), request.value(), request.current());
        return ResponseEntity.ok(Map.of("message", request.what() + " has been changed!"));
    }

}
