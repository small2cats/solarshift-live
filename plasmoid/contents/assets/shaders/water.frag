#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float u_time;
    float u_waterEnabled;
    float u_rippleStrength;
};

layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D waterMask;

void main() {
    vec2 uv = qt_TexCoord0;
    vec4 mask = texture(waterMask, uv);
    
    if (u_waterEnabled > 0.5 && mask.r > 0.015) {
        float m = mask.r;
        float str = u_rippleStrength * m;
        float t = u_time * 1.8;
        
        // Dynamic flowing water displacement
        vec2 wave1 = vec2(
            sin(uv.x * 40.0 - uv.y * 25.0 + t),
            cos(uv.x * 30.0 + uv.y * 35.0 + t * 1.1)
        ) * (0.0032 * str);
        
        vec2 wave2 = vec2(
            cos(uv.x * 60.0 + uv.y * 45.0 - t * 0.9),
            sin(uv.x * 50.0 - uv.y * 30.0 - t * 1.3)
        ) * (0.0020 * str);
        
        vec2 flowUV = uv + wave1 + wave2;
        vec4 col = texture(source, flowUV);
        
        // Subtle specular highlight shimmer
        float shimmer = sin(uv.x * 80.0 + t * 2.2) * cos(uv.y * 80.0 - t * 1.8);
        shimmer = pow(clamp(shimmer * 0.5 + 0.5, 0.0, 1.0), 7.0) * (0.15 * str);
        
        col.rgb += vec3(shimmer);
        fragColor = col * qt_Opacity;
    } else {
        fragColor = texture(source, uv) * qt_Opacity;
    }
}
