package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.*;
import it.progetto.sicurezzaveicoli.entità.*;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

@Service
public class ContVeicoloServizio {

    private final PosizioneArchivio posizioneArchivio;
    private final AreaSicuraArchivio areaSicuraArchivio;
    private final EventoArchivio eventoArchivio;
    private final VeicoloArchivio veicoloArchivio;
    private final GeoServizio geoServizio;

    public ContVeicoloServizio(
            PosizioneArchivio posizioneArchivio,
            AreaSicuraArchivio areaSicuraArchivio,
            EventoArchivio eventoArchivio,
            VeicoloArchivio veicoloArchivio,
            GeoServizio geoServizio) {

        this.posizioneArchivio = posizioneArchivio;
        this.areaSicuraArchivio = areaSicuraArchivio;
        this.eventoArchivio = eventoArchivio;
        this.veicoloArchivio = veicoloArchivio;
        this.geoServizio = geoServizio;
    }

    public Posizione registraPosizione(
            String targa,
            double latitudine,
            double longitudine) {

        // 1. Recupera il veicolo tramite targa
        Optional<Veicolo> veicoloOptional = veicoloArchivio.findById(targa);

        if (veicoloOptional.isEmpty()) {
            throw new RuntimeException("Veicolo non trovato per la targa: " + targa);
        }

        Veicolo veicolo = veicoloOptional.get();

        // 2. Registra la nuova posizione
        Posizione posizione = new Posizione();
        posizione.setLatitudine(latitudine);
        posizione.setLongitudine(longitudine);
        posizione.setDataOra(LocalDateTime.now());
        posizione.setVeicolo(veicolo);

        Posizione posizioneSalvata = posizioneArchivio.save(posizione);

        // 3. Recupera tutte le aree sicure associate a questo veicolo
        List<AreaSicura> aree = areaSicuraArchivio.findByVeicoloTarga(targa);

        // Se non ci sono aree sicure definite, non occorre fare controlli
        if (aree.isEmpty()) {
            return posizioneSalvata;
        }

        // 4. Verifica se la posizione rientra in almeno un'area sicura
        boolean dentroArea = false;

        for (AreaSicura area : aree) {
            boolean dentro = geoServizio.dentroArea(
                    latitudine,
                    longitudine,
                    area.getLatitudine(),
                    area.getLongitudine(),
                    area.getRaggio()
            );

            if (dentro) {
                dentroArea = true;
                break;
            }
        }

        // 5. Se il veicolo è fuori da tutte le aree sicure, genera l'evento
        if (!dentroArea) {
            Evento evento = new Evento();
            evento.setDataOra(LocalDateTime.now());
            evento.setTipoEvento("USCITA_AREA_SICURA");
            evento.setRaggio(0.0);
            evento.setVeicolo(veicolo);

            eventoArchivio.save(evento);
        }

        return posizioneSalvata;
    }
}