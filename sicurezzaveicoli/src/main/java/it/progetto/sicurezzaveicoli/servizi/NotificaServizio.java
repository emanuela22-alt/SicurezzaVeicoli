package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.NotificaArchivio;
import it.progetto.sicurezzaveicoli.entità.Evento;
import it.progetto.sicurezzaveicoli.entità.Notifica;
import it.progetto.sicurezzaveicoli.entità.Veicolo;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class NotificaServizio {

    private final NotificaArchivio archivio;

    public NotificaServizio(NotificaArchivio archivio) {
        this.archivio = archivio;
    }

    private String getEmailUtenteLoggato() {
        return SecurityContextHolder.getContext().getAuthentication().getName();
    }

    // Trova tutte le notifiche dell'utente loggato
    public List<Notifica> trovaTutte() {
        String email = getEmailUtenteLoggato();
        return archivio.findByUtenteEmailOrderByDataOraDesc(email);
    }

    // Trova una notifica per ID solo se appartiene all'utente loggato
    public Optional<Notifica> trovaPerIdNotifica(Long id) {
        String email = getEmailUtenteLoggato();
        return archivio.findByIdNotificaAndUtenteEmail(id, email);
    }

    // Trova solo le notifiche non lette dell'utente loggato
    public List<Notifica> trovaNonLette() {
        String email = getEmailUtenteLoggato();
        return archivio.findByUtenteEmailAndLettaFalseOrderByDataOraDesc(email);
    }

    // Segna una notifica come letta (solo se appartiene all'utente loggato)
    public Optional<Notifica> segnaComeLetta(Long id) {
        String email = getEmailUtenteLoggato();
        Optional<Notifica> notificaOpt = archivio.findByIdNotificaAndUtenteEmail(id, email);

        if (notificaOpt.isPresent()) {
            Notifica notifica = notificaOpt.get();
            notifica.setLetta(true);
            return Optional.of(archivio.save(notifica));
        }

        return Optional.empty();
    }

    // Salva una notifica genericamente
    public Notifica salva(Notifica notifica) {
        return archivio.save(notifica);
    }

    // Crea automaticamente una notifica a partire da un evento
    public Notifica creaDaEvento(Evento evento) {

        Notifica notifica = new Notifica();

        notifica.setDataOra(LocalDateTime.now());
        notifica.setLetta(false);
        notifica.setEvento(evento);

        Veicolo veicolo = evento.getVeicolo();

        if (veicolo != null && veicolo.getUtente() != null) {
            notifica.setUtente(veicolo.getUtente());
        }

        String targa = veicolo != null ? veicolo.getTarga() : "veicolo sconosciuto";

        switch (evento.getTipoEvento()) {

            case "MOTORE_ACCESO":
                notifica.setMessaggio("ATTENZIONE: il motore del veicolo " + targa + " è stato acceso.");
                break;

            case "MOVIMENTO_MOTORE_SPENTO":
                notifica.setMessaggio("ALLARME: il veicolo " + targa + " è stato spostato con il motore spento!");
                break;

            case "USCITA_AREA_SICURA":
                notifica.setMessaggio("ALLARME: il veicolo " + targa + " è uscito dall'area sicura!");
                break;

            case "MOVIMENTO_NON_AUTORIZZATO":
                notifica.setMessaggio("ALLARME: rilevato un movimento non autorizzato del veicolo " + targa + "!");
                break;

            default:
                notifica.setMessaggio("Nuovo evento rilevato sul veicolo " + targa + ".");
                break;
        }

        return archivio.save(notifica);
    }

    // Elimina una notifica (solo se appartiene all'utente loggato)
    public boolean elimina(Long id) {
        String email = getEmailUtenteLoggato();
        Optional<Notifica> notificaOpt = archivio.findByIdNotificaAndUtenteEmail(id, email);

        if (notificaOpt.isPresent()) {
            archivio.delete(notificaOpt.get());
            return true;
        }
        return false;
    }
}