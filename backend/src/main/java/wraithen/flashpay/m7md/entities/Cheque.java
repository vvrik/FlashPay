package wraithen.flashpay.m7md.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;

@Entity
@NoArgsConstructor
@Getter
@Setter
@Table(name = "cheques")
public class Cheque {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @JoinColumn(nullable = false, updatable = false, name = "owner_id")
    @ManyToOne(fetch = FetchType.LAZY)
    private Client owner;

    @Column(unique = true, nullable = false, updatable = false)
    private String chequeKey;

    @Column(nullable = false, updatable = false, precision = 19, scale = 2)
    private BigDecimal value;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private OperationStatus status = OperationStatus.VALID; //updateable


    @Column(nullable = false, updatable = false)
    private Instant createdAt;


    public enum OperationStatus {
        VALID,
        INVALID //used or removed :)
    }

    @PrePersist
    void onCreate() {
        this.createdAt = Instant.now();
    }


}
