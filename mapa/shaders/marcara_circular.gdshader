shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 5.0) = 0.0;
uniform float dim_amount : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    vec4 cor;

    if (blur_amount > 0.001) {
        vec2 px = TEXTURE_PIXEL_SIZE * blur_amount * 2.5;
        cor  = texture(TEXTURE, UV) * 0.28;
        cor += texture(TEXTURE, UV + vec2(px.x, 0.0)) * 0.12;
        cor += texture(TEXTURE, UV - vec2(px.x, 0.0)) * 0.12;
        cor += texture(TEXTURE, UV + vec2(0.0, px.y)) * 0.12;
        cor += texture(TEXTURE, UV - vec2(0.0, px.y)) * 0.12;
        cor += texture(TEXTURE, UV + px) * 0.06;
        cor += texture(TEXTURE, UV - px) * 0.06;
        cor += texture(TEXTURE, UV + vec2(px.x, -px.y)) * 0.06;
        cor += texture(TEXTURE, UV + vec2(-px.x, px.y)) * 0.06;
    } else {
        cor = texture(TEXTURE, UV);
    }

    cor.rgb *= dim_amount;

    float distancia = length(UV - vec2(0.5));
    float suavidade = fwidth(distancia);

    float mascara = 1.0 - smoothstep(
        0.5 - suavidade,
        0.5,
        distancia
    );

    cor.a *= mascara;
    COLOR = cor * COLOR;
}