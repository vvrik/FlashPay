package wraithen.flashpay.m7md.repositories;

import org.springframework.data.jpa.repository.JpaRepository;
import wraithen.flashpay.m7md.entities.Cheque;

import java.util.List;
import java.util.Optional;

public interface ChequeRepository extends JpaRepository<Cheque, Long> {

    Optional<Cheque> findByChequeKey(String chequeKey);

    List<Cheque> findAllByOwnerId(Long ownerId);

}
