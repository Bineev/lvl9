shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// Настройки эффекта
uniform float grain_amount : hint_range(0.0, 0.1) = 0.05;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.2;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.4;

// Функция для генерации шума (зернистость)
float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    // 1. Получаем исходный цвет экрана
    vec4 color = texture(screen_texture, SCREEN_UV);
    
    // 2. Добавляем зернистость (Grain)
    float noise = (random(SCREEN_UV + TIME) - 0.5) * grain_amount;
    color.rgb += noise;
    
    // 3. Добавляем сканирующие линии (Scanlines)
    float scanline = sin(SCREEN_UV.y * 800.0) * 0.1 * scanline_intensity;
    color.rgb -= scanline;
    
    // 4. Виньетка (затемнение по краям в стиле Миньолы)
    float dist = distance(SCREEN_UV, vec2(0.5));
    color.rgb *= smoothstep(0.8, 0.5 - vignette_intensity, dist);
    
    // 5. Небольшое смещение цветов (Chromatic Aberration) - опционально
    float r = texture(screen_texture, SCREEN_UV + vec2(0.001, 0.0)).r;
    float g = texture(screen_texture, SCREEN_UV).g;
    float b = texture(screen_texture, SCREEN_UV - vec2(0.001, 0.0)).b;
    // Раскомментируй строку ниже, если хочешь эффект расслоения каналов
    // color.rgb = vec3(r, g, b);

    COLOR = color;
}
