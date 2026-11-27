package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Veicolo;
import it.progetto.sicurezzaveicoli.servizi.VeicoloServizio;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map; // <-- Import Aggiunto

@RestController
@RequestMapping("/api/veicoli")
@CrossOrigin(origins = "*") // per sbloccare CORS
public class VeicoloController {

    private final VeicoloServizio servizio;

    public VeicoloController(VeicoloServizio servizio) {
        this.servizio = servizio;
    }

    @GetMapping("/miei")
    public List<Veicolo> trovaIMieiVeicoli() {
        return servizio.trovaIMieiVeicoli();
    }

    @GetMapping
    public List<Veicolo> trovaTutti() {
        return servizio.trovaTutti();
    }

    @GetMapping("/{targa}")
    public ResponseEntity<Veicolo> trovaMioVeicolo(
            @PathVariable String targa) {

        return servizio.trovaMioVeicolo(targa)
                .map(ResponseEntity::ok)
                .orElseGet(() ->
                        ResponseEntity.status(HttpStatus.FORBIDDEN).build()
                );
    }

    @PostMapping
    public ResponseEntity<Veicolo> crea(
            @RequestBody Veicolo veicolo) {

        return servizio.salva(veicolo)
                .map(salvato ->
                        ResponseEntity
                                .status(HttpStatus.CREATED)
                                .body(salvato)
                )
                .orElse(
                        ResponseEntity.badRequest().build()
                );
    }

    @DeleteMapping("/{targa}")
    public ResponseEntity<Void> elimina(
            @PathVariable String targa) {

        boolean eliminato = servizio.eliminaMioVeicolo(targa);

        if (!eliminato) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }
}