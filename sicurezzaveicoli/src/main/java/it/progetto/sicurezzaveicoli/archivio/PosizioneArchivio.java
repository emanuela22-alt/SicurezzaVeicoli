package it.progetto.sicurezzaveicoli.archivio;

import it.progetto.sicurezzaveicoli.entità.Posizione;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PosizioneArchivio extends JpaRepository<Posizione, Long> {
    Optional<Posizione> findTopByVeicoloTargaOrderByDataOraDesc(String targa);
    Optional<Posizione> findByIdPosizioneAndVeicoloUtenteEmail(Long idPosizione, String email);
    Optional<Posizione> findTopByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(String targa, String email);
    List<Posizione> findByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(String targa, String email);
    
    // Restituisce tutte le posizioni di tutti i veicoli dell'utente
    List<Posizione> findByVeicoloUtenteEmailOrderByDataOraDesc(String email);

    // Ultima posizione globale di TUTTI i veicoli di un utente (Fallback)
    Optional<Posizione> findTopByVeicoloUtenteEmailOrderByDataOraDesc(String email);
}