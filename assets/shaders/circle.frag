#version 410 core

uniform vec2 u_center;
uniform float u_radius;

out vec4 fragColor;

void main()
{
    float d = length(gl_FragCoord.xy - u_center) - u_radius;

    float aa = max(fwidth(d), 0.5);
    float coverage = 1.0 - smoothstep(-aa, aa, d);

    vec3 background = vec3(0.12, 0.12, 0.15);
    vec3 circle = vec3(0.95, 0.95, 0.95);

    vec3 color = mix(background, circle, coverage);

    fragColor = vec4(color, 1.0);
}