package wraithen.flashpay.m7md.dto;

import jakarta.validation.constraints.NotBlank;
import org.springframework.web.bind.annotation.RequestBody;

import java.math.BigDecimal;

public record TransferRequest(@RequestBody @NotBlank(message = "Please, enter your email or phone") String emailOrPhone,
                              @RequestBody BigDecimal amount) { }
