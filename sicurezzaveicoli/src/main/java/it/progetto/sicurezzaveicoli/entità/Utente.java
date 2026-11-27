package it.progetto.sicurezzaveicoli.entità;
import jakarta.persistence.*;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonProperty;


@Entity
@Table(name = "utenti")
public class Utente {
    @Id
    @Column(name = "codice_fiscale", length = 16, nullable = false)
    private String codiceFiscale;
    private String nome;
    private String cognome;

    //per non vedere la password nel GET
    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    @Column(nullable = false)
    private String password;

    @Column(unique = true, nullable = false)
    private String email;

    //relazione 1 a N con veicolo
    @OneToMany(mappedBy = "utente")
    private List<Veicolo> veicoli;

    public Utente() {}

    public Utente(String codiceFiscale, String nome, String cognome, String email, String password) {
        this.codiceFiscale = codiceFiscale;
        this.nome = nome;
        this.cognome = cognome;
        this.email = email;
        this.password = password;
    }

    // Getter e Setter
    public String getCodiceFiscale() { 
        return codiceFiscale; 
    }
    
    public void setCodiceFiscale(String codiceFiscale) { 
        this.codiceFiscale = codiceFiscale; 
    }

    public String getNome() { 
        return nome; 
    }
    
    public void setNome(String nome) { 
        this.nome = nome; 
    }

    public String getCognome() { 
        return cognome; 
    }
    
    public void setCognome(String cognome) { 
        this.cognome = cognome; 
    }

    public String getEmail() { 
        return email; 
    }
    
    public void setEmail(String email) { 
        this.email = email; 
    }

    public String getPassword() { 
        return password; 
    }
    
    public void setPassword(String password) { 
        this.password = password; 
    }
}