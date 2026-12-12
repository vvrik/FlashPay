package wraithen.flashpay.m7md.entities;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.time.Instant;

@Getter
@AllArgsConstructor
public class SenderViewer {
    private String firstName;
    private String lastName;
    private String email;
    private Instant redeemedAt;

    public static ClientViewer fromClient(final Client client) {
        return new ClientViewer(client.getFirstName(),
                client.getLastName(), client.getEmail(), client.getPhone(), client.getBalance(), 0, 0);
    }
}