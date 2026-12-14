import { useState, useEffect } from 'react'
import { Navigate, Link } from 'react-router-dom'
import { estaAutenticado } from '../services/authService.js'
import {
    verificarConexion,
    obtenerInventario,
    obtenerTotalProductos,
    obtenerTotalVenta
} from '../services/reporteService.js'

import './Reportes.css'

export default function Reportes() {

    const [conexion, setConexion] = useState('Verificando...')
    const [productos, setProductos] = useState([])
    const [total, setTotal] = useState(0)
    const [idVenta, setIdVenta] = useState('1')
    const [venta, setVenta] = useState(null)
    const [error, setError] = useState('')
    const [cargando, setCargando] = useState(true)

    const autorizado =
        estaAutenticado() &&
        localStorage.getItem('rol') === 'ADMIN'

    const formatoPrecio = valor =>
        Number(valor).toLocaleString('es-CL', {
            style: 'currency',
            currency: 'CLP'
        })

    async function cargarReportes() {
        setCargando(true)
        setError('')

        try {
            const estado = await verificarConexion()
            setConexion(estado.estado)

            const inventario = await obtenerInventario()
            const cantidad = await obtenerTotalProductos()

            setProductos(inventario)
            setTotal(cantidad.totalProductos)

        } catch (error) {
            setError('Error al consultar Oracle: ' + error.message)
        } finally {
            setCargando(false)
        }
    }

    useEffect(() => {
        if (autorizado) {
            cargarReportes()
        }
    }, [autorizado])

    async function consultarVenta(evento) {
        evento.preventDefault()
        setError('')
        setVenta(null)

        try {
            const resultado = await obtenerTotalVenta(idVenta)
            setVenta(resultado)
        } catch (error) {
            setError('Error al consultar venta: ' + error.message)
        }
    }

    if (!autorizado) {
        return <Navigate to="/login" replace />
    }

    return (
        <div className="v-pagina reportes-pagina">

            <header className="reportes-cabecera">
                <div>
                    <h1>Reportes PetMarket</h1>
                    <p>Información obtenida desde Oracle FreeSQL</p>
                </div>

                <Link to="/admin" className="v-boton">
                    Volver al administrador
                </Link>
            </header>

            <div className="reportes-resumen">

                <div className="reporte-tarjeta">
                    <h3>Base de datos SQL</h3>
                    <strong>Oracle FreeSQL</strong>
                    <p>Estado: {conexion}</p>
                </div>

                <div className="reporte-tarjeta">
                    <h3>Total de productos</h3>
                    <strong>{cargando ? '...' : total}</strong>
                    <p>Inventario registrado en Oracle</p>
                </div>

                <div className="reporte-tarjeta">
                    <h3>Stock crítico</h3>
                    <strong>
                        {cargando ? '...' : productos.filter(
                            p => p.stock <= p.stockMinimo
                        ).length}
                    </strong>
                    <p>Productos que requieren reposición</p>
                </div>

            </div>

            {error && (
                <p className="reporte-error" role="alert">
                    {error}
                </p>
            )}

            <section className="reporte-seccion">

                <h2>Consulta de ventas</h2>

                <p>
                    Consulta el total de una venta registrada
                    en la base de datos Oracle.
                </p>

                <form
                    className="reporte-formulario"
                    onSubmit={consultarVenta}
                >
                    <label>
                        ID de venta
                        <input
                            type="number"
                            min="1"
                            step="1"
                            required
                            value={idVenta}
                            onChange={e => setIdVenta(e.target.value)}
                        />
                    </label>

                    <button className="v-boton" type="submit">
                        Consultar venta
                    </button>
                </form>

                {venta && (
                    <div className="reporte-resultado">
                        <p>Venta N° {venta.idVenta}</p>
                        <h2>{formatoPrecio(venta.totalVenta)}</h2>
                    </div>
                )}

            </section>

            <section className="reporte-seccion">

                <h2>Inventario Oracle</h2>

                <button
                    className="v-boton"
                    onClick={cargarReportes}
                    disabled={cargando}
                >
                    Actualizar reportes
                </button>

                {cargando ? (
                    <p>Cargando inventario...</p>
                ) : (
                    <div className="reporte-tabla-contenedor">
                        <table className="reporte-tabla">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Producto</th>
                                    <th>Precio</th>
                                    <th>Stock</th>
                                    <th>Stock mínimo</th>
                                    <th>Estado</th>
                                </tr>
                            </thead>

                            <tbody>
                                {productos.map(producto => (
                                    <tr key={producto.id}>
                                        <td>{producto.id}</td>
                                        <td>{producto.nombre}</td>
                                        <td>
                                            {formatoPrecio(producto.precio)}
                                        </td>
                                        <td>{producto.stock}</td>
                                        <td>{producto.stockMinimo}</td>
                                        <td>
                                            {producto.stock <= producto.stockMinimo
                                                ? <span className="stock-critico">
                                                    Reponer
                                                  </span>
                                                : <span className="stock-normal">
                                                    Disponible
                                                  </span>
                                            }
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                )}

            </section>

        </div>
    )
}