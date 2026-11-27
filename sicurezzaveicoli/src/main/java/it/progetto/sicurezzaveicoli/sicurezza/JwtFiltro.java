package it.progetto.sicurezzaveicoli.sicurezza;

import it.progetto.sicurezzaveicoli.servizi.JwtServizio;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.Collections;

@Component
public class JwtFiltro extends OncePerRequestFilter {

    private final JwtServizio jwtServizio;

    public JwtFiltro(JwtServizio jwtServizio) {
        this.jwtServizio = jwtServizio;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain)
            throws ServletException, IOException {

        String header = request.getHeader("Authorization");

        if (header != null && header.startsWith("Bearer ")) {

            String token = header.substring(7);

            if (jwtServizio.tokenValido(token)) {

                String email = jwtServizio.estraiEmail(token);

                UsernamePasswordAuthenticationToken autenticazione =
                        new UsernamePasswordAuthenticationToken(
                                email,
                                null,
                                Collections.emptyList()
                        );

                SecurityContextHolder
                        .getContext()
                        .setAuthentication(autenticazione);
            }
        }

        filterChain.doFilter(request, response);
    }
}