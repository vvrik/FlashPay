package wraithen.flashpay.m7md.exceptions.types;

import wraithen.flashpay.m7md.exceptions.ElementExistsException;

public class PhoneExistsException extends ElementExistsException {

    public PhoneExistsException(String message) {
        super(message);
    }
}
