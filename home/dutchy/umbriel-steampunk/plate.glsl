// A brushed brass plate behind the title, in the style of the levers in the Hearth menu.
// Presets with `palette = true` are lit. Other translucent areas get a plain blur.

const float BAR_HEIGHT = 34.0; // Equals appearance.title_bar.height.
const vec3 BAR_COLOR = vec3(0.361, 0.271, 0.141); // The colour of title_bar_background.
const float FOCUSED_TINT = 0.267; // The opacity of title_bar_background.
const float UNFOCUSED_TINT = 0.314; // The opacity of title_bar_background_unfocused.
const float FIRST_BUTTON = 21.0; // From the right edge: button_padding + button_size / 2.
const float BUTTON_STEP = 26.0; // Equals button_size + button_gap.
const vec3 BRONZE = vec3(0.361, 0.271, 0.141);
const vec3 BRASS = vec3(0.612, 0.435, 0.180);
const vec3 BRASS_LIGHT = vec3(0.855, 0.655, 0.345);
const vec3 EMBER = vec3(1.000, 0.478, 0.122);
const vec3 HOT = vec3(1.000, 0.914, 0.690);

float pick_random(vec2 seed) {
  return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
}

float cover_disc(float distance, float radius) {
  return 1.0 - smoothstep(radius - 0.6, radius + 0.6, distance);
}

// Returns long horizontal scratches, from 0 to 1.
float brush_metal(vec2 p) {
  float row = floor(p.y * 1.5);
  float x = p.x / 70.0 + pick_random(vec2(row, 3.0)) * 40.0;
  float cell = floor(x);
  float blend = smoothstep(0.0, 1.0, fract(x));
  return mix(pick_random(vec2(cell, row)), pick_random(vec2(cell + 1.0, row)), blend);
}

// Paints a brass socket with a glass lens that is lit by `light`.
vec3 paint_lens(vec3 below, vec2 p, float radius, vec3 glass, float light) {
  float distance = length(p);
  vec3 bezel = mix(BRASS_LIGHT * 1.1, BRASS * 0.4, clamp(0.5 + p.y / (radius * 2.6), 0.0, 1.0));
  vec3 color = below * (1.0 - 0.55 * cover_disc(length(p - vec2(0.0, 1.0)), radius + 3.4));
  color = mix(color, bezel, cover_disc(distance, radius + 2.2));
  float depth = distance / radius;
  vec3 lens = mix(glass, glass * 0.3, depth * depth);
  lens = mix(vec3(0.055, 0.035, 0.024), lens, light);
  lens += vec3(0.5) * exp(-dot(p + vec2(1.8, 2.6), p + vec2(1.8, 2.6)) / 4.5);
  return mix(color, lens, cover_disc(distance, radius));
}

vec4 blur_backdrop(vec2 uv) {
  vec3 sum = vec3(0.0);
  float total = 0.0;
  for (int x = -2; x <= 2; x++) {
    for (int y = -2; y <= 2; y++) {
      vec2 offset = vec2(float(x), float(y));
      float weight = exp(-dot(offset, offset) / 4.0);
      sum += umbriel_sample(uv + offset * 4.0 / umbriel_size).rgb * weight;
      total += weight;
    }
  }
  return vec4(sum / total * 0.9, 1.0);
}

vec4 backdrop(vec2 uv) {
  if (abs(umbriel_size.y - BAR_HEIGHT) > 0.5) {
    return blur_backdrop(uv);
  }
  bool is_lit = umbriel_palette_count > 0;
  vec2 p = uv * umbriel_size;

  vec3 metal = mix(BRONZE * 1.35, BRONZE * 0.5, smoothstep(0.0, 1.0, uv.y));
  metal *= 0.88 + 0.26 * brush_metal(p);
  float sheen = exp(-pow((uv.x - 0.5) * 2.6, 2.0));
  metal += BRASS * 0.16 * sheen * (1.0 - uv.y);
  metal = mix(metal, BRASS_LIGHT, 0.45 * (1.0 - smoothstep(0.6, 1.8, p.y)));
  metal = mix(metal, BRASS, smoothstep(BAR_HEIGHT - 3.4, BAR_HEIGHT - 2.6, p.y));
  metal = mix(metal, vec3(0.04, 0.025, 0.015), smoothstep(BAR_HEIGHT - 1.6, BAR_HEIGHT - 0.8, p.y));

  vec2 lamp = p - vec2(20.0, BAR_HEIGHT * 0.5 - 1.0);
  if (is_lit) {
    metal += EMBER * 0.42 * exp(-length(lamp) / 13.0);
  }
  metal = paint_lens(metal, lamp, 5.5, mix(EMBER, HOT, 0.35 * exp(-dot(lamp, lamp) / 9.0)),
                     is_lit ? 1.0 : 0.15);
  for (int i = 0; i < 3; i++) {
    float right = FIRST_BUTTON + BUTTON_STEP * float(i);
    vec2 button = p - vec2(umbriel_size.x - right, BAR_HEIGHT * 0.5);
    metal = paint_lens(metal, button, 6.6, vec3(0.42, 0.36, 0.28), 1.0);
  }
  metal *= is_lit ? 1.0 : 0.6;
  // Umbriel draws the tint on top, so take it out beforehand.
  float tint = is_lit ? FOCUSED_TINT : UNFOCUSED_TINT;
  return vec4(clamp((metal - BAR_COLOR * tint) / (1.0 - tint), 0.0, 1.0), 1.0);
}
