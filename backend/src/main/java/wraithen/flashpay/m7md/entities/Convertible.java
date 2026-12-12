package wraithen.flashpay.m7md.entities;

public interface Convertible<S> { //S = Standard

    void withdraw(S x);
    void deposit(S x);

}