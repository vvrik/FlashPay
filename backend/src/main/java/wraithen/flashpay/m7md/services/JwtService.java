package wraithen.flashpay.m7md.services;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;

@Service
public class JwtService {

    private final SecretKey key;
    private final long expire;

    public JwtService(@Value("${jwt.secret}") String secret, @Value("${jwt.expiration-minutes}") long expire) {
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.expire = expire;
    }

    public String generateToken(Long id) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(String.valueOf(id))
                    .issuedAt(Date.from(now))
                        .expiration(Date.from(now.plus(expire, ChronoUnit.MINUTES)))
                            .signWith(key).compact();
    }

    public Long extractId(String token) {
        Claims claims = Jwts.parser()
                .verifyWith(key).build().parseSignedClaims(token).getPayload();
        return Long.valueOf(claims.getSubject());
    }

}
