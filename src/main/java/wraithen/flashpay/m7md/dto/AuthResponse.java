package wraithen.flashpay.m7md.dto;

import wraithen.flashpay.m7md.entities.ClientViewer;

public record AuthResponse(String token, ClientViewer viewer) { }
