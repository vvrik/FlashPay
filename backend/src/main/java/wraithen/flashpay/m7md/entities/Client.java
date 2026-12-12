package wraithen.flashpay.m7md.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity //mark this class as Spring entity
@Table(name = "clients") //make a table in our database called clients
@Getter //make getters automatically for our attributes.
@Setter //make setters automatically for our attributes.
@NoArgsConstructor //make a constructor with no args: public Client() {}
public class Client implements Convertible<BigDecimal> {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String firstName;

    @Column(nullable = false)
    private String lastName;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(nullable = false, unique = true, length = 11)
    private String phone;

    @Column(nullable = false)
    private String password;

    @Column(nullable = false)
    private BigDecimal balance = BigDecimal.valueOf(500);

    public void addMoney(BigDecimal x) {
        if(!(x.compareTo(BigDecimal.ZERO) < 0))
            this.balance = balance.add(x);
    }

    public boolean hasEnough(BigDecimal x) {
        return balance.compareTo(x) >= 0;
    }

    public void removeMoney(BigDecimal x) {
        if(hasEnough(x))
            this.balance = balance.subtract(x);
    }

    @Override
    public void withdraw(BigDecimal x) {
        removeMoney(x);
    }

    @Override
    public void deposit(BigDecimal x) {
        addMoney(x);
    }
}
