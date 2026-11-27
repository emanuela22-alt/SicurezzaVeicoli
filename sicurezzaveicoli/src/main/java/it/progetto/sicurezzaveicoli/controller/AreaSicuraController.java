package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.AreaSicura;
import it.progetto.sicurezzaveicoli.servizi.AreaSicuraServizio;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/aree-sicure")
public class AreaSicuraController {

    private final AreaSicuraServizio servizio;

    public AreaSicuraController(AreaSicuraServizio servizio) {
        this.servizio = servizio;
    }

    // GET /api/aree-sicure -> Tutte le aree sicure dei veicoli dell'utente loggato
    @GetMapping
    public List<AreaSicura> trovaTutte() {
        return servizio.trovaTutte();
    }

    // GET /api/aree-sicure/{id} -> Area sicura specifica (se appartiene all'utente)
    @GetMapping("/{id}")
    public ResponseEntity<AreaSicura> trovaPerId(@PathVariable Long id) {
        return servizio.trovaPerId(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // GET /api/aree-sicure/veicolo/{targa} -> Aree di un veicolo dell'utente
    @GetMapping("/veicolo/{targa}")
    public List<AreaSicura> trovaPerVeicolo(@PathVariable String targa) {
        return servizio.trovaPerVeicolo(targa);
    }

    // POST /api/aree-sicure -> Salva una nuova area sicura per un veicolo dell'utente
    @PostMapping
    public ResponseEntity<AreaSicura> salva(@RequestBody AreaSicura area) {
        return servizio.salva(area)
                .map(salvata -> ResponseEntity.status(HttpStatus.CREATED).body(salvata))
                .orElse(ResponseEntity.badRequest().build());
    }

    // DELETE /api/aree-sicure/{id} -> Elimina un'area solo se propria
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> elimina(@PathVariable Long id) {
        boolean eliminata = servizio.elimina(id);
        if (eliminata) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}