from datetime import datetime

from ..database import conectar, filas
from ..schemas.donacion import Donacion, DonacionNueva, DonacionActualizar


class DonacionRepositorio:
    def guardarDonacion(self, nuevo: DonacionNueva, usuario_id: int | None = None):
        with conectar() as cursor:
            cursor.execute(
                """INSERT INTO dbo.Donaciones
                   (usuarioId, monto, metodoPago, nombre, apellidos, correo, telefono,
                    direccion, ciudad, provincia, codigoPostal, fecha, estado)
                   OUTPUT INSERTED.*
                   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                usuario_id, nuevo.monto, nuevo.metodoPago, nuevo.nombre,
                nuevo.apellidos, nuevo.correo, nuevo.telefono, nuevo.direccion,
                nuevo.ciudad, nuevo.provincia, nuevo.codigoPostal,
                datetime.now(), "Pendiente",
            )
            return Donacion(**filas(cursor)[0])

    def mostrarDonaciones(self):
        with conectar() as cursor:
            cursor.execute("SELECT * FROM dbo.Donaciones ORDER BY id")
            return [Donacion(**fila) for fila in filas(cursor)]

    def actualizarDonacion(self, id: int, datos: DonacionActualizar):
        with conectar() as cursor:
            cursor.execute(
                "UPDATE dbo.Donaciones SET estado = ? OUTPUT INSERTED.* WHERE id = ?",
                datos.estado, id,
            )
            resultado = filas(cursor)
            return Donacion(**resultado[0]) if resultado else None

    def eliminarDonacion(self, id: int):
        with conectar() as cursor:
            cursor.execute("DELETE FROM dbo.Donaciones WHERE id = ?", id)
            return id if cursor.rowcount else None
