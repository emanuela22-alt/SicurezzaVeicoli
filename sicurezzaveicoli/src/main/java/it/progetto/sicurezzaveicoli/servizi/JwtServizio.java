package it.progetto.sicurezzaveicoli.servizi;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Service
public class JwtServizio {

    private static final String SECRET =
            "SicurezzaVeicoliChiaveSegretaMoltoLunga2026";

    private final SecretKey chiave =
            Keys.hmacShaKeyFor(SECRET.getBytes(StandardCharsets.UTF_8));

    public String generaToken(String email) {
        Date ora = new Date();
        Date scadenza =
                new Date(ora.getTime() + 1000 * 60 * 60);

        return Jwts.builder()
                .subject(email)
                .issuedAt(ora)
                .expiration(scadenza)
                .signWith(chiave)
                .compact();
    }

    public String estraiEmail(String token) {
        return Jwts.parser()
                .verifyWith(chiave)
                .build()
                .parseSignedClaims(token)
                .getPayload()
                .getSubject();
    }

    public boolean tokenValido(String token) {
        try {
            Jwts.parser()
                    .verifyWith(chiave)
                    .build()
                    .parseSignedClaims(token);

            return true;

        } catch (Exception e) {
            return false;
        }
    }
}