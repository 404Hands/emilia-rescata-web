from ..database import conectar, filas
from ..schemas.contacto_schema import Contacto, ContactoNuevo


class ContactoRepositorio:
    def guardarContacto(self, nuevo: ContactoNuevo, usuario_id: int | None = None):
        with conectar() as cursor:
            cursor.execute(
                """INSERT INTO dbo.Contactos
                   (usuarioId, nombre, ciudad, correo, telefono, mensaje)
                   OUTPUT INSERTED.*
                   VALUES (?, ?, ?, ?, ?, ?)""",
                usuario_id, nuevo.nombre, nuevo.ciudad, nuevo.correo,
                nuevo.telefono, nuevo.mensaje,
            )
            return Contacto(**filas(cursor)[0])

    def mostrarContactos(self):
        with conectar() as cursor:
            cursor.execute("SELECT * FROM dbo.Contactos ORDER BY id")
            return [Contacto(**fila) for fila in filas(cursor)]

    def eliminarContacto(self, id: int):
        with conectar() as cursor:
            cursor.execute("DELETE FROM dbo.Contactos WHERE id = ?", id)
            return id if cursor.rowcount else None
