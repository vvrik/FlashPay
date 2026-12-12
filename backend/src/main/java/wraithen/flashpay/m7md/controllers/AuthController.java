package wraithen.flashpay.m7md.controllers;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import wraithen.flashpay.m7md.dto.AuthResponse;
import wraithen.flashpay.m7md.dto.LoginRequest;
import wraithen.flashpay.m7md.dto.RegisterRequest;
import wraithen.flashpay.m7md.entities.Client;
import wraithen.flashpay.m7md.entities.ClientViewer;
import wraithen.flashpay.m7md.services.ChequeService;
import wraithen.flashpay.m7md.services.ClientService;
import wraithen.flashpay.m7md.services.JwtService;
import wraithen.flashpay.m7md.services.TransactionsService;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final ClientService clientService;
    private final JwtService jwtService;
    private final ChequeService chequeService;
    private final TransactionsService transactionsService;

    public AuthController(final ClientService clientService, final JwtService service,
                          final ChequeService chequeService,
                          final TransactionsService transactionsService) {
        this.clientService = clientService;
        this.jwtService = service;
        this.chequeService = chequeService;
        this.transactionsService = transactionsService;
    }

    @PostMapping("/register")
    public ResponseEntity<ClientViewer> register(@Valid @RequestBody RegisterRequest request) {
        Client client = clientService.register(request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                    .body(ClientViewer.fromClient(client));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        Client client = clientService.login(request);
        String token = jwtService.generateToken(client.getId());
        var viewer = ClientViewer.fromClient(client);
        var tcList = transactionsService.history(client.getId());
        if(tcList != null)
            viewer.setTotalTransactions(tcList.size());
        var chqList = chequeService.findAllById(client.getId());
        if(chqList != null)
            viewer.setTotalCheques(chqList.size());
        return ResponseEntity.ok(new AuthResponse(token, viewer));
    }

}
