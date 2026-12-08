shader_type canvas_item;

void fragment() {
    vec4 cor = texture(TEXTURE, UV);

    float distancia = length(UV - vec2(0.5));
    float suavidade = fwidth(distancia);

    float mascara = 1.0 - smoothstep(
        0.5 - suavidade,
        0.5,
        distancia
    );

    cor.a *= mascara;
    COLOR = cor;
}