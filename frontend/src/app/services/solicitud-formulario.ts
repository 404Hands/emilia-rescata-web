import { inject, Service, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, tap } from 'rxjs';

import { environment } from '../../environments/environment';
import { SolicitudFormulario } from '../interfaces/solicitud-formulario';

export interface SolicitudRegistrada
  extends Omit<SolicitudFormulario, 'compromiso'> {
  id: number;
  compromiso: string;
  mascotaNombre?: string | null;
}

const solicitudVacia: SolicitudFormulario = {
  mascotaId: null,
  nombre: '',
  celular: '',
  distrito: '',
  tipoVivienda: '',
  propiedadVivienda: '',
  hayNinos: '',
  otrasMascotas: '',
  motivo: '',
  tiempoDisponible: '',
  compromiso: false,
};

@Service()
export class SolicitudFormularioService {
  private readonly http = inject(HttpClient);
  private readonly url = `${environment.apiUrl}/api/solicitudes`;

  readonly datos = signal<SolicitudFormulario>({ ...solicitudVacia });
  readonly mascotaNombre = signal('');

  guardarPaso(datos: SolicitudFormulario): void {
    this.datos.set({ ...datos });
  }

  seleccionarMascota(mascotaId: number | null, nombre = ''): void {
    this.datos.update(datos => ({ ...datos, mascotaId }));
    this.mascotaNombre.set(nombre);
  }

  reiniciar(): void {
    this.datos.set({ ...solicitudVacia });
    this.mascotaNombre.set('');
  }

  enviar(): Observable<SolicitudRegistrada> {
    return this.http
      .post<SolicitudRegistrada>(`${this.url}/`, this.datos())
      .pipe(tap(() => this.reiniciar()));
  }
}
