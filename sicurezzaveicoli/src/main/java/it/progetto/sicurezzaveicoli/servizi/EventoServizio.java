package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.*;
import it.progetto.sicurezzaveicoli.entità.*;

import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

@Service
public class EventoServizio {
    private final EventoArchivio archivio;
    private final NotificaServizio notificaServizio;
    private final VeicoloArchivio veicoloArchivio;

    public EventoServizio(EventoArchivio archivio,
                          NotificaServizio notificaServizio,
                          VeicoloArchivio veicoloArchivio) {
        this.archivio = archivio;
        this.notificaServizio = notificaServizio;
        this.veicoloArchivio = veicoloArchivio;
    }

    // Estrattore di utilità per l'email dell'utente loggato
    private String getEmailUtenteLoggato() {
        return SecurityContextHolder.getContext().getAuthentication().getName();
    }

    // Trova un evento per ID solo se appartiene all'utente loggato
    public Optional<Evento> trovaPerId(Long id) {
        String emailLoggata = getEmailUtenteLoggato();
        return archivio.findByIdEventoAndVeicoloUtenteEmail(id, emailLoggata);
    }

    // Trova gli eventi per targa solo se il veicolo appartiene all'utente loggato
    public List<Evento> trovaPerVeicolo(String targa) {
        String emailLoggata = getEmailUtenteLoggato();
        return archivio.findByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(targa, emailLoggata);
    }

    // Overload utile se l'email viene passata esplicitamente dal Controller
    public Optional<Evento> trovaPerIdUtente(Long idEvento, String email) {
        return archivio.findByIdEventoAndVeicoloUtenteEmail(idEvento, email);
    }

    public List<Evento> trovaPerVeicoloUtente(String targa, String email) {
        return archivio.findByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(targa, email);
    }

    // Restituisce tutti gli eventi dell'utente loggato
    public List<Evento> trovaTutti() {
        String emailLoggata = getEmailUtenteLoggato();
        return archivio.findByVeicoloUtenteEmailOrderByDataOraDesc(emailLoggata);
    }

    public List<Evento> trovaTuttiIMieiEventi() {
        return trovaTutti();
    }

    public Evento salva(Evento evento) {
        Evento eventoSalvato = archivio.save(evento);
        notificaServizio.creaDaEvento(eventoSalvato);
        return eventoSalvato;
    }

    // Simula un movimento non autorizzato (solo se la targa appartiene all'utente loggato)
    public Optional<Evento> movimentoNonAutorizzato(String targa) {
        String emailLoggata = getEmailUtenteLoggato();

        Optional<Veicolo> veicoloOpt = veicoloArchivio.findByTargaAndUtenteEmail(targa, emailLoggata);

        if (veicoloOpt.isEmpty()) {
            return Optional.empty();
        }

        Veicolo veicolo = veicoloOpt.get();

        Evento evento = new Evento();
        evento.setDataOra(LocalDateTime.now());
        evento.setTipoEvento("MOVIMENTO_NON_AUTORIZZATO");
        evento.setRaggio(0.0);
        evento.setVeicolo(veicolo);

        return Optional.of(salva(evento));
    }

    // Simula l'accensione del motore (solo se la targa appartiene all'utente loggato)
    public Optional<Evento> motoreAcceso(String targa) {
        String emailLoggata = getEmailUtenteLoggato();

        Optional<Veicolo> veicoloOpt = veicoloArchivio.findByTargaAndUtenteEmail(targa, emailLoggata);

        if (veicoloOpt.isEmpty()) {
            return Optional.empty();
        }

        Veicolo veicolo = veicoloOpt.get();

        // Aggiorna lo stato del motore
        veicolo.setMotoreAcceso(true);
        veicoloArchivio.save(veicolo);

        Evento evento = new Evento();
        evento.setDataOra(LocalDateTime.now());
        evento.setTipoEvento("MOTORE_ACCESO");
        evento.setRaggio(0.0);
        evento.setVeicolo(veicolo);

        return Optional.of(salva(evento));
    }

    // Simula lo spegnimento del motore (solo se la targa appartiene all'utente loggato)
    public boolean motoreSpento(String targa) {
        String emailLoggata = getEmailUtenteLoggato();

        Optional<Veicolo> veicoloOpt = veicoloArchivio.findByTargaAndUtenteEmail(targa, emailLoggata);

        if (veicoloOpt.isEmpty()) {
            return false;
        }

        Veicolo veicolo = veicoloOpt.get();

        veicolo.setMotoreAcceso(false);
        veicoloArchivio.save(veicolo);

        return true;
    }

    public void elimina(Long id) {
        archivio.deleteById(id);
    }
}