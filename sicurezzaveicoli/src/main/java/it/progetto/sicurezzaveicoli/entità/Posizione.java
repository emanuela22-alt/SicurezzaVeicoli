package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "posizioni")
public class Posizione {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idPosizione;

    private Double latitudine;
    private Double longitudine;
    private LocalDateTime dataOra;
    
    //relazione con Veicolo
    @ManyToOne
    @JoinColumn(name = "targa", nullable = false)
    private Veicolo veicolo;

    public Posizione() {}

    // Getter e Setter
    public Long getIdPosizione() { return idPosizione; }
    public void setIdPosizione(Long idPosizione) { this.idPosizione = idPosizione; }
    public Double getLatitudine() { return latitudine; }
    public void setLatitudine(Double latitudine) { this.latitudine = latitudine; }
    public Double getLongitudine() { return longitudine; }
    public void setLongitudine(Double longitudine) { this.longitudine = longitudine; }
    public LocalDateTime getDataOra() { return dataOra; }
    public void setDataOra(LocalDateTime dataOra) { this.dataOra = dataOra; }
    
    //per la relazione 
    public Veicolo getVeicolo() {
    return veicolo;
    }

    public void setVeicolo(Veicolo veicolo) {
        this.veicolo = veicolo;
    }
}