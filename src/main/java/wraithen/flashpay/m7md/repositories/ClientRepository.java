package wraithen.flashpay.m7md.repositories;

import wraithen.flashpay.m7md.entities.Client;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ClientRepository extends JpaRepository<Client, Long> {

    Optional<Client> findByPhone(final String phone);
    Optional<Client> findByEmailIgnoreCase(final String email);

    boolean existsByPhone(final String phone);
    boolean existsByEmailIgnoreCase(final String email);

}
