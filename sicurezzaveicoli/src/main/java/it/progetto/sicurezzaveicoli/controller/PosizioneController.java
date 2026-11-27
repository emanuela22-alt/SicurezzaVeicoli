package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Posizione;
import it.progetto.sicurezzaveicoli.servizi.PosizioneServizio;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/posizioni")
public class PosizioneController {

    private final PosizioneServizio servizio;

    public PosizioneController(PosizioneServizio servizio) {
        this.servizio = servizio;
    }

    @GetMapping
    public List<Posizione> trovaTutte() {
        return servizio.trovaTutte();
    }

    // Cerca una posizione SOLO se appartiene all'utente autenticato
    @GetMapping("/{id}")
    public ResponseEntity<Posizione> trovaPerId(
            @PathVariable Long id,
            Authentication authentication) {

        String email = authentication.getName();

        return servizio.trovaPerIdUtente(id, email)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    // Ultima posizione SOLO se il veicolo appartiene all'utente autenticato
    @GetMapping("/veicolo/{targa}/ultima")
    public ResponseEntity<Posizione> trovaUltimaPerVeicolo(
            @PathVariable String targa,
            Authentication authentication) {

        String email = authentication.getName();

        return servizio.trovaUltimaPerVeicoloUtente(targa, email)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }
    
    @GetMapping("/mie")
    public List<Posizione> trovaTutteMieiVeicoli(Authentication authentication) {
    String email = authentication.getName();
    return servizio.trovaTuttePerUtente(email);
    }
    
    @PostMapping("/esp32")
    public ResponseEntity<?> riceviDatiEsp32(@RequestBody it.progetto.sicurezzaveicoli.dto.StatoVeicolo dto) {
    return servizio.registraTelemetriaEsp32(
            dto.getTarga(),
            dto.getLatitudine(),
            dto.getLongitudine(),
            dto.isMotoreAcceso()
    )
    .map(pos -> ResponseEntity.ok().body(java.util.Map.of("messaggio", "Telemetria registrata con successo")))
    .orElseGet(() -> ResponseEntity.status(org.springframework.http.HttpStatus.NOT_FOUND)
            .body(java.util.Map.of("errore", "Veicolo non trovato")));
    }

    @PostMapping
    public Posizione salva(@RequestBody Posizione posizione) {
        return servizio.salva(posizione);
    }

    @DeleteMapping("/{idPosizione}")
    public void elimina(@PathVariable Long idPosizione) {
        servizio.elimina(idPosizione);
    }

    
}