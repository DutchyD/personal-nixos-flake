// Shrinks and fades a closing window. Umbriel leaves the metal of the title bar out of the picture
// of a closing window, so this paints it again, without its finest details.

const float BAR_HEIGHT = 34.0; // Equals appearance.title_bar.height.
const float FRAME_REACH = 29.0; // The padding and the border of the frame, and a pixel of margin.
const float FOCUSED_TINT = 0.267; // The opacity of title_bar_background.
const float UNFOCUSED_TINT = 0.314; // The opacity of title_bar_background_unfocused.
const vec3 BRONZE = vec3(0.361, 0.271, 0.141);
const vec3 BRASS = vec3(0.612, 0.435, 0.180);
const vec3 BRASS_LIGHT = vec3(0.855, 0.655, 0.345);

// Returns the opacity of the bar if a window whose corner is at `corner` has one, and 0 otherwise.
float find_bar_tint(float corner) {
  float tint = umbriel_sample(vec2(corner + 3.5, corner + BAR_HEIGHT * 0.5) / umbriel_size).a;
  return tint > FOCUSED_TINT - 0.02 && tint < UNFOCUSED_TINT + 0.02 ? tint : 0.0;
}

// Returns the metal behind a title bar. `p` is relative to its upper left corner. The metal reaches
// a pixel further than the bar, because the edges around it blend while the window shrinks.
vec4 paint_plate(vec2 p, float width, float tint) {
  if (p.x < -1.0 || p.y < -1.0 || p.x > width + 1.0 || p.y > BAR_HEIGHT + 1.0) {
    return vec4(0.0);
  }
  float height = p.y / BAR_HEIGHT;
  float sheen = exp(-pow((p.x / width - 0.5) * 2.6, 2.0));
  vec3 metal = mix(BRONZE * 1.35, BRONZE * 0.5, smoothstep(0.0, 1.0, height));
  metal += BRASS * 0.16 * sheen * (1.0 - height);
  metal = mix(metal, BRASS_LIGHT, 0.45 * (1.0 - smoothstep(0.6, 1.8, p.y)));
  metal = mix(metal, BRASS, smoothstep(BAR_HEIGHT - 3.4, BAR_HEIGHT - 2.6, p.y));
  metal = mix(metal, vec3(0.04, 0.025, 0.015), smoothstep(BAR_HEIGHT - 1.6, BAR_HEIGHT - 0.8, p.y));
  metal *= tint < (FOCUSED_TINT + UNFOCUSED_TINT) * 0.5 ? 1.0 : 0.6;
  return vec4(clamp((metal - BRONZE * tint) / (1.0 - tint), 0.0, 1.0), 1.0);
}

vec4 animation(vec2 uv) {
  float progress = umbriel_clamped_progress;
  vec2 source = (uv - 0.5) / mix(1.0, 0.8, progress) + 0.5;
  if (min(source.x, source.y) < 0.0 || max(source.x, source.y) > 1.0) {
    return vec4(0.0);
  }
  vec4 color = umbriel_sample(source);

  // Windows that are maximised to the edges have no frame.
  float corner = FRAME_REACH;
  float tint = find_bar_tint(corner);
  if (tint == 0.0) {
    corner = 0.0;
    tint = find_bar_tint(corner);
  }
  if (tint > 0.0) {
    vec2 p = source * umbriel_size - corner;
    // The corners of the bar are round and already transparent, which the tint cannot tell.
    float is_inside = smoothstep(0.0, tint, color.a);
    color += paint_plate(p, umbriel_size.x - 2.0 * corner, tint) * is_inside * (1.0 - color.a);
  }
  return color * (1.0 - progress);
}
