from ..repositories.contacto_repository import ContactoRepositorio
from ..schemas.contacto_schema import ContactoNuevo


class ContactoServicio:
    def __init__(self):
        self.__contactoRepositorio = ContactoRepositorio()

    def guardarContacto(self, contactoNuevo: ContactoNuevo, usuario_id: int | None = None):
        return self.__contactoRepositorio.guardarContacto(contactoNuevo, usuario_id)

    def mostrarContactos(self):
        return self.__contactoRepositorio.mostrarContactos()

    def eliminarContacto(self, id: int):
        return self.__contactoRepositorio.eliminarContacto(id)
