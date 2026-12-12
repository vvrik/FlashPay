package wraithen.flashpay.m7md.services;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import wraithen.flashpay.m7md.dto.ChequeProducer;
import wraithen.flashpay.m7md.dto.ChequeView;
import wraithen.flashpay.m7md.entities.Cheque;
import wraithen.flashpay.m7md.entities.Client;
import wraithen.flashpay.m7md.entities.Transactions;
import wraithen.flashpay.m7md.exceptions.types.AccountNotFoundException;
import wraithen.flashpay.m7md.exceptions.types.ChequeErrorException;
import wraithen.flashpay.m7md.other.Helper;
import wraithen.flashpay.m7md.repositories.ChequeRepository;
import wraithen.flashpay.m7md.repositories.ClientRepository;
import wraithen.flashpay.m7md.repositories.TransactionsRepository;

import java.util.List;

@Service
public class ChequeService {

    private final ChequeRepository chequeRepository;
    private final TransactionsRepository transactionsRepository;
    private final ClientRepository clientRepository;

    public ChequeService(ChequeRepository chequeRepository,
                         TransactionsRepository transactionsRepository, ClientRepository clientRepository) {
        this.chequeRepository = chequeRepository;
        this.clientRepository = clientRepository;
        this.transactionsRepository = transactionsRepository;
    }

    @Transactional
    public Cheque produceCheque(Long ownerId, ChequeProducer chequeProducer) {
        Client owner = clientRepository.findById(ownerId)
                .orElseThrow(() -> new AccountNotFoundException("Account not found"));
        if((chequeProducer.amount().compareTo(Transactions.MIN_AMOUNT) < 0) || (chequeProducer.amount().compareTo(Transactions.MAX_AMOUNT) > 0)) {
            throw new ChequeErrorException("INVALID_NUMBER", "Amount must be greater than 5 and less than 60,000 EGP");
        }
        if(!owner.hasEnough(chequeProducer.amount())) {
            throw new ChequeErrorException("NOT_ENOUGH_BALANCE", "You don't have enough balance");
        }

        owner.withdraw(chequeProducer.amount());
        String chequeStr = Helper.generateCheque();
        Cheque cheque = new Cheque();
        cheque.setOwner(owner);
        cheque.setValue(chequeProducer.amount());
        cheque.setChequeKey(chequeStr);
        return chequeRepository.save(cheque);
    }

    @Transactional
    public boolean useCheque(Long receiverId, String key) {
        Client receiver = clientRepository.findById(receiverId)
                .orElseThrow(() -> new AccountNotFoundException("Account not found"));

        Cheque cheque = chequeRepository.findByChequeKey(key)
                .orElseThrow(() -> new ChequeErrorException("CHEQUE_NOT_EXISTS", "Cheque not found"));
        if(cheque.getOwner().getId().equals(receiverId)) {
            throw new ChequeErrorException("SELF_USING_ERROR", "You can't redeem your cheque");
        }
        receiver.deposit(cheque.getValue());
        transactionsRepository.save(new Transactions(cheque.getOwner(), receiver, cheque.getValue(), Transactions.Type.CHEQUE));
        chequeRepository.delete(cheque);
        return true;
    }

    @Transactional
    public boolean deactivate(Long ownerId, String key) {
        Cheque cheque = chequeRepository.findByChequeKey(key).orElse(null);
        if(cheque == null || !cheque.getOwner().getId().equals(ownerId)) return false;
        cheque.getOwner().deposit(cheque.getValue());
        chequeRepository.delete(cheque);
        return true;
    }

    @Transactional(readOnly = true)
    public List<ChequeView> findAllById(Long id) {
        return chequeRepository.findAllByOwnerId(id)
                .stream().map(ChequeView::from).toList();
    }

}
