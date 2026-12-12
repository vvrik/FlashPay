package wraithen.flashpay.m7md.exceptions.types;

import wraithen.flashpay.m7md.exceptions.ElementExistsException;

public class InvalidEditException extends ElementExistsException {

    public InvalidEditException(String message) {
        super(message);
    }
}
