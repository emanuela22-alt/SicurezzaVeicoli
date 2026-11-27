package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.DispositivoArchivio;
import it.progetto.sicurezzaveicoli.archivio.VeicoloArchivio;
import it.progetto.sicurezzaveicoli.entità.Dispositivo;
import it.progetto.sicurezzaveicoli.entità.Veicolo;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class DispositivoServizio {

    private final DispositivoArchivio archivio;
    private final VeicoloArchivio veicoloArchivio;

    public DispositivoServizio(DispositivoArchivio archivio, VeicoloArchivio veicoloArchivio) {
        this.archivio = archivio;
        this.veicoloArchivio = veicoloArchivio;
    }

    private String getEmailUtenteLoggato() {
        return SecurityContextHolder.getContext().getAuthentication().getName();
    }

    // Trova tutti i dispositivi associati ai veicoli dell'utente loggato
    public List<Dispositivo> trovaTutti() {
        String email = getEmailUtenteLoggato();
        return archivio.findByVeicoloUtenteEmail(email);
    }

    // Trova un dispositivo per MAC address solo se del veicolo dell'utente
    public Optional<Dispositivo> trovaPerMacAddress(String macAddress) {
        String email = getEmailUtenteLoggato();
        return archivio.findByMacAddressAndVeicoloUtenteEmail(macAddress, email);
    }

    // Trova dispositivi per targa solo se il veicolo è dell'utente loggato
    public List<Dispositivo> trovaPerVeicolo(String targa) {
        String email = getEmailUtenteLoggato();
        return archivio.findByVeicoloTargaAndVeicoloUtenteEmail(targa, email);
    }

    // Salva/associa un dispositivo solo se il veicolo appartiene all'utente loggato
    public Optional<Dispositivo> salva(Dispositivo dispositivo) {
        String email = getEmailUtenteLoggato();

        if (dispositivo.getVeicolo() == null || dispositivo.getVeicolo().getTarga() == null) {
            return Optional.empty();
        }

        String targa = dispositivo.getVeicolo().getTarga();

        // Verifica che il veicolo sia dell'utente autenticato
        Optional<Veicolo> veicoloOpt = veicoloArchivio.findByTargaAndUtenteEmail(targa, email);
        if (veicoloOpt.isEmpty()) {
            return Optional.empty();
        }

        dispositivo.setVeicolo(veicoloOpt.get());
        return Optional.of(archivio.save(dispositivo));
    }

    // Elimina un dispositivo solo se appartiene a un veicolo dell'utente loggato
    public boolean elimina(String macAddress) {
        String email = getEmailUtenteLoggato();
        Optional<Dispositivo> dispOpt = archivio.findByMacAddressAndVeicoloUtenteEmail(macAddress, email);

        if (dispOpt.isPresent()) {
            archivio.delete(dispOpt.get());
            return true;
        }
        return false;
    }
}