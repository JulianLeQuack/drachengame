shader_type spatial;
render_mode cull_disabled;
uniform sampler2D folds : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float speed = 0.0;
uniform float shade = 1.0;
varying vec2 cloth_uv;

void vertex() {
    cloth_uv = vec2(VERTEX.x + VERTEX.z * 0.55, VERTEX.y) * 1.8;
    float hem = 1.0 - smoothstep(0.0, 0.15, min(abs(VERTEX.y - 0.95), abs(VERTEX.y - 0.09)));
    VERTEX.xz += NORMAL.xz * sin(TIME * 12.0 + VERTEX.x * 11.0) * 0.017 * speed * hem;
}
void fragment() {
    vec3 fold = texture(folds, cloth_uv).xyz * 2.0 - 1.0;
    vec3 tangent = normalize(cross(NORMAL, vec3(0.001, 1.0, 0.001)));
    NORMAL = normalize(NORMAL + (tangent * fold.x + cross(NORMAL, tangent) * fold.y) * 0.55);
    ALBEDO = pow(COLOR.rgb, vec3(1.75)) * shade;
    ROUGHNESS = 0.9;
}
