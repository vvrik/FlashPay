package wraithen.flashpay.m7md.dto;

import jakarta.validation.constraints.NotBlank;

public record ChequeRedeemRequest(@NotBlank(message = "Cheque key is required") String key) {
}
