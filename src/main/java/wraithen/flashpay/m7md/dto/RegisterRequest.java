package wraithen.flashpay.m7md.dto;


import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.web.bind.annotation.RequestBody;

public record RegisterRequest(
        @RequestBody @NotBlank(message = "First name is required") String firstName,
            @RequestBody @NotBlank(message = "Last name is required") String lastName,
                @Email(message = "Invalid email") @NotBlank(message = "Email is required") String email,
                    @RequestBody @Size(max = 11) @NotBlank(message = "Phone number is required") String phone,
                        @RequestBody @NotBlank(message = "Password is required") @Size(min = 6) String password) { }
