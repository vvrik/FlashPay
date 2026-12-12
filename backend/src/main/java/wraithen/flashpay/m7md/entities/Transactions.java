package wraithen.flashpay.m7md.entities;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "transactions")
public class Transactions {

    public enum Type {
        TRANSFER, DEPOSIT, CHEQUE
    }

    public static final BigDecimal MAX_AMOUNT = new BigDecimal("60000");
    public static final BigDecimal MIN_AMOUNT = new BigDecimal("5");

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "sender_id")
    private Client sender;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "receiver_id", nullable = false)
    private Client receiver;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Type type;

    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    public Transactions(Client sender, Client receiver, BigDecimal amount, Type type) {
        this.sender = sender;
        this.receiver = receiver;
        this.amount = amount;
        this.type = type;
    }


    @PrePersist
    void onCreate() {
        this.createdAt = Instant.now();
    }


}
