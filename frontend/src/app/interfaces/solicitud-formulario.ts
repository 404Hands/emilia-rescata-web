export interface SolicitudFormulario {
  mascotaId: number | null;
  nombre: string;
  celular: string;
  distrito: string;
  tipoVivienda: string;
  propiedadVivienda: string;
  hayNinos: string;
  otrasMascotas: string;
  motivo: string;
  tiempoDisponible: string;
  compromiso: boolean;
}