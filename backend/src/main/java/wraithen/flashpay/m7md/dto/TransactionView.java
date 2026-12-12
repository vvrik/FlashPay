package wraithen.flashpay.m7md.dto;

import wraithen.flashpay.m7md.entities.Client;
import wraithen.flashpay.m7md.entities.Transactions;

import java.time.Instant;

public record TransactionView(
        Long id,
        String type,
        String direction,
        String amount,
        String counterpartName,
        Instant createdAt
) {
    public static TransactionView from(Transactions t, Long myId) {
        boolean out = t.getSender() != null && t.getSender().getId().equals(myId);
        Client other = out ? t.getReceiver() : t.getSender();
        String name = other == null ? null : other.getFirstName() + " " + other.getLastName();

        return new TransactionView(
                t.getId(),
                t.getType().name(),
                out ? "OUT" : "IN",
                t.getAmount().toPlainString(),
                name,
                t.getCreatedAt());
    }
}
