package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;
@Entity
@Table(name = "aree_sicure")
public class AreaSicura {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idArea;

    private Double latitudine;
    private Double longitudine;
    private Double raggio;

    //relazione con veicolo
    @ManyToOne
    @JoinColumn(name = "targa", nullable = false)
    private Veicolo veicolo;

    public AreaSicura() {}

    // Getter e Setter
    public Long getIdArea() { return idArea; }
    public void setIdArea(Long idArea) { this.idArea = idArea; }
    public Double getLatitudine() { return latitudine; }
    public void setLatitudine(Double latitudine) { this.latitudine = latitudine; }
    public Double getLongitudine() { return longitudine; }
    public void setLongitudine(Double longitudine) { this.longitudine = longitudine; }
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

