package wraithen.flashpay.m7md.exceptions.types;

import wraithen.flashpay.m7md.exceptions.ElementExistsException;

public class AccountNotFoundException extends ElementExistsException {

    public AccountNotFoundException(String message) {
        super(message);
    }
}
