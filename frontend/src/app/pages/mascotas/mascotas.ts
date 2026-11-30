import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { RouterLink } from '@angular/router';

import type { Mascota, RasgosMascota } from '../../interfaces/mascota';
import { MascotaService } from '../../services/mascota';
import { mensajeDeError } from '../../services/http-error';

@Component({
  imports: [RouterLink],
  selector: 'app-mascotas',
  styleUrl: './mascotas.css',
  templateUrl: './mascotas.html',
})
export class Mascotas implements OnInit {
  readonly mascotaService = inject(MascotaService);
  readonly verMas = signal(false);
  readonly error = signal('');
  readonly tamanos = { '': 'Sin indicar', pequeno: 'Pequeño', mediano: 'Mediano', grande: 'Grande' };
  readonly sexos = { '': 'Sin indicar', macho: 'Macho', hembra: 'Hembra' };
  readonly indiceFoto = signal<Record<number, number>>({});

  private toqueInicial = 0;

  private readonly nombresRasgos: [keyof RasgosMascota, string][] = [
    ['amigable', 'Amigable'],
    ['jugueton', 'Juguetón'],
    ['timido', 'Tímido'],
    ['carinoso', 'Cariñoso'],
    ['protector', 'Protector'],
    ['obediente', 'Obediente'],
    ['tranquilo', 'Tranquilo'],
    ['inteligente', 'Inteligente'],
  ];

  readonly visibles = computed(() => {
    const mascotas = this.mascotaService.mascotas();

    return this.verMas() ? mascotas : mascotas.slice(0, 16);
  });

  ngOnInit(): void {
    this.mascotaService.cargar().subscribe({
      next: () => {
        this.error.set('');
      },
      error: error => {
        this.error.set(mensajeDeError(error));
      },
    });
  }

  posiciones(mascota: Mascota): number[] {
    return Object.keys(mascota.fotos ?? {})
      .map(Number)
      .sort((a, b) => a - b);
  }

  indiceActual(mascota: Mascota): number {
    const total = this.posiciones(mascota).length;
    if (!total) {
      return 0;
    }

    const indice = this.indiceFoto()[mascota.id] ?? 0;
    return Math.min(Math.max(indice, 0), total - 1);
  }

  moverFoto(mascota: Mascota, paso: number, evento: Event): void {
    evento.preventDefault();
    evento.stopPropagation();

    const total = this.posiciones(mascota).length;
    if (total < 2) {
      return;
    }

    const siguiente = (this.indiceActual(mascota) + paso + total) % total;
    this.indiceFoto.update(indices => ({ ...indices, [mascota.id]: siguiente }));
  }

  irAFoto(mascota: Mascota, indice: number, evento: Event): void {
    evento.preventDefault();
    evento.stopPropagation();
    this.indiceFoto.update(indices => ({ ...indices, [mascota.id]: indice }));
  }

  iniciarToque(evento: TouchEvent): void {
    this.toqueInicial = evento.changedTouches[0].clientX;
  }

  terminarToque(evento: TouchEvent, mascota: Mascota): void {
    const desplazamiento = evento.changedTouches[0].clientX - this.toqueInicial;
    if (Math.abs(desplazamiento) < 40) {
      return;
    }

    this.moverFoto(mascota, desplazamiento < 0 ? 1 : -1, evento);
  }

  foto(mascota: Mascota): string {
    const posiciones = this.posiciones(mascota);
    if (!posiciones.length) {
      return 'assets/perrito-referencia.png';
    }

    return this.mascotaService.urlFoto(
      mascota.id,
      posiciones[this.indiceActual(mascota)]
    );
  }

  caracteristicas(mascota: Mascota): string {
    return this.nombresRasgos
      .filter(([rasgo]) => mascota.rasgos[rasgo])
      .map(([, nombre]) => nombre)
      .join(', ');
  }
}
