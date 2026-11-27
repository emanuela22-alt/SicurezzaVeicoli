package it.progetto.sicurezzaveicoli.archivio;

import it.progetto.sicurezzaveicoli.entità.Evento;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;

public interface EventoArchivio extends JpaRepository<Evento, Long> {
    List<Evento> findByVeicoloTargaOrderByDataOraDesc (String targa);
    
    //Trova evento per ID solo se appartiene all'utente
    Optional<Evento> findByIdEventoAndVeicoloUtenteEmail (Long idEvento, String email);
    
    //Trova eventi di una specifica targa solo se del veicolo dell'utente
    List<Evento> findByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc (String targa, String email);
    
    //Trova tutti gli eventi di TUTTI i veicoli dell'utente
    List<Evento> findByVeicoloUtenteEmailOrderByDataOraDesc(String email);


    // Trova solo gli eventi legati ai veicoli di un determinato utente
    List<Evento> findByVeicoloUtenteEmail(String email);
}