package it.progetto.sicurezzaveicoli.archivio;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import it.progetto.sicurezzaveicoli.entità.AreaSicura;

public interface AreaSicuraArchivio extends JpaRepository<AreaSicura, Long> {

    // Utilizzato dalla logica ESP32 e dai test manuali (cerca per targa senza contesto utente)
    List<AreaSicura> findByVeicoloTarga(String targa);

    // Utilizzati dalle API dell'applicazione web/mobile (filtrati per utente loggato)
    List<AreaSicura> findByVeicoloUtenteEmail(String email);
    Optional<AreaSicura> findByIdAreaAndVeicoloUtenteEmail(Long idArea, String email);
    List<AreaSicura> findByVeicoloTargaAndVeicoloUtenteEmail(String targa, String email);
}