package wraithen.flashpay.m7md.services;

import org.springframework.transaction.annotation.Transactional;
import wraithen.flashpay.m7md.Main;
import wraithen.flashpay.m7md.dto.LoginRequest;
import wraithen.flashpay.m7md.dto.RegisterRequest;
import wraithen.flashpay.m7md.entities.Client;
import wraithen.flashpay.m7md.entities.EditType;
import wraithen.flashpay.m7md.exceptions.types.*;
import wraithen.flashpay.m7md.other.Helper;
import wraithen.flashpay.m7md.repositories.ClientRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Service
public class ClientService {
    private final ClientRepository clientRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    public ClientService(final ClientRepository clientRepository) {
        this.clientRepository = clientRepository;
    }

    public List<Client> findAll() {
        return clientRepository.findAll();
    }

    public Client save(final Client client) {
        if(clientRepository.findByEmailIgnoreCase(client.getEmail()).isPresent()) {
            Main.getLogger().warning("An account already exists with email: %s".formatted(client.getEmail()));
            throw new EmailExistsException("Email already exists.");
        } else if (clientRepository.findByPhone(client.getPhone()).isPresent()) {
            throw new PhoneExistsException("Phone Already exists.");
        }
        Main.getLogger().info("New account created with email: %s".formatted(client.getEmail()));
        client.setPassword(passwordEncoder.encode(client.getPassword()));
        return clientRepository.save(client);
    }

    public Client register(final RegisterRequest request) {
        Client client = new Client();
        client.setEmail(request.email());
        client.setPassword(request.password());
        client.setFirstName(request.firstName());
        client.setLastName(request.lastName());
        client.setPhone(request.phone());
        client.addMoney(new BigDecimal("500"));
        return save(client);
    }
    public Client login(final LoginRequest request) {
        String id = request.emailOrPhone().trim();
        Optional<Client> client = id.contains("@") ? clientRepository.findByEmailIgnoreCase(id) : clientRepository.findByPhone(id);
        return client.filter(cli -> passwordEncoder.matches(request.password(), cli.getPassword()))
                .orElseThrow(() -> new InvalidOptionsException("Invalid email/phone or password"));
    }
    public Client getById(final Long id) {
        return clientRepository.findById(id)
                .orElseThrow(() -> new InvalidOptionsException(""));
    }

    @Transactional
    public void editData(Long clientId, String what, String rawValue, String currentPassword) {
        EditType type = EditType.fromString(what);
        if (type == null) throw new InvalidEditException("Unknown field: " + what);

        Client client = clientRepository.findById(clientId)
                .orElseThrow(() -> new AccountNotFoundException("Account not found"));

        String value = rawValue.trim();

        switch (type) {
            case FIRST_NAME -> client.setFirstName(requireName(value));
            case LAST_NAME -> client.setLastName(requireName(value));
            case EMAIL -> {
                String email = value.toLowerCase();
                if (!email.endsWith("@gmail.com"))
                    throw new InvalidEditException("Invalid email address.");
                if (!email.equalsIgnoreCase(client.getEmail())
                        && clientRepository.findByEmailIgnoreCase(email).isPresent())
                    throw new InvalidEditException("This email is already used.");
                client.setEmail(email);
            }

            case PHONE -> {
                if (!Helper.startWith(value, "010", "011", "012", "015"))
                    throw new InvalidEditException("Invalid phone number.");
                if (!value.equals(client.getPhone())
                        && clientRepository.findByPhone(value).isPresent())
                    throw new InvalidEditException("This phone number is already used.");
                client.setPhone(value);
            }

            case PASSWORD -> {
                if (currentPassword == null
                        || !passwordEncoder.matches(currentPassword, client.getPassword()))
                    throw new InvalidEditException("Current password is incorrect.");
                if (rawValue.length() < 6)
                    throw new InvalidEditException("Password must be at least 6 characters.");
                client.setPassword(passwordEncoder.encode(rawValue));
            }
        }
    }
    private String requireName(String v) {
        if (v.isEmpty() || v.length() > 50) throw new InvalidEditException("Invalid name.");
        return v;
    }


}
