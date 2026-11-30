package com.example.demo.config;

import com.example.demo.model.Producto;
import com.example.demo.model.Rol;
import com.example.demo.model.Usuario;
import com.example.demo.repository.ProductoRepository;
import com.example.demo.repository.UsuarioRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
public class DataInitializer {

    @Bean
    public CommandLineRunner cargarDatos(
            UsuarioRepository usuarios,
            ProductoRepository productos,
            tools.jackson.databind.ObjectMapper mapper,
            PasswordEncoder encoder) {

        return args -> {
            if (usuarios.count() == 0) {

                usuarios.save(new Usuario("admin",
                        encoder.encode(System.getenv("ADMIN_PASSWORD")),
                        Rol.ADMIN));

                usuarios.save(new Usuario("cliente",
                        encoder.encode(System.getenv("CLIENTE_PASSWORD")),
                        Rol.CLIENTE));

                try (var archivo = new org.springframework.core.io.ClassPathResource("catalogo.json").getInputStream()) {
                    productos.saveAll(java.util.Arrays.asList(
                            mapper.readValue(archivo, Producto[].class)));
                }
            }
        };
    }
}