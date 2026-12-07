package wraithen.flashpay.m7md.exceptions;

import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import wraithen.flashpay.m7md.exceptions.types.*;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.LinkedHashMap;
import java.util.Map;

@RestControllerAdvice
public class ExceptionsHandler {

    @ExceptionHandler(EmailExistsException.class)
    public ResponseEntity<Map<String, String>> handleEmailExists(EmailExistsException e) {
        return ResponseEntity
                .status(HttpStatus.CONFLICT)
                    .body(Map.of("code", "EMAIL_ALREADY_EXISTS",
                            "message", e.getMessage()));
    }

    @ExceptionHandler(PhoneExistsException.class)
    public ResponseEntity<Map<String, String>> handlePhoneExists(PhoneExistsException e) {
        return ResponseEntity
                .status(HttpStatus.CONFLICT)
                    .body(Map.of("code", "PHONE_ALREADY_EXISTS",
                            "message", e.getMessage()));
    }

    @ExceptionHandler(InvalidOptionsException.class)
    public ResponseEntity<Map<String, String>> handleInvalidOptionsException(InvalidOptionsException e) {
        return ResponseEntity
                .status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("code", "INVALID_ARGUMENTS",
                            "message", e.getMessage()));
    }
    @ExceptionHandler(AccountNotFoundException.class)
    public ResponseEntity<Map<String, String>> handleAccountNotFound(AccountNotFoundException e) {
        return ResponseEntity
                .status(HttpStatus.UNAUTHORIZED).body(Map.of("code", "ACCOUNT_NOT_FOUND",
                        "message", e.getMessage()));
    }

    @ExceptionHandler(InvalidTransferException.class)
    public ResponseEntity<Map<String, String>> handleInvalidTransfer(InvalidTransferException e) {
        return ResponseEntity.badRequest()
                .body(Map.of("code", "ACCOUNT_NOT_EXISTS",
                        "message", e.getMessage()));
    }
    @ExceptionHandler(ChequeErrorException.class)
    public ResponseEntity<Map<String, String>> handleChequeTransfer(ChequeErrorException e) {
        return ResponseEntity.badRequest()
                .body(Map.of("code", e.getCode(),
                        "message", e.getMessage()));
    }
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> handleValidation(MethodArgumentNotValidException e) {
        Map<String, String> fields = new LinkedHashMap<>();
        e.getBindingResult().getFieldErrors()
                .forEach(err -> fields.putIfAbsent(err.getField(), err.getDefaultMessage()));
        return ResponseEntity.badRequest()
                .body(Map.of("code", "VALIDATION_FAILED", "fields", fields));
    }
    @ExceptionHandler(InvalidEditException.class)
    public ResponseEntity<Map<String, String>> handleInvalidEdit(InvalidEditException e) {
        return ResponseEntity.badRequest()
                .body(Map.of("code", "INVALID_EDIT", "message", e.getMessage()));
    }

}
