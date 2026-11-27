package it.progetto.sicurezzaveicoli.archivio;

import it.progetto.sicurezzaveicoli.entità.Utente;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UtenteArchivio extends JpaRepository<Utente, String> {
    Optional<Utente> findByEmail(String email);
}