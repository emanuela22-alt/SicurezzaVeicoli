package it.progetto.sicurezzaveicoli.dto;

public class LoginRisposta {

    private String token;
    private String codiceFiscale;
    private String email;

    public LoginRisposta() {}

    public LoginRisposta(String token, String codiceFiscale, String email) {
        this.token = token;
        this.codiceFiscale = codiceFiscale;
        this.email = email;
    }

    public String getToken() {
        return token;
    }

    public void setToken(String token) {
        this.token = token;
    }

    public String getCodiceFiscale() {
        return codiceFiscale;
    }

    public void setCodiceFiscale(String codiceFiscale) {
        this.codiceFiscale = codiceFiscale;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }
}