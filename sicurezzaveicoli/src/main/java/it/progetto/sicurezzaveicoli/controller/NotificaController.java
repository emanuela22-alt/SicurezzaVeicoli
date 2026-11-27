package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Notifica;
import it.progetto.sicurezzaveicoli.servizi.NotificaServizio;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/notifiche")
public class NotificaController {

    private final NotificaServizio servizio;

    public NotificaController(NotificaServizio servizio) {
        this.servizio = servizio;
    }

    // GET /api/notifiche
    // Restituisce tutte le notifiche dell'utente loggato
    @GetMapping
    public List<Notifica> trovaTutte() {
        return servizio.trovaTutte();
    }

    // GET /api/notifiche/non-lette
    // Restituisce solo le notifiche non lette dell'utente loggato
    @GetMapping("/non-lette")
    public List<Notifica> trovaNonLette() {
        return servizio.trovaNonLette();
    }

    // GET /api/notifiche/{id}
    // Restituisce una notifica specifica (se appartiene all'utente)
    @GetMapping("/{id}")
    public ResponseEntity<Notifica> trovaPerIdNotifica(@PathVariable Long id) {
        return servizio.trovaPerIdNotifica(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // PUT /api/notifiche/{id}/letta
    // Segna una notifica come letta (se appartiene all'utente)
    @PutMapping("/{id}/letta")
    public ResponseEntity<Notifica> segnaComeLetta(@PathVariable Long id) {
        return servizio.segnaComeLetta(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /api/notifiche/{id}
    // Elimina la notifica solo se appartiene all'utente loggato
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> elimina(@PathVariable Long id) {
        boolean eliminata = servizio.elimina(id);
        if (eliminata) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}