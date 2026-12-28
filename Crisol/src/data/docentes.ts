export interface Docente {
  id: string;
  nombre: string;
  rol: string;
  especialidad: string;
  bio: string;
  imagen: string;
  badge: string;
  modalidad: string;
}

export const docentesList: Docente[] = [
  {
    id: "omar-zambrano",
    nombre: "Omar Zambrano",
    rol: "Docente Instructor",
    especialidad: "Numerología Óntica & Ciencias Transpersonales",
    bio: "Docente y facilitador especializado en ciencias ónticas, arquetipos y desarrollo transpersonal.",
    imagen: "/images/omar.jpeg",
    badge: "badge-gold",
    modalidad: "Docente Titular"
  }
];

export const docentesListEn: Docente[] = [
  {
    id: "omar-zambrano",
    nombre: "Omar Zambrano",
    rol: "Lead Instructor",
    especialidad: "Ontic Numerology & Transpersonal Sciences",
    bio: "Instructor and facilitator specialized in ontic sciences, archetypes, and transpersonal development.",
    imagen: "/images/omar.jpeg",
    badge: "badge-gold",
    modalidad: "Principal Faculty"
  }
];
