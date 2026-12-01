import { Component, inject } from '@angular/core';
import { RouterLink } from '@angular/router';

import { SolicitudFormularioService } from '../../services/solicitud-formulario';


@Component({
  imports: [RouterLink],
  selector: 'app-formulario-parte-4',
  styleUrl: './formulario-parte-4.css',
  templateUrl: './formulario-parte-4.html',
})
export class FormularioParte4 {
  private readonly solicitudFormularioService = inject(
    SolicitudFormularioService
  );

  readonly mascotaNombre =
    this.solicitudFormularioService.mascotaNombre.asReadonly();
}
