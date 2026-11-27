package it.progetto.sicurezzaveicoli.archivio;

import it.progetto.sicurezzaveicoli.entità.Veicolo;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.List;

public interface VeicoloArchivio extends JpaRepository<Veicolo, String> {
    
    // Trova veicolo per targa SOLO SE appartiene all'utente specificato
    Optional<Veicolo> findByTargaAndUtenteEmail(String targa, String email);
    // Trova tutti i veicoli di un determinato utente
    List<Veicolo> findByUtenteEmail(String email);
}