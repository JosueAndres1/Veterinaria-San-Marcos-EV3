package cl.veterinariasanmarcos.backend.controller;

import cl.veterinariasanmarcos.backend.service.OracleService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.sql.*;
import java.util.*;

@RestController
@RequestMapping("/api/reportes")
public class ReporteController {

    private final OracleService oracleService;

    public ReporteController(OracleService oracleService) {
        this.oracleService = oracleService;
    }

    // Comprueba la conexion con Oracle
    @GetMapping("/conexion")
    public Map<String, Object> conexion() throws SQLException {

        try (Connection conn = oracleService.conectar()) {
            return Map.of(
                "estado", "Conectado",
                "baseDatos", "Oracle FreeSQL"
            );
        }
    }

    // Funcion PL/SQL sin parametros
    @GetMapping("/total-productos")
    public Map<String, Object> totalProductos() throws SQLException {

        String sql = "SELECT contar_productos FROM dual";

        try (Connection conn = oracleService.conectar();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            rs.next();

            return Map.of("totalProductos", rs.getInt(1));
        }
    }

    // Funcion PL/SQL con parametros
    @GetMapping("/ventas/{id}")
    public Map<String, Object> totalVenta(
            @PathVariable("id") int id) throws SQLException {

        if (id <= 0) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "El ID de venta debe ser mayor que cero"
            );
        }

        String sql = """
            SELECT pkg_petmarket.calcular_total_venta(id_venta)
            FROM venta
            WHERE id_venta = ?
            """;

        try (Connection conn = oracleService.conectar();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    throw new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "La venta N° " + id + " no existe en Oracle"
                    );
                }

                return Map.of(
                    "idVenta", id,
                    "totalVenta", rs.getLong(1)
                );
            }
        }
    }

    // Reporte de inventario Oracle
    @GetMapping("/inventario")
    public List<Map<String, Object>> inventario() throws SQLException {

        List<Map<String, Object>> productos = new ArrayList<>();

        String sql = """
            SELECT id_producto, nombre, precio, stock, stock_minimo
            FROM producto
            ORDER BY id_producto
            """;

        try (Connection conn = oracleService.conectar();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> producto = new LinkedHashMap<>();

                producto.put("id", rs.getInt("id_producto"));
                producto.put("nombre", rs.getString("nombre"));
                producto.put("precio", rs.getLong("precio"));
                producto.put("stock", rs.getInt("stock"));
                producto.put("stockMinimo", rs.getInt("stock_minimo"));

                productos.add(producto);
            }
        }

        return productos;
    }
}