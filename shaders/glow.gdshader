shader_type canvas_item;

uniform vec4 glow_color : source_color;
uniform float speed = 0.1;
uniform float angle = 45.0;

void fragment() {
    vec2 uv = UV;
    float a = angle * 3.14159 / 180.0;
    vec2 dir = vec2(cos(a), sin(a));
    uv += dir * TIME * speed;
    
    float noise = texture(TEXTURE, uv).r;
    
    COLOR = vec4(glow_color.rgb, noise * glow_color.a);
}