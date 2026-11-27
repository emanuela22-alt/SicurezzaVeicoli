package it.progetto.sicurezzaveicoli.archivio;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;

import it.progetto.sicurezzaveicoli.entità.Dispositivo;

public interface DispositivoArchivio extends JpaRepository<Dispositivo, String> {

    // Trova tutti i dispositivi dei veicoli dell'utente loggato
    List<Dispositivo> findByVeicoloUtenteEmail(String email);

    // Trova un dispositivo specifico tramite MAC address solo se appartiene all'utente loggato
    Optional<Dispositivo> findByMacAddressAndVeicoloUtenteEmail(String macAddress, String email);

    // Trova i dispositivi di un veicolo (targa) appartenente all'utente loggato
    List<Dispositivo> findByVeicoloTargaAndVeicoloUtenteEmail(String targa, String email);
}