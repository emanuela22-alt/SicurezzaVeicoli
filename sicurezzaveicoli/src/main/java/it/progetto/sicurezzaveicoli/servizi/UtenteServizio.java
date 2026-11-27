package it.progetto.sicurezzaveicoli.servizi;

import it.progetto.sicurezzaveicoli.archivio.UtenteArchivio;
import it.progetto.sicurezzaveicoli.entità.Utente;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.core.context.SecurityContextHolder; // <-- Import Aggiunto
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.Random;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class UtenteServizio {

    private final UtenteArchivio archivio;
    private final PasswordEncoder passwordEncoder;
    private final JavaMailSender mailSender;

    private final ConcurrentHashMap<String, String> codiciOTP = new ConcurrentHashMap<>();

    public UtenteServizio(UtenteArchivio archivio, PasswordEncoder passwordEncoder, JavaMailSender mailSender) {
        this.archivio = archivio;
        this.passwordEncoder = passwordEncoder;
        this.mailSender = mailSender;
    }

    public boolean inviaCodiceRecupero(String email) {
    Optional<Utente> utenteOpt = archivio.findByEmail(email);
    if (utenteOpt.isEmpty()) {
        return false;
    }

    String codice = String.format("%06d", new Random().nextInt(900000) + 100000);
    codiciOTP.put(email, codice);

    try {
        SimpleMailMessage messaggio = new SimpleMailMessage();
        
        messaggio.setFrom("Sicurezza Veicoli <sicurezzaveicoli@gmail.com>");
        
        messaggio.setTo(email);
        messaggio.setSubject("Codice di Recupero Password - Sicurezza Veicoli");
        messaggio.setText("Il tuo codice OTP per reimpostare la password è: " + codice);
        mailSender.send(messaggio);
        return true;
    } catch (Exception e) {
        e.printStackTrace();
        return false;
    }
}

    public boolean ripristinaPasswordDimenticata(String email, String codice, String nuovaPassword) {
        String codiceSalvato = codiciOTP.get(email);

        if (codiceSalvato == null || !codiceSalvato.equals(codice)) {
            return false;
        }

        Optional<Utente> utenteOpt = archivio.findByEmail(email);
        if (utenteOpt.isEmpty()) {
            return false;
        }

        Utente utente = utenteOpt.get();
        
        utente.setPassword(passwordEncoder.encode(nuovaPassword));
        archivio.save(utente);

        codiciOTP.remove(email);

        return true;
    }

    private String getEmailUtenteLoggato() {
        return SecurityContextHolder.getContext().getAuthentication().getName();
    }

    public Optional<Utente> trovaMioProfilo() {
        String email = getEmailUtenteLoggato();
        return archivio.findByEmail(email);
    }

    public Optional<Utente> trovaPerEmail(String email) {
        return archivio.findByEmail(email);
    }

    public boolean cambiaPassword(String passwordAttuale, String nuovaPassword) {
        String email = getEmailUtenteLoggato();
        Optional<Utente> utenteOpt = archivio.findByEmail(email);

        if (utenteOpt.isEmpty()) return false;

        Utente utente = utenteOpt.get();

        if (!passwordEncoder.matches(passwordAttuale, utente.getPassword())) {
            return false;
        }

        if (nuovaPassword == null || nuovaPassword.isBlank()) {
            return false;
        }

        utente.setPassword(passwordEncoder.encode(nuovaPassword));
        archivio.save(utente);

        return true;
    }

    public Optional<Utente> trovaPerCodiceFiscale(String codiceFiscale) {
        return archivio.findById(codiceFiscale);
    }

    public Utente salva(Utente utente) {
        if (utente.getPassword() != null && !utente.getPassword().startsWith("$2a$")) {
            utente.setPassword(passwordEncoder.encode(utente.getPassword()));
        }
        return archivio.save(utente);
    }

    public Optional<Utente> aggiornaMioProfilo(Utente datiAggiornati) {
        String email = getEmailUtenteLoggato();
        Optional<Utente> utenteOpt = archivio.findByEmail(email);

        if (utenteOpt.isPresent()) {
            Utente utenteEsistente = utenteOpt.get();
            if (datiAggiornati.getNome() != null) utenteEsistente.setNome(datiAggiornati.getNome());
            if (datiAggiornati.getCognome() != null) utenteEsistente.setCognome(datiAggiornati.getCognome());
            return Optional.of(archivio.save(utenteEsistente));
        }

        return Optional.empty();
    }

    public boolean eliminaMioProfilo() {
        String email = getEmailUtenteLoggato();
        Optional<Utente> utenteOpt = archivio.findByEmail(email);

        if (utenteOpt.isPresent()) {
            archivio.delete(utenteOpt.get());
            return true;
        }
        return false;
    }
}