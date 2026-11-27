package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.AreaSicuraArchivio;
import it.progetto.sicurezzaveicoli.archivio.VeicoloArchivio;
import it.progetto.sicurezzaveicoli.entità.AreaSicura;
import it.progetto.sicurezzaveicoli.entità.Veicolo;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
public class AreaSicuraServizio {

    private final AreaSicuraArchivio archivio;
    private final VeicoloArchivio veicoloArchivio;

    public AreaSicuraServizio(AreaSicuraArchivio archivio, VeicoloArchivio veicoloArchivio) {
        this.archivio = archivio;
        this.veicoloArchivio = veicoloArchivio;
    }

    private String getEmailUtenteLoggato() {
        return SecurityContextHolder.getContext().getAuthentication().getName();
    }

    // Trova tutte le aree sicure dell'utente loggato
    public List<AreaSicura> trovaTutte() {
        String email = getEmailUtenteLoggato();
        return archivio.findByVeicoloUtenteEmail(email);
    }

    // Trova una specifica area sicura solo se appartiene all'utente loggato
    public Optional<AreaSicura> trovaPerId(Long id) {
        String email = getEmailUtenteLoggato();
        return archivio.findByIdAreaAndVeicoloUtenteEmail(id, email);
    }

    // Trova le aree sicure per targa solo se il veicolo è dell'utente loggato
    public List<AreaSicura> trovaPerVeicolo(String targa) {
        String email = getEmailUtenteLoggato();
        return archivio.findByVeicoloTargaAndVeicoloUtenteEmail(targa, email);
    }

    // Salva un'area sicura solo se il veicolo associato appartiene all'utente loggato
    public Optional<AreaSicura> salva(AreaSicura area) {
        String email = getEmailUtenteLoggato();

        if (area.getVeicolo() == null || area.getVeicolo().getTarga() == null) {
            return Optional.empty();
        }

        String targa = area.getVeicolo().getTarga();

        // Verifica che il veicolo appartenga davvero all'utente loggato
        Optional<Veicolo> veicoloOpt = veicoloArchivio.findByTargaAndUtenteEmail(targa, email);
        if (veicoloOpt.isEmpty()) {
            return Optional.empty(); // Veicolo non trovato o appartenente ad un altro utente
        }

        area.setVeicolo(veicoloOpt.get());
        return Optional.of(archivio.save(area));
    }

    // Elimina un'area sicura solo se appartiene all'utente loggato
    public boolean elimina(Long id) {
        String email = getEmailUtenteLoggato();
        Optional<AreaSicura> areaOpt = archivio.findByIdAreaAndVeicoloUtenteEmail(id, email);

        if (areaOpt.isPresent()) {
            archivio.delete(areaOpt.get());
            return true;
        }
        return false;
    }
}