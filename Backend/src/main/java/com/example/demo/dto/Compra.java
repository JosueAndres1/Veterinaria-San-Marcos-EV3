package com.example.demo.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.List;
import java.util.UUID;

public record Compra(@NotNull UUID operacion, @NotBlank @Pattern(regexp="retiro|despacho") String entrega,
                     @NotEmpty @Size(max=100) List<@NotNull @Valid Linea> productos) {
    public record Linea(@NotBlank String id, @NotNull @Positive Integer cantidad, @NotNull @Positive Integer precio) {}
}
