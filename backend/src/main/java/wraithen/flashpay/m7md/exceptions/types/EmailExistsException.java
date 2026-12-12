package wraithen.flashpay.m7md.exceptions.types;

import wraithen.flashpay.m7md.exceptions.ElementExistsException;

public class EmailExistsException extends ElementExistsException {

    public EmailExistsException(String message) {
        super(message);
    }
}
