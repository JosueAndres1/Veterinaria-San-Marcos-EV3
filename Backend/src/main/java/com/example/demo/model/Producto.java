package com.example.demo.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;

@Entity
public class Producto {
    @Id @NotBlank @Pattern(regexp = "[A-Z0-9_-]{1,32}")
    public String id;

    @NotBlank @Size(max = 100)
    public String nombre;

    @NotBlank @Size(max = 80)
    public String categoria;

    @NotBlank @Size(max = 300) @Column(length = 300)
    public String descripcion;

    @Size(max = 500) @Column(length = 500)
    public String imagen;

    @NotNull @Positive
    public Integer precio;

    @NotNull @PositiveOrZero
    public Integer stock;

    @PositiveOrZero
    public int stockCritico;
}
