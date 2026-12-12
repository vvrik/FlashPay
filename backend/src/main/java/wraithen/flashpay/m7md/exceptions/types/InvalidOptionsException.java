package wraithen.flashpay.m7md.exceptions.types;

import wraithen.flashpay.m7md.exceptions.ElementExistsException;

public class InvalidOptionsException extends ElementExistsException {

    public InvalidOptionsException(String message) {
        super(message);
    }
}
