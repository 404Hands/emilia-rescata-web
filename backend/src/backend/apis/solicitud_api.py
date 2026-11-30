from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status

from .inicio_sesion_api import verificar_sesion, verificar_sesion_opcional
from ..services.exceptions import MascotaNotFoundError
from ..services.solicitud_services import SolicitudServicio
from ..schemas.solicitud_schema import SolicitudNueva

rutasSolicitud = APIRouter(prefix='/solicitudes', tags=['Solicitudes'])

servicio = SolicitudServicio()


@rutasSolicitud.post('/')
def guardarSolicitud(
    solicitudNueva: SolicitudNueva,
    usuario_id: Annotated[int | None, Depends(verificar_sesion_opcional)],
):
    try:
        return servicio.guardarSolicitud(solicitudNueva, usuario_id)
    except MascotaNotFoundError:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e)
        )


@rutasSolicitud.get('/', dependencies=[Depends(verificar_sesion)])
def mostrarSolicitudes():
    return servicio.mostrarSolicitudes()


@rutasSolicitud.delete('/{id}', dependencies=[Depends(verificar_sesion)])
def eliminarSolicitud(id: int):
    try:
        return servicio.eliminarSolicitud(id)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e)
        )
