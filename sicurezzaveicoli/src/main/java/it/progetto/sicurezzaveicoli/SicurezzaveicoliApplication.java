package it.progetto.sicurezzaveicoli;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;

@SpringBootApplication
@ComponentScan(basePackages = "it.progetto.sicurezzaveicoli")

public class SicurezzaveicoliApplication {
	public static void main(String[] args) {
			SpringApplication.run(SicurezzaveicoliApplication.class, args);
				}
				}
