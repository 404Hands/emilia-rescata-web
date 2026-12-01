from ..repositories.solicitud_repository import SolicitudRepositorio
from ..schemas.solicitud_schema import SolicitudNueva
from .exceptions import MascotaNotFoundError
from .mascotas import mascota_service


class SolicitudServicio:
    def __init__(self):
        self.__solicitudRepositorio = SolicitudRepositorio()

    def guardarSolicitud(
        self, solicitudNueva: SolicitudNueva, usuario_id: int | None = None
    ):
        if solicitudNueva.mascotaId is not None and not mascota_service.existe(
            solicitudNueva.mascotaId
        ):
            raise MascotaNotFoundError(solicitudNueva.mascotaId)
        return self.__solicitudRepositorio.guardarSolicitud(solicitudNueva, usuario_id)

    def mostrarSolicitudes(self):
        return self.__solicitudRepositorio.mostrarSolicitudes()

    def eliminarSolicitud(self, id: int):
        return self.__solicitudRepositorio.eliminarSolicitud(id)
