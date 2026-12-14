const API_URL = 'http://localhost:8080/api/reportes'

async function consultarReporte(ruta) {
    const token = localStorage.getItem('token')

    const respuesta = await fetch(`${API_URL}${ruta}`, {
        headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${token}`
        }
    })

    if (respuesta.status === 401) {
        throw new Error('Sesion vencida. Inicia sesion nuevamente.')
    }

    if (respuesta.status === 404 && ruta.startsWith('/ventas/')) {
        const id = ruta.split('/').pop()
        throw new Error(`La venta N° ${id} no existe en Oracle.`)
    }

    if (respuesta.status === 403) {
        throw new Error('No tienes permisos para realizar esta consulta.')
    }

    if (respuesta.status === 400) {
        throw new Error('Los datos ingresados no son validos.')
    }

    if (!respuesta.ok) {
        throw new Error(`Error HTTP ${respuesta.status}`)
    }

    return await respuesta.json()
}

export function verificarConexion() {
    return consultarReporte('/conexion')
}

export function obtenerInventario() {
    return consultarReporte('/inventario')
}

export function obtenerTotalProductos() {
    return consultarReporte('/total-productos')
}

export function obtenerTotalVenta(id) {
    return consultarReporte(`/ventas/${id}`)
}