package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "eventi")

public class Evento {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idEvento;

    private LocalDateTime dataOra;
    private String tipoEvento;
    private Double raggio;
    //RELAZIONE: Molti eventi possono essere collegati a UN solo Veicolo
    @ManyToOne
    @JoinColumn(name = "targa", nullable = false) // crea la Foreign Key "targa" su Supabase
    private Veicolo veicolo;

    public Evento() {}

    // Getter e Setter
    public Long getIdEvento() { return idEvento; }
    public void setIdEvento(Long idEvento) { this.idEvento = idEvento; }

    public LocalDateTime getDataOra() { return dataOra; }
    public void setDataOra(LocalDateTime dataOra) { this.dataOra = dataOra; }

    public String getTipoEvento() { return tipoEvento; }
    public void setTipoEvento(String tipoEvento) { this.tipoEvento = tipoEvento; }

    public Double getRaggio() { return raggio; }
    public void setRaggio(Double raggio) { this.raggio = raggio; }
    
    //per la relazione
    public Veicolo getVeicolo() {
    return veicolo;
    }

    public void setVeicolo(Veicolo veicolo) {
    this.veicolo = veicolo;
    }
}