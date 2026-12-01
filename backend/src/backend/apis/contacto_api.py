from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status

from .inicio_sesion_api import verificar_sesion, verificar_sesion_opcional
from ..services.contacto_services import ContactoServicio
from ..schemas.contacto_schema import ContactoNuevo

rutasContacto = APIRouter(prefix='/contactos', tags=['Contactos'])

servicio = ContactoServicio()


@rutasContacto.post('/')
def guardarContacto(
    contactoNuevo: ContactoNuevo,
    usuario_id: Annotated[int | None, Depends(verificar_sesion_opcional)],
):
    try:
        return servicio.guardarContacto(contactoNuevo, usuario_id)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e)
        )


@rutasContacto.get('/', dependencies=[Depends(verificar_sesion)])
def mostrarContactos():
    return servicio.mostrarContactos()


@rutasContacto.delete('/{id}', dependencies=[Depends(verificar_sesion)])
def eliminarContacto(id: int):
    try:
        return servicio.eliminarContacto(id)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e)
        )
