from ..database import conectar, filas
from ..schemas.solicitud_schema import Solicitud, SolicitudNueva

CONSULTA_SOLICITUDES = """
    SELECT s.*, m.nombre AS mascotaNombre
    FROM dbo.Solicitudes AS s
    LEFT JOIN dbo.Mascotas AS m ON m.id = s.mascotaId
"""


class SolicitudRepositorio:
    def guardarSolicitud(self, nuevo: SolicitudNueva, usuario_id: int | None = None):
        with conectar() as cursor:
            cursor.execute(
                """INSERT INTO dbo.Solicitudes
                   (mascotaId, usuarioId, nombre, celular, distrito, tipoVivienda,
                    propiedadVivienda, hayNinos, otrasMascotas, motivo,
                    tiempoDisponible, compromiso)
                   OUTPUT INSERTED.id
                   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                nuevo.mascotaId, usuario_id, nuevo.nombre, nuevo.celular,
                nuevo.distrito, nuevo.tipoVivienda, nuevo.propiedadVivienda,
                nuevo.hayNinos, nuevo.otrasMascotas, nuevo.motivo,
                nuevo.tiempoDisponible, nuevo.compromiso,
            )
            solicitud_id = cursor.fetchone()[0]
            cursor.execute(
                CONSULTA_SOLICITUDES + " WHERE s.id = ?",
                solicitud_id,
            )
            return Solicitud(**filas(cursor)[0])

    def mostrarSolicitudes(self):
        with conectar() as cursor:
            cursor.execute(CONSULTA_SOLICITUDES + " ORDER BY s.id")
            return [Solicitud(**fila) for fila in filas(cursor)]

    def eliminarSolicitud(self, id: int):
        with conectar() as cursor:
            cursor.execute("DELETE FROM dbo.Solicitudes WHERE id = ?", id)
            return id if cursor.rowcount else None
