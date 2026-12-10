// The Windows Party avatar is a 1127 x 1396 image, with the raised claw
// on the viewer's left. ES supplies texture coordinates from the bottom.
#ifdef VERTEX
#if __VERSION__ >= 130
#define INPUT in
#define OUTPUT out
#else
#define INPUT attribute
#define OUTPUT varying
#endif
uniform mat4 MVPMatrix;
INPUT vec2 VertexCoord;
INPUT vec2 TexCoord;
INPUT vec4 COLOR;
OUTPUT vec2 uv;
OUTPUT vec4 tint;

void main() {
    gl_Position = MVPMatrix * vec4(VertexCoord, 0.0, 1.0);
    uv = TexCoord;
    tint = COLOR;
}
#elif defined(FRAGMENT)
#ifdef GL_ES
precision highp float;
#endif
#if __VERSION__ >= 130
#define INPUT in
#define SAMPLE texture
out vec4 FragColor;
#else
#define INPUT varying
#define SAMPLE texture2D
#define FragColor gl_FragColor
#endif
uniform sampler2D u_tex;
uniform int FrameCount;
INPUT vec2 uv;
INPUT vec4 tint;

void main() {
    const vec2 dimensions = vec2(1127.0, 1396.0);
    const vec2 wrist = vec2(115.0, 318.0);
    vec2 pixel = vec2(uv.x, 1.0 - uv.y) * dimensions;
    float phase = min(mod(float(FrameCount), 360.0) / 96.0, 1.0);
    float hand = (1.0 - smoothstep(285.0, 330.0, pixel.y))
               * (1.0 - smoothstep(255.0, 305.0, pixel.x));
    float angle = 0.11 * (1.0 - cos(12.5663706 * phase)) * hand;
    float c = cos(angle);
    float s = sin(angle);
    vec2 source = wrist + mat2(c, -s, s, c) * (pixel - wrist);
    vec2 coord = source / dimensions;
    if (coord.x < 0.0 || coord.y < 0.0 || coord.x > 1.0 || coord.y > 1.0)
        FragColor = vec4(0.0);
    else
        FragColor = SAMPLE(u_tex, vec2(coord.x, 1.0 - coord.y)) * tint;
}
#endif
