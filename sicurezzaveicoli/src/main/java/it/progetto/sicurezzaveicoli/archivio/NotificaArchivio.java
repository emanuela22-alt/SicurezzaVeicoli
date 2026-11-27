package it.progetto.sicurezzaveicoli.archivio;

import it.progetto.sicurezzaveicoli.entità.Notifica;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface NotificaArchivio extends JpaRepository<Notifica, Long> {

    // Trova tutte le notifiche dell'utente tramite email
    List<Notifica> findByUtenteEmailOrderByDataOraDesc(String email);

    // Trova le notifiche non lette dell'utente tramite email
    List<Notifica> findByUtenteEmailAndLettaFalseOrderByDataOraDesc(String email);

    // Trova una specifica notifica garantendo che appartenga all'utente
    Optional<Notifica> findByIdNotificaAndUtenteEmail(Long id, String email);
}