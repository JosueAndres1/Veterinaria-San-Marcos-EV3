package com.example.demo.model;

import jakarta.persistence.*;
import java.util.*;
import java.time.Instant;

@Entity
public class Comprobante {
    @Id public UUID id;
    public String usuario;
    public long total;
    public Instant fecha;
    public String entrega;

    @ElementCollection(fetch = FetchType.EAGER)
    public List<Detalle> detalles = new ArrayList<>();

    @Embeddable
    public static class Detalle {
        public String nombre;
        public int cantidad;
        public long precio;

        public Detalle() {}

        public Detalle(String nombre, int cantidad, long precio) {
            this.nombre = nombre;
            this.cantidad = cantidad;
            this.precio = precio;
        }
    }
}