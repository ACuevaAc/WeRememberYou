import 'package:wry_frontend/features/tasks/models/task_template.dart';

abstract final class TaskTemplates {
  static const all = [
    TaskTemplate(
      id: 1,
      title: 'Nombra tres animales',
      category: 'cognitive',
      instructions: 'Di en voz alta el nombre de tres animales que conozcas.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 2,
      title: 'Repite tres palabras',
      category: 'cognitive',
      instructions: 'Dile estas palabras y que las repita: sol, mesa, flor.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 3,
      title: 'Cuenta del 10 al 1',
      category: 'cognitive',
      instructions: 'Cuenta despacio desde diez hasta uno.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 4,
      title: 'Clasifica por color',
      category: 'cognitive',
      instructions: 'Pon juntos los objetos del mismo color.',
      durationMinutes: 5,
    ),
    TaskTemplate(
      id: 5,
      title: 'Ordena el día',
      category: 'cognitive',
      instructions: 'Coloca en orden: desayuno, comida y cena.',
      durationMinutes: 3,
    ),
    TaskTemplate(
      id: 6,
      title: 'Reconoce una foto',
      category: 'orientation',
      instructions: 'Mira la foto y di quién aparece.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 7,
      title: 'Di el día de hoy',
      category: 'orientation',
      instructions: 'Ayúdale a decir el día de la semana que es.',
      durationMinutes: 1,
    ),
    TaskTemplate(
      id: 8,
      title: 'Canta una canción',
      category: 'orientation',
      instructions: 'Cantad juntos una canción que conozca.',
      durationMinutes: 3,
    ),
    TaskTemplate(
      id: 9,
      title: 'Recuerda un objeto',
      category: 'orientation',
      instructions: 'Tapa un objeto y pide que diga cuál era.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 10,
      title: 'Marcha sentado',
      category: 'mobility',
      instructions: 'Sentado, mueve los pies como si anduvieras un minuto.',
      durationMinutes: 1,
    ),
    TaskTemplate(
      id: 11,
      title: 'Sube talones y puntas',
      category: 'mobility',
      instructions: 'Sentado, sube los talones y después las puntas.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 12,
      title: 'Levanta los brazos',
      category: 'mobility',
      instructions: 'Sentado, levanta los brazos hacia el techo cinco veces.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 13,
      title: 'Estira las piernas',
      category: 'mobility',
      instructions: 'Sentado, estira una pierna y luego la otra.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 14,
      title: 'Aplaude bajo las piernas',
      category: 'mobility',
      instructions: 'Sentado, aplaude por debajo de las piernas.',
      durationMinutes: 1,
    ),
    TaskTemplate(
      id: 15,
      title: 'Lávate las manos',
      category: 'hygiene',
      instructions: 'Lávate las manos despacio, paso a paso.',
      durationMinutes: 3,
    ),
    TaskTemplate(
      id: 16,
      title: 'Péinate',
      category: 'hygiene',
      instructions: 'Péinate delante del espejo con calma.',
      durationMinutes: 2,
    ),
    TaskTemplate(
      id: 17,
      title: 'Ordena el neceser',
      category: 'hygiene',
      instructions: 'Coloca cada cosa del neceser en su sitio.',
      durationMinutes: 3,
    ),
    TaskTemplate(
      id: 18,
      title: 'Bebe un vaso de agua',
      category: 'food',
      instructions: 'Bebe un vaso de agua poco a poco.',
      durationMinutes: 1,
    ),
    TaskTemplate(
      id: 19,
      title: 'Prepara el desayuno',
      category: 'food',
      instructions: 'Prepara el desayuno con ayuda si hace falta.',
      durationMinutes: 5,
    ),
    TaskTemplate(
      id: 20,
      title: 'Reconoce los utensilios',
      category: 'food',
      instructions: 'Señala la cuchara, el tenedor y el vaso.',
      durationMinutes: 2,
    ),
  ];

  static List<TaskTemplate> byCategory(String category) {
    return all.where((item) => item.category == category).toList();
  }
}
