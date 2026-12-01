from typing import Literal

from pydantic import BaseModel, Field, field_validator


class SolicitudNueva(BaseModel):
    mascotaId: int | None = Field(default=None, gt=0)
    nombre: str = Field(min_length=1)
    celular: str = Field(pattern=r'^\d{9}$')
    distrito: str = Field(min_length=1)
    tipoVivienda: str = Field(min_length=1)
    propiedadVivienda: str = Field(min_length=1)
    hayNinos: str = Field(min_length=1)
    otrasMascotas: str = Field(min_length=1)
    motivo: str = Field(min_length=1)
    tiempoDisponible: str = Field(min_length=1)
    compromiso: Literal['Sí']

    @field_validator('compromiso', mode='before')
    @classmethod
    def convertir_compromiso(cls, valor: object) -> object:
        """Acepta el booleano del formulario y lo guarda como texto."""
        if isinstance(valor, bool):
            return 'Sí' if valor else 'No'
        return valor


class Solicitud(SolicitudNueva):
    id: int
    usuarioId: int | None = None
    mascotaNombre: str | None = None
