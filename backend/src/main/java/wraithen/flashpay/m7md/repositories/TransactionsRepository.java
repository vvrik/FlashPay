package wraithen.flashpay.m7md.repositories;

import org.springframework.data.jpa.repository.JpaRepository;
import wraithen.flashpay.m7md.entities.Transactions;

import java.util.List;

public interface TransactionsRepository extends JpaRepository<Transactions, Long> {

    List<Transactions> findAllBySenderIdOrReceiverIdOrderByCreatedAtDesc(Long senderId, Long receiverId);
}
