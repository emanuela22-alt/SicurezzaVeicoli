package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;
import java.util.List;

@Entity
@Table(name = "veicoli")
public class Veicolo {

    @Id
    @Column(length = 20)
    private String targa;
    private String marca;
    private String modello;
    private Boolean motoreAcceso = false;
  
    //relazione 1 a N con eventi
    @OneToMany(mappedBy = "veicolo")
    private List <Evento> eventi;

    //relazione 1 a N con aree sicure
    @OneToMany(mappedBy = "veicolo")
    private List <AreaSicura> aree;

    //relazione 1 a N con posizione
    @OneToMany(mappedBy = "veicolo")
    private List <Posizione> posizioni;

    //relazione 1 a N con dispositivo
    @OneToMany(mappedBy = "veicolo")
    private List<Dispositivo> dispositivi;
    
    @ManyToOne
    @JoinColumn(name = "codice_fiscale", nullable = false)
    private Utente utente;
    
    //relazione N a 1 con Utente
    public Veicolo() {}

    public Veicolo(String targa, String marca, String modello) {
        this.targa = targa;
        this.marca = marca;
        this.modello = modello;
    }

    // Getter e Setter
    public String getTarga() { return targa; }
    public void setTarga(String targa) { this.targa = targa; }
    public String getMarca() { return marca; }
    public void setMarca(String marca) { this.marca = marca; }
    public String getModello() { return modello; }
    public void setModello(String modello) { this.modello = modello; }
    //per la relazione
    public Utente getUtente() { 
    return utente; 
    }

    public void setUtente(Utente utente) { 
        this.utente = utente; 
    }
    public Boolean getMotoreAcceso() {
    return motoreAcceso;
}

public void setMotoreAcceso(Boolean motoreAcceso) {
    this.motoreAcceso = motoreAcceso;
}

}