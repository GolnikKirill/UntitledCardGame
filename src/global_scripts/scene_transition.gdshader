shader_type canvas_item;

// Прогресс закрытия экрана: 0.0 = полностью открыт, 1.0 = полностью закрыт квадратами
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// Размер одного квадрата в пикселях (для холста 360x640 отлично подходят 20.0, 30.0 или 40.0)
uniform float diamond_pixel_size = 30.0;
// Длина волны (насколько растянута диагональ)
uniform float wave_spread : hint_range(0.1, 1.0) = 0.5;
// Инверсия направления при открытии новой сцены
uniform bool reverse = false;

void fragment() {
    // Разбиваем экран на сетку квадратов с учётом точных пикселей экрана
    vec2 screen_size = 1.0 / SCREEN_PIXEL_SIZE;
    vec2 grid_uv = fract(FRAGCOORD.xy / diamond_pixel_size);
    vec2 cell_id = floor(FRAGCOORD.xy / diamond_pixel_size);
    vec2 total_cells = floor(screen_size / diamond_pixel_size);

    // Считаем диагональную координату ячейки от 0.0 (левый верх) до 1.0 (правый низ)
    float diag = (cell_id.x + cell_id.y) / (total_cells.x + total_cells.y);
    if (reverse) {
        diag = 1.0 - diag;
    }

    // Вычисляем локальный прогресс для конкретного квадрата в волне
    float local_progress = clamp((progress * (1.0 + wave_spread) - diag) / wave_spread, 0.0, 1.0);

    // Расстояние от центра ячейки до её краёв (формирует ровный квадрат)
    vec2 dist = abs(grid_uv - 0.5) * 2.0;
    float square = max(dist.x, dist.y);

    // Если квадрат ещё не дорос до текущей точки — делаем пиксель прозрачным
    if (square > local_progress) {
        discard;
    }
}
