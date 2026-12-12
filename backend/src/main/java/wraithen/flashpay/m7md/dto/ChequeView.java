package wraithen.flashpay.m7md.dto;

import wraithen.flashpay.m7md.entities.Cheque;

import java.time.Instant;

public record ChequeView(Long id, String chequeKey, String value, String status, Instant createdAt) {
    public static ChequeView from(Cheque c) {
        return new ChequeView(c.getId(), c.getChequeKey(),
                c.getValue().toPlainString(), c.getStatus().name(), c.getCreatedAt());
    }
}
