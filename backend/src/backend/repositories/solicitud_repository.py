from ..database import conectar, filas
from ..schemas.solicitud_schema import Solicitud, SolicitudNueva


class SolicitudRepositorio:
    def guardarSolicitud(self, nuevo: SolicitudNueva, usuario_id: int | None = None):
        with conectar() as cursor:
            cursor.execute(
                """INSERT INTO dbo.Solicitudes
                   (mascotaId, usuarioId, nombre, celular, distrito, tipoVivienda,
                    propiedadVivienda, hayNinos, otrasMascotas, motivo,
                    tiempoDisponible, compromiso)
                   OUTPUT INSERTED.*
                   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                nuevo.mascotaId, usuario_id, nuevo.nombre, nuevo.celular,
                nuevo.distrito, nuevo.tipoVivienda, nuevo.propiedadVivienda,
                nuevo.hayNinos, nuevo.otrasMascotas, nuevo.motivo,
                nuevo.tiempoDisponible, nuevo.compromiso,
            )
            return Solicitud(**filas(cursor)[0])

    def mostrarSolicitudes(self):
        with conectar() as cursor:
            cursor.execute("SELECT * FROM dbo.Solicitudes ORDER BY id")
            return [Solicitud(**fila) for fila in filas(cursor)]

    def eliminarSolicitud(self, id: int):
        with conectar() as cursor:
            cursor.execute("DELETE FROM dbo.Solicitudes WHERE id = ?", id)
            return id if cursor.rowcount else None
