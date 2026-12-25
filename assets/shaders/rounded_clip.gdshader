shader_type canvas_item;

uniform vec2  size          = vec2(100.0, 100.0);
uniform float corner_radius = 20.0;

float sdf_rounded_box(vec2 p, vec2 half_size, float radius) {
    vec2 q = abs(p) - half_size + vec2(radius);
    return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
    vec2 pixel = UV * size;
    vec2 centre = size * 0.5;
    float dist = sdf_rounded_box(pixel - centre, centre, corner_radius);
    if (dist > 0.0) {
        discard;
    }
    COLOR = texture(TEXTURE, UV);
}
