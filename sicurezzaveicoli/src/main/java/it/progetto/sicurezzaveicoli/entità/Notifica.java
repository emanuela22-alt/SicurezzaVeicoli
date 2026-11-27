package it.progetto.sicurezzaveicoli.entità;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "notifiche")
public class Notifica {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idNotifica;

    private String messaggio;
    private LocalDateTime dataOra;
    private Boolean letta;

    // Una notifica appartiene a un solo utente
    @ManyToOne
    @JoinColumn(name = "codice_fiscale", nullable = false)
    private Utente utente;

    // Una notifica può riferirsi a un evento
    @ManyToOne
    @JoinColumn(name = "id_evento")
    private Evento evento;

    public Notifica() {}

    public Long getIdNotifica() {
        return idNotifica;
    }

    public void setIdNotifica(Long idNotifica) {
        this.idNotifica = idNotifica;
    }

    public String getMessaggio() {
        return messaggio;
    }

    public void setMessaggio(String messaggio) {
        this.messaggio = messaggio;
    }

    public LocalDateTime getDataOra() {
        return dataOra;
    }

    public void setDataOra(LocalDateTime dataOra) {
        this.dataOra = dataOra;
    }

    public Boolean getLetta() {
        return letta;
    }

    public void setLetta(Boolean letta) {
        this.letta = letta;
    }

    public Utente getUtente() {
        return utente;
    }

    public void setUtente(Utente utente) {
        this.utente = utente;
    }

    public Evento getEvento() {
        return evento;
    }

    public void setEvento(Evento evento) {
        this.evento = evento;
    }
}