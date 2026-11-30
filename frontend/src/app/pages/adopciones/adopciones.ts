import { Component, ElementRef, signal, viewChild } from '@angular/core';
import { RouterLink } from '@angular/router';

@Component({
  imports: [RouterLink],
  selector: 'app-adopciones',
  styleUrl: './adopciones.css',
  templateUrl: './adopciones.html',
})
export class Adopciones {
  readonly reproduciendo = signal(false);

  private readonly video = viewChild<ElementRef<HTMLVideoElement>>('videoExitosas');

  reproducirVideo(): void {
    const video = this.video()?.nativeElement;

    if (!video) {
      return;
    }

    this.reproduciendo.set(true);

    video.play().catch(() => {
      this.reproduciendo.set(false);
    });
  }
}