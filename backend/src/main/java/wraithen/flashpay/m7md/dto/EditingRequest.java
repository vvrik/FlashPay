package wraithen.flashpay.m7md.dto;

import jakarta.validation.constraints.NotBlank;

public record EditingRequest(
        @NotBlank(message = "Value is required")  String value,
        @NotBlank(message = "Field is required")  String what, String current) {}
