package it.progetto.sicurezzaveicoli.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class StatoVeicolo {
    private String targa;
    private Double latitudine;
    private Double longitudine;

    @JsonProperty("motoreAcceso")
    private boolean motoreAcceso;

    public StatoVeicolo() {}

    public String getTarga() { return targa; }
    public void setTarga(String targa) { this.targa = targa; }

    public Double getLatitudine() { return latitudine; }
    public void setLatitudine(Double latitudine) { this.latitudine = latitudine; }

    public Double getLongitudine() { return longitudine; }
    public void setLongitudine(Double longitudine) { this.longitudine = longitudine; }

    public boolean isMotoreAcceso() { return motoreAcceso; }
    public void setMotoreAcceso(boolean motoreAcceso) { this.motoreAcceso = motoreAcceso; }
}