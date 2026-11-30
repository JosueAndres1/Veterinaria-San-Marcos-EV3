package com.example.demo.service;

import com.example.demo.dto.Compra;
import com.example.demo.model.*;
import com.example.demo.repository.ProductoRepository;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
import static org.springframework.http.HttpStatus.*;

@Service
@Transactional
public class ProductoService {
    private final ProductoRepository productos;
    private final EntityManager em;
    private static final Set<String> OFERTAS = Set.of("VA001", "DE005", "ME021");

    public ProductoService(ProductoRepository productos, EntityManager em) {
        this.productos = productos;
        this.em = em;
    }
    public List<Producto> listar() {
        return productos.findAll(Sort.by("id"));
    }
    public Producto obtener(String id) {
        return productos.findById(id).orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Producto inexistente"));
    }
    private Producto bloquear(String id) {
        return productos.paraActualizar(id).orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Producto inexistente"));
    }
    public Producto crear(Producto nuevo) {
        if (productos.existsById(nuevo.id)) throw new ResponseStatusException(CONFLICT, "Código en uso");
        em.persist(nuevo);
        return nuevo;
    }
    public Producto editar(String id, Producto datos) {
        if (!id.equals(datos.id)) throw new ResponseStatusException(BAD_REQUEST, "El código debe coincidir");
        Producto p = bloquear(id);
        p.nombre = datos.nombre;
        p.descripcion = datos.descripcion;
        p.categoria = datos.categoria;
        p.imagen = datos.imagen;
        p.stock = datos.stock;
        p.precio = datos.precio;
        p.stockCritico = datos.stockCritico;
        return p;
    }
    public void eliminar(String id) {
        em.remove(bloquear(id));
    }
    public Comprobante comprar(Compra compra, String usuario) {
        Comprobante previo = em.find(Comprobante.class, compra.operacion());
        if (previo != null) return verificarTitular(previo, usuario);

        // Un orden estable de bloqueo evita que dos carritos bloqueen filas en orden inverso.
        Map<String, Producto> inventario = new TreeMap<>();
        for (String id : compra.productos().stream().map(Compra.Linea::id).sorted().toList()) {
            if (inventario.containsKey(id)) throw new ResponseStatusException(BAD_REQUEST, "Producto repetido");
            inventario.put(id, bloquear(id));
        }
        previo = em.find(Comprobante.class, compra.operacion());
        if (previo != null) return verificarTitular(previo, usuario);
        List<Comprobante.Detalle> detalles = new ArrayList<>();
        long total = compra.entrega().equals("despacho") ? 2990 : 0;
        for (Compra.Linea linea : compra.productos()) {
            Producto p = inventario.get(linea.id());
            long precio = OFERTAS.contains(p.id) ? Math.round(p.precio * 0.85) : p.precio;
            if (precio != linea.precio()) throw new ResponseStatusException(CONFLICT, "Cambió el precio de " + p.nombre);
            if (p.stock < linea.cantidad()) throw new ResponseStatusException(CONFLICT, "Stock insuficiente para " + p.nombre);
            total = Math.addExact(total, precio * linea.cantidad());
            p.stock -= linea.cantidad();
            detalles.add(new Comprobante.Detalle(p.nombre, linea.cantidad(), precio));
        }
        Comprobante recibo = new Comprobante();
        recibo.id = compra.operacion();
        recibo.usuario = usuario;
        recibo.total = total;
        recibo.fecha = java.time.Instant.now();
        recibo.entrega = compra.entrega();
        recibo.detalles = detalles;
        em.persist(recibo);
        return recibo;
    }
    public List<Comprobante> historial(String usuario) {
        return em.createQuery(
            "SELECT c FROM Comprobante c WHERE c.usuario = :usuario ORDER BY c.fecha DESC",
            Comprobante.class
        ).setParameter("usuario", usuario).getResultList();
    }

    private Comprobante verificarTitular(Comprobante recibo, String usuario) {
        if (!recibo.usuario.equals(usuario)) throw new ResponseStatusException(CONFLICT, "Operación en uso");
        return recibo;
    }
}
