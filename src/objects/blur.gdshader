shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 5.0) = 2.0;

void fragment() {
	vec4 sum = vec4(0.0);
	float offset = blur_amount / 100.0;
	
	sum += texture(screen_texture, SCREEN_UV + vec2(-offset, -offset)) * 0.25;
	sum += texture(screen_texture, SCREEN_UV + vec2(offset, -offset)) * 0.25;
	sum += texture(screen_texture, SCREEN_UV + vec2(-offset, offset)) * 0.25;
	sum += texture(screen_texture, SCREEN_UV + vec2(offset, offset)) * 0.25;
	
	COLOR = sum;
}