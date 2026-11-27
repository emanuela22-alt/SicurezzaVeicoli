package it.progetto.sicurezzaveicoli.servizi;

import org.springframework.stereotype.Service;

@Service
public class GeoServizio {

    // Raggio medio della Terra in metri
    private static final double RAGGIO_TERRA = 6371000;

    public double calcolaDistanza(
            double latitudine1,
            double longitudine1,
            double latitudine2,
            double longitudine2) {

        double lat1 = Math.toRadians(latitudine1);
        double lat2 = Math.toRadians(latitudine2);

        double differenzaLatitudine =
                Math.toRadians(latitudine2 - latitudine1);

        double differenzaLongitudine =
                Math.toRadians(longitudine2 - longitudine1);

        double a =
                Math.sin(differenzaLatitudine / 2) *
                Math.sin(differenzaLatitudine / 2)
                +
                Math.cos(lat1) *
                Math.cos(lat2) *
                Math.sin(differenzaLongitudine / 2) *
                Math.sin(differenzaLongitudine / 2);

        double c =
                2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

        return RAGGIO_TERRA * c;
    }

    public boolean dentroArea(
            double latitudineVeicolo,
            double longitudineVeicolo,
            double latitudineArea,
            double longitudineArea,
            double raggioArea) {

        double distanza = calcolaDistanza(
                latitudineVeicolo,
                longitudineVeicolo,
                latitudineArea,
                longitudineArea
        );

        return distanza <= raggioArea;
    }
}