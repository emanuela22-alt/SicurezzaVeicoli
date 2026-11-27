package it.progetto.sicurezzaveicoli.config;

import it.progetto.sicurezzaveicoli.sicurezza.JwtFiltro;
import org.springframework.context.annotation.*;

import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtFiltro jwtFiltro) throws Exception {

        http
            // Disabilitiamo CSRF perché utilizziamo API REST + JWT
            .csrf(csrf -> csrf.disable())

            // Regole di accesso
            .authorizeHttpRequests(auth -> auth

                // Il login e l'autenticazione non richiedono token
                .requestMatchers("/api/auth/**").permitAll()

                // Endpoint sbloccato per l'ESP32 (invio dati GPS/motore senza JWT)
                .requestMatchers("/api/posizioni/esp32").permitAll()

                // Tutte le altre API richiedono un JWT valido
                .requestMatchers("/api/**").authenticated()

                // Pagina principale e file statici liberi
                .requestMatchers(
                    "/",
                    "/index.html",
                    "/css/**",
                    "/js/**"
                ).permitAll()

                .anyRequest().permitAll()
            )

            // Inseriamo il nostro filtro JWT
            .addFilterBefore(
                jwtFiltro,
                UsernamePasswordAuthenticationFilter.class
            );

        return http.build();
    }
}