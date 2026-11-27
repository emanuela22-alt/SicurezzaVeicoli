//finto ESP32

package it.progetto.sicurezzaveicoli.controller;

import it.progetto.sicurezzaveicoli.entità.Posizione;
import it.progetto.sicurezzaveicoli.servizi.ContVeicoloServizio;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/controllo")
public class ContVeicoloController {

    private final ContVeicoloServizio servizio;

    public ContVeicoloController(
            ContVeicoloServizio servizio) {
        this.servizio = servizio;
    }

    @PostMapping("/posizione/{targa}")
    public Posizione registraPosizione(
            @PathVariable String targa,
            @RequestParam double latitudine,
            @RequestParam double longitudine) {

        return servizio.registraPosizione(
                targa,
                latitudine,
                longitudine
        );
    }
}