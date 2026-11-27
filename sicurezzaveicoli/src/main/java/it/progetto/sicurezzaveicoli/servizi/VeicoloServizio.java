package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.VeicoloArchivio;
import it.progetto.sicurezzaveicoli.archivio.UtenteArchivio;
import it.progetto.sicurezzaveicoli.entità.Veicolo;
import it.progetto.sicurezzaveicoli.entità.Utente;

import org.springframework.stereotype.Service;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.List;
import java.util.Optional;

@Service
public class VeicoloServizio {

    private final VeicoloArchivio archivio;
    private final UtenteArchivio utenteArchivio;

    public VeicoloServizio(
            VeicoloArchivio archivio,
            UtenteArchivio utenteArchivio) {

        this.archivio = archivio;
        this.utenteArchivio = utenteArchivio;
    }

    private String getEmailUtenteLoggato() {
        Authentication authentication =
                SecurityContextHolder
                        .getContext()
                        .getAuthentication();

        return authentication.getName();
    }

    public List<Veicolo> trovaIMieiVeicoli() {
        String email = getEmailUtenteLoggato();

        return archivio.findByUtenteEmail(email);
    }

    public Optional<Veicolo> trovaMioVeicolo(String targa) {
        String email = getEmailUtenteLoggato();

        return archivio.findByTargaAndUtenteEmail(
                targa,
                email
        );
    }

    public List<Veicolo> trovaTutti() {
        String email = getEmailUtenteLoggato();

        return archivio.findByUtenteEmail(email);
    }

    public Optional<Veicolo> trovaPerId(String targa) {
        return archivio.findById(targa);
    }

    // ---------------------------------------------------------
    // CREA VEICOLO DELL'UTENTE AUTENTICATO
    // ---------------------------------------------------------

    public Optional<Veicolo> salva(Veicolo veicolo) {

        String email = getEmailUtenteLoggato();

        // Controlla che la targa non sia già presente
        if (archivio.existsById(veicolo.getTarga())) {
            return Optional.empty();
        }

        // Recupera l'utente dal JWT
        Optional<Utente> utenteOpt =
                utenteArchivio.findByEmail(email);

        if (utenteOpt.isEmpty()) {
            return Optional.empty();
        }

        // Associa automaticamente il veicolo
        // all'utente autenticato
        veicolo.setUtente(utenteOpt.get());

        // Il motore parte spento
        veicolo.setMotoreAcceso(false);

        return Optional.of(
                archivio.save(veicolo)
        );
    }

    public void elimina(String targa) {
        archivio.deleteById(targa);
    }
    public boolean eliminaMioVeicolo(String targa) {

    String email = getEmailUtenteLoggato();

    Optional<Veicolo> veicolo =
            archivio.findByTargaAndUtenteEmail(
                    targa,
                    email
            );

    if (veicolo.isEmpty()) {
        return false;
    }

    archivio.delete(veicolo.get());
    return true;
}
}