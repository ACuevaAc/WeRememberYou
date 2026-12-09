<?php

namespace Database\Seeders;

use App\Models\TaskTemplate;
use Illuminate\Database\Seeder;

class TaskTemplateSeeder extends Seeder
{
    public function run(): void
    {
        $templates = [
            ['Nombra tres animales', 'cognitive', 'Di en voz alta el nombre de tres animales que conozcas.', 2],
            ['Repite tres palabras', 'cognitive', 'Dile estas palabras y que las repita: sol, mesa, flor.', 2],
            ['Cuenta del 10 al 1', 'cognitive', 'Cuenta despacio desde diez hasta uno.', 2],
            ['Clasifica por color', 'cognitive', 'Pon juntos los objetos del mismo color.', 5],
            ['Señala las frutas', 'cognitive', 'Señala las frutas que aparezcan en la imagen.', 2],
            ['Ordena el día', 'cognitive', 'Coloca en orden: desayuno, comida y cena.', 3],
            ['Reconoce una foto', 'orientation', 'Mira la foto y di quién aparece.', 2],
            ['Di el día de hoy', 'orientation', 'Ayúdale a decir el día de la semana que es.', 1],
            ['Canta una canción', 'orientation', 'Cantad juntos una canción que conozca.', 3],
            ['Recuerda un objeto', 'orientation', 'Tapa un objeto y pide que diga cuál era.', 2],
            ['Marcha sentado', 'mobility', 'Sentado, mueve los pies como si anduvieras durante un minuto.', 1],
            ['Sube talones y puntas', 'mobility', 'Sentado, sube los talones y después las puntas varias veces.', 2],
            ['Levanta los brazos', 'mobility', 'Sentado, levanta los brazos hacia el techo cinco veces.', 2],
            ['Estira las piernas', 'mobility', 'Sentado, estira una pierna y luego la otra.', 2],
            ['Aplaude bajo las piernas', 'mobility', 'Sentado, aplaude por debajo de las piernas.', 1],
            ['Lávate las manos', 'hygiene', 'Lávate las manos despacio, paso a paso.', 3],
            ['Péinate', 'hygiene', 'Péinate delante del espejo con calma.', 2],
            ['Ordena el neceser', 'hygiene', 'Coloca cada cosa del neceser en su sitio.', 3],
            ['Bebe un vaso de agua', 'food', 'Bebe un vaso de agua poco a poco.', 1],
            ['Prepara el desayuno', 'food', 'Prepara el desayuno con ayuda si hace falta.', 5],
            ['Reconoce los utensilios', 'food', 'Señala la cuchara, el tenedor y el vaso.', 2],
        ];

        foreach ($templates as [$title, $category, $instructions, $duration]) {
            TaskTemplate::create([
                'title' => $title,
                'category' => $category,
                'instructions' => $instructions,
                'duration_minutes' => $duration,
            ]);
        }
    }
}
