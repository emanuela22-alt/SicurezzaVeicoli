package it.progetto.sicurezzaveicoli.dto;

public class LoginRichiesta {

    private String email;
    private String password;

    public LoginRichiesta() {}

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