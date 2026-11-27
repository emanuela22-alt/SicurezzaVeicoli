package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;

@Entity
@Table(name = "dispositivi")
public class Dispositivo {
    @Id
    @Column(length = 50)
    private String macAddress;
    private String nomeDispositivo;
    private Boolean permesso;

    //relazione con dispositivo
    @ManyToOne
    @JoinColumn(name = "targa", nullable = false)
    private Veicolo veicolo;

    public Dispositivo() {}

    // Getter e Setter
    public String getMacAddress() { return macAddress; }
    public void setMacAddress(String macAddress) { this.macAddress = macAddress; }
    public String getNomeDispositivo() { return nomeDispositivo; }
    public void setNomeDispositivo(String nomeDispositivo) { this.nomeDispositivo = nomeDispositivo; }
    public Boolean getPermesso() { return permesso; }
    public void setPermesso(Boolean permesso) { this.permesso = permesso; }
    //per la relazione 
    public Veicolo getVeicolo() {
        return veicolo;
    }

    public void setVeicolo(Veicolo veicolo) {
        this.veicolo = veicolo;
    }
}
