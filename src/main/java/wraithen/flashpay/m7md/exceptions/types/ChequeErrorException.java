package wraithen.flashpay.m7md.exceptions.types;

public class ChequeErrorException extends RuntimeException {

    private String code;

    public ChequeErrorException(String code, String message) {
        super(message);
        this.code = code;
    }

    public String getCode() {
        return code;
    }
}
