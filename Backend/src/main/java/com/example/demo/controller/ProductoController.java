package com.example.demo.controller;

import com.example.demo.dto.Compra;
import com.example.demo.model.*;
import com.example.demo.service.ProductoService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/productos")
public class ProductoController {
    private final ProductoService servicio;
    public ProductoController(ProductoService servicio) { this.servicio = servicio; }

    @GetMapping
    public List<Producto> listar() { return servicio.listar(); }

    @GetMapping("/{id}")
    public Producto obtener(@PathVariable String id) { return servicio.obtener(id); }

    @PostMapping @ResponseStatus(HttpStatus.CREATED)
    public Producto crear(@Valid @RequestBody Producto producto) { return servicio.crear(producto); }

    @PutMapping("/{id}")
    public Producto editar(@PathVariable String id, @Valid @RequestBody Producto producto) {
        return servicio.editar(id, producto);
    }
    @DeleteMapping("/{id}") @ResponseStatus(HttpStatus.NO_CONTENT)
    public void eliminar(@PathVariable String id) { servicio.eliminar(id); }

    @GetMapping("/historial")
    public List<Comprobante> historial(Principal principal) {
        return servicio.historial(principal.getName());
    }

    @PostMapping("/compra")
    public Comprobante comprar(@Valid @RequestBody Compra compra, Principal principal) {
        return servicio.comprar(compra, principal.getName());
    }
}
