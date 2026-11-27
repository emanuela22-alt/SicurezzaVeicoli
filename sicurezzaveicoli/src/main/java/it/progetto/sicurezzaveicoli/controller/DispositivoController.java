package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Dispositivo;
import it.progetto.sicurezzaveicoli.servizi.DispositivoServizio;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/dispositivi")
public class DispositivoController {

    private final DispositivoServizio servizio;

    public DispositivoController(DispositivoServizio servizio) {
        this.servizio = servizio;
    }

    // GET /api/dispositivi -> Tutti i dispositivi dei propri veicoli
    @GetMapping
    public List<Dispositivo> trovaTutti() {
        return servizio.trovaTutti();
    }

    // GET /api/dispositivi/{macAddress} -> Dettaglio solo se proprio
    @GetMapping("/{macAddress}")
    public ResponseEntity<Dispositivo> trovaPerMacAddress(@PathVariable String macAddress) {
        return servizio.trovaPerMacAddress(macAddress)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // GET /api/dispositivi/veicolo/{targa} -> Dispositivi di un proprio veicolo
    @GetMapping("/veicolo/{targa}")
    public List<Dispositivo> trovaPerVeicolo(@PathVariable String targa) {
        return servizio.trovaPerVeicolo(targa);
    }

    // POST /api/dispositivi -> Associa un nuovo dispositivo a un proprio veicolo
    @PostMapping
    public ResponseEntity<Dispositivo> salva(@RequestBody Dispositivo dispositivo) {
        return servizio.salva(dispositivo)
                .map(salvato -> ResponseEntity.status(HttpStatus.CREATED).body(salvato))
                .orElse(ResponseEntity.badRequest().build());
    }

    // DELETE /api/dispositivi/{macAddress} -> Elimina solo se proprio
    @DeleteMapping("/{macAddress}")
    public ResponseEntity<Void> elimina(@PathVariable String macAddress) {
        boolean eliminato = servizio.elimina(macAddress);
        if (eliminato) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}