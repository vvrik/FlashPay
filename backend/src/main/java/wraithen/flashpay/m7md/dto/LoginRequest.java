package wraithen.flashpay.m7md.dto;

import jakarta.validation.constraints.NotBlank;
import org.springframework.web.bind.annotation.RequestBody;

public record LoginRequest(
        @RequestBody @NotBlank(message = "Email or phone field is required") String emailOrPhone,
            @RequestBody @NotBlank(message = "Password field is required") String password) { }
