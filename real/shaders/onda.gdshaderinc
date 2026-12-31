// Onda que corre pela ponte a partir de cada passo, mais o balanco lento do vento.
uniform vec4 hits[6]; // x, quando, forca
uniform float clock;
float bridge(float x) {
	float y = 0.0;
	for (int i = 0; i < 6; i++) {
		float a = clock - hits[i].y;
		if (a < 0.0 || a > 2.6) continue;
		float r = abs(x - hits[i].x);
		float w = r - 7.5 * a; // a frente da onda corre a 7,5 m/s
		y += hits[i].z * smoothstep(0.3, -0.4, w) * sin(w * 2.1 + 0.4) * exp(-a * 2.0 - r * 0.06);
	}
	return y;
}
