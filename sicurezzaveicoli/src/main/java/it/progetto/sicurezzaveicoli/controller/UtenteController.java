package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Utente;
import it.progetto.sicurezzaveicoli.servizi.UtenteServizio;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/utenti")
@CrossOrigin(origins = "*") 
public class UtenteController {

    private final UtenteServizio servizio;

    public UtenteController(UtenteServizio servizio) {
        this.servizio = servizio;
    }

    // GET /api/utenti/me
    @GetMapping("/me")
    public ResponseEntity<Utente> mioProfilo() {
        return servizio.trovaMioProfilo()
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
    
    // PUT /api/utenti/me/password
    @PutMapping("/me/password")
    public ResponseEntity<?> cambiaPassword(@RequestBody Map<String, String> body) {
        String passwordAttuale = body.get("passwordAttuale");
        String nuovaPassword = body.get("nuovaPassword");

        if (passwordAttuale == null || nuovaPassword == null) {
            return ResponseEntity.badRequest().body(Map.of("errore", "Campi mancanti"));
        }

        
        boolean esito = servizio.cambiaPassword(passwordAttuale, nuovaPassword);

        if (esito) {
            return ResponseEntity.ok().body(Map.of("messaggio", "Password aggiornata con successo"));
        } else {
            return ResponseEntity.badRequest().body(Map.of("errore", "Password attuale errata"));
        }
    }

    // PUT /api/utenti/me
    @PutMapping("/me")
    public ResponseEntity<Utente> aggiornaProfilo(@RequestBody Utente utente) {
        return servizio.aggiornaMioProfilo(utente)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /api/utenti/me
    @DeleteMapping("/me")
    public ResponseEntity<Void> eliminaMioProfilo() {
        boolean eliminato = servizio.eliminaMioProfilo();
        if (eliminato) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}