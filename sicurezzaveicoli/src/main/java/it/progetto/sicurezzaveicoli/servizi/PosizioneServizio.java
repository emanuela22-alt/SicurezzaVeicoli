package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.*;
import it.progetto.sicurezzaveicoli.entità.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class PosizioneServizio {

    private final PosizioneArchivio archivio;
    private final AreaSicuraArchivio areaSicuraArchivio;
    private final EventoArchivio eventoArchivio;
    private final NotificaArchivio notificaArchivio;
    private final VeicoloArchivio veicoloArchivio;

    public PosizioneServizio(PosizioneArchivio archivio, 
                            AreaSicuraArchivio areaSicuraArchivio, 
                            EventoArchivio eventoArchivio, 
                            NotificaArchivio notificaArchivio,
                            VeicoloArchivio veicoloArchivio) {
        this.archivio = archivio;
        this.areaSicuraArchivio = areaSicuraArchivio;
        this.eventoArchivio = eventoArchivio;
        this.notificaArchivio = notificaArchivio;
        this.veicoloArchivio = veicoloArchivio;
    }

    public Optional<Posizione> trovaUltimaPerVeicoloDiUtente(String targa, String email) {
        return archivio.findTopByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(targa, email);
    }

    public List<Posizione> trovaTutte() {
        return archivio.findAll();
    }

    public Optional<Posizione> trovaPerIdUtente(Long idPosizione, String email) {
        return archivio.findByIdPosizioneAndVeicoloUtenteEmail(idPosizione, email);
    }
    
    public List<Posizione> trovaTuttePerUtente(String email) {
        return archivio.findByVeicoloUtenteEmailOrderByDataOraDesc(email);
    }

    public Optional<Posizione> trovaUltimaPerVeicoloUtente(String targa, String email) {
        return archivio.findTopByVeicoloTargaAndVeicoloUtenteEmailOrderByDataOraDesc(targa, email);
    }

    public Optional<Posizione> trovaPerId(Long idPosizione) {
        return archivio.findById(idPosizione);
    }

    public Optional<Posizione> trovaUltimaPerVeicolo(String targa) {
        return archivio.findTopByVeicoloTargaOrderByDataOraDesc(targa);
    }

    @Transactional
public Optional<Posizione> registraTelemetriaEsp32(
        String targa,
        double latitudine,
        double longitudine,
        boolean nuovoStatoMotore) {

    // Cerca il veicolo inviato dall'ESP32
    Optional<Veicolo> veicoloOpt = veicoloArchivio.findById(targa);

    if (veicoloOpt.isEmpty()) {
        return Optional.empty();
    }

    Veicolo veicolo = veicoloOpt.get();

    // Stato precedente del motore
    boolean vecchioStatoMotore =
            Boolean.TRUE.equals(veicolo.getMotoreAcceso());

    // -------------------------------------------------
    // 1. CONTROLLO CAMBIO STATO MOTORE
    // -------------------------------------------------

    if (!vecchioStatoMotore && nuovoStatoMotore) {

        // SPENTO -> ACCESO
        Evento evento = new Evento();
        evento.setTipoEvento("MOTORE_ACCESO");
        evento.setDataOra(LocalDateTime.now());
        evento.setRaggio(0.0);
        evento.setVeicolo(veicolo);

        Evento eventoSalvato = eventoArchivio.save(evento);

        if (veicolo.getUtente() != null) {

            Notifica notifica = new Notifica();
            notifica.setMessaggio(
                    "ATTENZIONE: il motore del veicolo "
                    + targa
                    + " è stato acceso."
            );
            notifica.setDataOra(LocalDateTime.now());
            notifica.setLetta(false);
            notifica.setUtente(veicolo.getUtente());
            notifica.setEvento(eventoSalvato);

            notificaArchivio.save(notifica);
        }
    }

    if (vecchioStatoMotore && !nuovoStatoMotore) {

        // ACCESO -> SPENTO
        Evento evento = new Evento();
        evento.setTipoEvento("MOTORE_SPENTO");
        evento.setDataOra(LocalDateTime.now());
        evento.setRaggio(0.0);
        evento.setVeicolo(veicolo);

        Evento eventoSalvato = eventoArchivio.save(evento);

        if (veicolo.getUtente() != null) {

            Notifica notifica = new Notifica();
            notifica.setMessaggio(
                    "Il motore del veicolo "
                    + targa
                    + " è stato spento."
            );
            notifica.setDataOra(LocalDateTime.now());
            notifica.setLetta(false);
            notifica.setUtente(veicolo.getUtente());
            notifica.setEvento(eventoSalvato);

            notificaArchivio.save(notifica);
        }
    }

    // -------------------------------------------------
    // 2. AGGIORNA STATO MOTORE
    // -------------------------------------------------

    veicolo.setMotoreAcceso(nuovoStatoMotore);
    veicoloArchivio.save(veicolo);

    // -------------------------------------------------
    // 3. CREA NUOVA POSIZIONE
    // -------------------------------------------------

    Posizione nuovaPosizione = new Posizione();

    nuovaPosizione.setLatitudine(latitudine);
    nuovaPosizione.setLongitudine(longitudine);
    nuovaPosizione.setDataOra(LocalDateTime.now());
    nuovaPosizione.setVeicolo(veicolo);

    // -------------------------------------------------
    // 4. SALVA POSIZIONE E CONTROLLA MOVIMENTO
    // -------------------------------------------------

    return Optional.of(salva(nuovaPosizione));
}

    @Transactional
    public Posizione salva(Posizione posizione) {
        if (posizione.getVeicolo() == null || posizione.getVeicolo().getTarga() == null) {
            if (posizione.getDataOra() == null) {
                posizione.setDataOra(LocalDateTime.now());
            }
            return archivio.save(posizione);
        }

        String targa = posizione.getVeicolo().getTarga();

        // Ricarichiamo il veicolo dal DB per assicurarci di avere la relazione Utente completa
        Veicolo veicolo = veicoloArchivio.findById(targa).orElse(posizione.getVeicolo());
        posizione.setVeicolo(veicolo);

        // Assicuriamoci che la data/ora sia sempre valorizzata
        if (posizione.getDataOra() == null) {
            posizione.setDataOra(LocalDateTime.now());
        }

        // Recuperiamo la posizione precedente PRIMA di salvare quella nuova
        Optional<Posizione> posizionePrecedente = archivio.findTopByVeicoloTargaOrderByDataOraDesc(targa);

        // Salviamo la nuova posizione
        Posizione posizioneSalvata = archivio.save(posizione);

        // Controllo movimento con motore spento
        Boolean motoreAcceso = veicolo.getMotoreAcceso();
        if (Boolean.FALSE.equals(motoreAcceso) && posizionePrecedente.isPresent()) {

            Posizione precedente = posizionePrecedente.get();

            // Evitiamo NullPointerException sulle coordinate
            if (precedente.getLatitudine() != null && precedente.getLongitudine() != null &&
                posizioneSalvata.getLatitudine() != null && posizioneSalvata.getLongitudine() != null) {

                double distanza = calcolaDistanzaInMetri(
                        precedente.getLatitudine(),
                        precedente.getLongitudine(),
                        posizioneSalvata.getLatitudine(),
                        posizioneSalvata.getLongitudine()
                );

                // Se si è spostato di almeno 10 metri a motore spento
                if (distanza >= 10.0) {

                    Evento evento = new Evento();
                    evento.setTipoEvento("MOVIMENTO_MOTORE_SPENTO");
                    evento.setDataOra(LocalDateTime.now());
                    evento.setRaggio(distanza);
                    evento.setVeicolo(veicolo);

                    Evento eventoSalvato = eventoArchivio.save(evento);

                    if (veicolo.getUtente() != null) {
                        Notifica notifica = new Notifica();
                        notifica.setMessaggio(
                                "ALLARME: Il veicolo " + targa + " si è mosso con il motore spento!"
                        );
                        notifica.setDataOra(LocalDateTime.now());
                        notifica.setLetta(false);
                        notifica.setUtente(veicolo.getUtente());
                        notifica.setEvento(eventoSalvato);

                        notificaArchivio.save(notifica);
                    }
                }
            }
        }

        return posizioneSalvata;
    }

    public void elimina(Long idPosizione) {
        archivio.deleteById(idPosizione);
    }

    // Formula di Haversine per calcolare la distanza reale in metri tra due punti GPS
    private double calcolaDistanzaInMetri(double lat1, double lon1, double lat2, double lon2) {
        final int R = 6371000; // Raggio della Terra in metri
        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }
}