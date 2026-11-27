package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Evento;
import it.progetto.sicurezzaveicoli.servizi.EventoServizio;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/eventi")
public class EventoController {

    private final EventoServizio servizio;

    public EventoController(EventoServizio servizio) {
        this.servizio = servizio;
    }

    @GetMapping
    public List<Evento> trovaTutti() {
        return servizio.trovaTutti();
    }
   

    //Cerca un evento per ID SOLO se il veicolo appartiene all'utente autenticato
    @GetMapping("/{id}")
    public ResponseEntity<Evento> trovaPerId(
            @PathVariable Long id,
            Authentication authentication) {

        String email = authentication.getName();

        return servizio.trovaPerIdUtente(id, email)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    //Eventi di una targa SOLO se appartiene all'utente autenticato
    @GetMapping("/veicolo/{targa}")
    public List<Evento> trovaPerVeicolo(
            @PathVariable String targa,
            Authentication authentication) {

        String email = authentication.getName();

        return servizio.trovaPerVeicoloUtente(targa, email);
    }

    @PostMapping
    public Evento salva(@RequestBody Evento evento) {
        return servizio.salva(evento);
    }

    // Simula movimento non autorizzato
    @PostMapping("/movimento-non-autorizzato/{targa}")
    public ResponseEntity<Evento> movimentoNonAutorizzato(@PathVariable String targa) {
        return servizio.movimentoNonAutorizzato(targa)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Simula motore acceso
    @PostMapping("/motore-acceso/{targa}")
    public ResponseEntity<Evento> motoreAcceso(@PathVariable String targa) {
        return servizio.motoreAcceso(targa)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Simula motore spento
    @PostMapping("/motore-spento/{targa}")
    public ResponseEntity<Void> motoreSpento(@PathVariable String targa) {
        boolean trovato = servizio.motoreSpento(targa);
        if (!trovato) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> elimina(@PathVariable Long id) {
        servizio.elimina(id);
        return ResponseEntity.noContent().build();
    }
}