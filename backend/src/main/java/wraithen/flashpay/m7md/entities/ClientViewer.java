package wraithen.flashpay.m7md.entities;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Getter
@AllArgsConstructor
public class ClientViewer {
    private String firstName;
    private String lastName;
    private String email;
    private String phone;
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private BigDecimal balance;
    @Setter
	private int totalCheques;
    @Setter
	private int totalTransactions;

    public static ClientViewer fromClient(final Client client) {
        return new ClientViewer(client.getFirstName(),
                client.getLastName(), client.getEmail(), client.getPhone(), client.getBalance(), 0, 0);
    }


}