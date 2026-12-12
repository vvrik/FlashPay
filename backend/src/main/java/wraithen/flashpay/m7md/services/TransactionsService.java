package wraithen.flashpay.m7md.services;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import wraithen.flashpay.m7md.dto.TransactionView;
import wraithen.flashpay.m7md.entities.Client;
import wraithen.flashpay.m7md.entities.Transactions;
import wraithen.flashpay.m7md.exceptions.types.InvalidTransferException;
import wraithen.flashpay.m7md.repositories.ClientRepository;
import wraithen.flashpay.m7md.repositories.TransactionsRepository;

import java.math.BigDecimal;
import java.util.List;

@Service
public class TransactionsService {

    private final ClientRepository clientRepository;
    private final TransactionsRepository transactionsRepository;

    public TransactionsService(ClientRepository clientRepository,
                               TransactionsRepository transactionsRepository) {
        this.clientRepository = clientRepository;
        this.transactionsRepository = transactionsRepository;
    }

    @Transactional
    public void transfer(Long senderId, String receiverPhoneOrEmail, BigDecimal amount) {
        if((amount.compareTo(Transactions.MIN_AMOUNT) < 0) || amount.compareTo(Transactions.MAX_AMOUNT) > 0) {
            throw new InvalidTransferException("Amount must be greater than 5 and less than 60,000 EGP");
        }
        Client sender = clientRepository.findById(senderId)
                .orElseThrow(() -> new InvalidTransferException("Sender not found"));
        Client receiver = (receiverPhoneOrEmail.contains("@") ?
                clientRepository.findByEmailIgnoreCase(receiverPhoneOrEmail) :
                    clientRepository.findByPhone(receiverPhoneOrEmail))
                .orElseThrow(() -> new InvalidTransferException("Account receiver not found."));

        if(sender.getId().equals(receiver.getId())) {
            throw new InvalidTransferException("You can't transfer money to yourself");
        }
        if(!sender.hasEnough(amount)) {
            throw new InvalidTransferException("You don't have enough balance");
        }

        receiver.deposit(amount);
        sender.withdraw(amount);
        transactionsRepository.save(new Transactions(sender, receiver, amount, Transactions.Type.TRANSFER));
    }

    @Transactional(readOnly = true)
    public List<TransactionView> history(Long id) {
        return transactionsRepository
                .findAllBySenderIdOrReceiverIdOrderByCreatedAtDesc(id, id)
                .stream().map(t -> TransactionView.from(t, id)).toList();
    }

}
