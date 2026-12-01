from pydantic import BaseModel, EmailStr, Field


class ContactoNuevo(BaseModel):
    nombre: str = Field(min_length=1)
    ciudad: str = ''
    correo: EmailStr
    telefono: str = ''
    mensaje: str = Field(min_length=1)


class Contacto(ContactoNuevo):
    id: int
    usuarioId: int | None = None
