/*package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.dto.*;
import it.progetto.sicurezzaveicoli.entità.Utente;
import it.progetto.sicurezzaveicoli.servizi.*;
import org.springframework.http.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*") // <-- Permette le chiamate da Flutter

public class AutenticazioneController {
    private final UtenteServizio utenteServizio;
    private final PasswordEncoder passwordEncoder;
    private final JwtServizio jwtServizio;

    public AutenticazioneController(UtenteServizio utenteServizio,
                          PasswordEncoder passwordEncoder,
                          JwtServizio jwtServizio) {

        this.utenteServizio = utenteServizio;
        this.passwordEncoder = passwordEncoder;
        this.jwtServizio = jwtServizio;
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(
            @RequestBody LoginRichiesta richiesta) {

        Optional<Utente> utenteOpt =
                utenteServizio.trovaPerEmail(richiesta.getEmail());

        if (utenteOpt.isEmpty()) {
            return ResponseEntity
                    .status(HttpStatus.UNAUTHORIZED)
                    .body("Email o password non corrette");
        }



        Utente utente = utenteOpt.get();

        boolean passwordCorretta =
                passwordEncoder.matches(
                        richiesta.getPassword(),
                        utente.getPassword()
                );

        if (!passwordCorretta) {
            return ResponseEntity
                    .status(HttpStatus.UNAUTHORIZED)
                    .body("Email o password non corrette");
        }

        String token =
                jwtServizio.generaToken(utente.getEmail());

        LoginRisposta risposta = new LoginRisposta(
                token,
                utente.getCodiceFiscale(),
                utente.getEmail()
        );

        return ResponseEntity.ok(risposta);
    }
}*/
package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.dto.*;
import it.progetto.sicurezzaveicoli.entità.Utente;
import it.progetto.sicurezzaveicoli.servizi.*;
import org.springframework.http.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AutenticazioneController {

    private final UtenteServizio utenteServizio;
    private final PasswordEncoder passwordEncoder;
    private final JwtServizio jwtServizio;

    public AutenticazioneController(UtenteServizio utenteServizio,
                                  PasswordEncoder passwordEncoder,
                                  JwtServizio jwtServizio) {
        this.utenteServizio = utenteServizio;
        this.passwordEncoder = passwordEncoder;
        this.jwtServizio = jwtServizio;
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRichiesta richiesta) {
        Optional<Utente> utenteOpt = utenteServizio.trovaPerEmail(richiesta.getEmail());

        if (utenteOpt.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Email o password non corrette");
        }

        Utente utente = utenteOpt.get();

        boolean passwordCorretta = passwordEncoder.matches(richiesta.getPassword(), utente.getPassword());

        if (!passwordCorretta) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Email o password non corrette");
        }

        String token = jwtServizio.generaToken(utente.getEmail());

        LoginRisposta risposta = new LoginRisposta(
                token,
                utente.getCodiceFiscale(),
                utente.getEmail()
        );

        return ResponseEntity.ok(risposta);
    }

    // --- NUOVI ENDPOINT PUBBLICI PER RECUPERO PASSWORD ---

    @PostMapping("/richiedi-codice")
    public ResponseEntity<?> richiediCodice(@RequestBody Map<String, String> body) {
        String email = body.get("email");
        boolean inviato = utenteServizio.inviaCodiceRecupero(email);

        if (inviato) {
            return ResponseEntity.ok().body(Map.of("messaggio", "Codice generato"));
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("errore", "Email non trovata"));
    }

    @PostMapping("/recupera-password")
    public ResponseEntity<?> recuperaPassword(@RequestBody Map<String, String> body) {
        String email = body.get("email");
        String codice = body.get("codice");
        String nuovaPassword = body.get("nuovaPassword");

        boolean esito = utenteServizio.ripristinaPasswordDimenticata(email, codice, nuovaPassword);

        if (esito) {
            return ResponseEntity.ok().body(Map.of("messaggio", "Password cambiata con successo"));
        }
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("errore", "Codice o dati non validi"));
    }
}