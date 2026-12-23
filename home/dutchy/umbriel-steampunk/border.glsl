// A riveted bronze frame with cogs behind its sides, in the style of the Hearth menu.
// Presets with `palette = true` are lit, for the focused window. Its cogs turn.

const float RING_WIDTH = 8.0; // Equals appearance.border_width.
const float PI = 3.14159265;
const float TURN_SPEED = 0.3; // In radians per second, slow enough to look smooth at max_fps.

const vec3 BRONZE_LIGHT = vec3(0.302, 0.235, 0.129);
const vec3 BRONZE_DARK = vec3(0.110, 0.082, 0.047);
const vec3 BRASS = vec3(0.612, 0.435, 0.180);
const vec3 BRASS_LIGHT = vec3(0.855, 0.655, 0.345);
const vec3 COPPER = vec3(0.540, 0.265, 0.140);

// Returns 1 inside a radius and 0 outside it, with a smooth edge.
float cover_disc(float distance, float radius) {
  return 1.0 - smoothstep(radius - 0.6, radius + 0.6, distance);
}

// Returns 1 on a line of the given width around a position.
float cover_line(float value, float position, float width) {
  return 1.0 - smoothstep(width * 0.5 - 0.4, width * 0.5 + 0.6, abs(value - position));
}

vec4 blend_over(vec4 below, vec3 color, float coverage) {
  return vec4(color * coverage, coverage) + below * (1.0 - coverage);
}

// Paints a cog with a tooth at `angle` onto `below`. `p` is relative to its centre.
vec4 paint_cog(vec4 below, vec2 p, float teeth, float module, float angle, vec3 color) {
  float radius = length(p);
  float pitch_radius = teeth * module * 0.5;
  float tooth = smoothstep(-0.35, 0.35, cos(teeth * (atan(p.y, p.x) - angle)));
  float edge = pitch_radius + module * mix(-1.15, 0.95, tooth);
  float light = 0.72 - 0.38 * p.y / pitch_radius;
  vec3 metal = color * light;
  metal = mix(metal, color * 1.5, cover_line(radius, edge - 0.9, 1.0) * 0.55);
  metal *= 1.0 - 0.6 * cover_line(radius, pitch_radius - module * 1.9, 1.0);
  metal *= 1.0 - 0.5 * cover_line(radius, pitch_radius - module * 3.4, 1.0);
  vec4 shaded = blend_over(below, vec3(0.0), 0.5 * (1.0 - smoothstep(edge, edge + 3.5, radius)));
  return blend_over(shaded, metal, cover_disc(radius, edge));
}

// Returns the angle of a cog that meshes with a driving cog in the given direction.
float mesh_angle(float driver_teeth, float driver_angle, float teeth, float direction) {
  return direction + PI + PI / teeth - driver_teeth / teeth * (driver_angle - direction);
}

// Paints the cogs behind one side. `p.x` points outwards from the edge of the window.
vec4 paint_side_cogs(vec4 below, vec2 p, float turn) {
  vec2 wheel = vec2(-9.0, 0.0);
  vec2 pinion = vec2(2.0, 43.63);
  float reach = atan(pinion.y, pinion.x - wheel.x);
  vec4 result = below;
  result = paint_cog(result, p - vec2(pinion.x, -pinion.y), 12.0, 2.5,
                     mesh_angle(24.0, turn, 12.0, -reach), COPPER);
  result = paint_cog(result, p - pinion, 12.0, 2.5, mesh_angle(24.0, turn, 12.0, reach), COPPER);
  return paint_cog(result, p - wheel, 24.0, 2.5, turn, BRASS);
}

// Returns the opacity of the window, which fades while it opens, closes or is minimised.
float read_opacity() {
  vec2 ring_top = umbriel_border_hole.xy + vec2(umbriel_border_hole.z * 0.5, 0.0);
  return umbriel_sample(ring_top - vec2(0.0, RING_WIDTH * 0.5 / umbriel_size.y)).a;
}

vec4 paint_frame(vec2 uv) {
  bool is_lit = umbriel_palette_count > 0;
  vec2 size = umbriel_border_hole.zw * umbriel_size;
  vec2 p = (uv - umbriel_border_hole.xy) * umbriel_size;
  vec2 beyond_edge = abs(p - size * 0.5) - size * 0.5;
  float d = umbriel_border_distance(uv);
  if (d < -2.0) {
    return vec4(0.0);
  }

  vec4 result = vec4(0.0);
  if (size.y > 180.0 && beyond_edge.x > 6.0 && abs(p.y - size.y * 0.5) < 70.0) {
    float side = p.x > size.x * 0.5 ? p.x - size.x : -p.x;
    vec4 cogs = paint_side_cogs(vec4(0.0), vec2(side, p.y - size.y * 0.5), umbriel_time * TURN_SPEED);
    float shine = is_lit ? 1.0 : 0.55;
    result = vec4(cogs.rgb * shine, cogs.a);
  }

  if (d > RING_WIDTH + 1.0) {
    return result;
  }

  bool is_level = max(-p.y, p.y - size.y) > max(-p.x, p.x - size.x);
  float side_length = is_level ? size.x : size.y;
  float position = is_level ? p.x : p.y;
  float from_corner = min(position, side_length - position);
  float is_corner = 1.0 - smoothstep(31.5, 32.5, from_corner);
  float height = clamp(p.y / size.y, 0.0, 1.0);

  // The frame is rounded across its width and lit from above.
  float across = clamp(d / RING_WIDTH, 0.0, 1.0);
  float upward = is_level ? (p.y < 0.0 ? across : 1.0 - across) : 0.55;
  vec3 metal = mix(BRONZE_LIGHT, BRONZE_DARK, height * 0.75) * (0.65 + 0.7 * upward);
  metal = mix(metal, BRASS * (0.5 + 0.75 * upward) * (1.0 - 0.3 * height), is_corner);
  metal *= 1.0 - 0.75 * cover_line(from_corner, 32.0, 1.2);

  float edge_light = (1.15 - 0.45 * height);
  metal = mix(metal, BRASS_LIGHT * edge_light, cover_line(d, RING_WIDTH - 0.6, 1.0) * 0.8);
  metal = mix(metal, BRASS * edge_light, cover_line(d, 0.7, 1.0) * 0.9);

  float inner_length = side_length - 64.0;
  float rivet_gap = inner_length / max(floor(inner_length / 46.0), 1.0);
  float rivet = mod(position - 32.0, rivet_gap) - rivet_gap * 0.5;
  if (from_corner < 32.0) {
    rivet = from_corner - 21.0;
  }
  vec2 rivet_offset = is_level ? vec2(rivet, p.y < 0.0 ? RING_WIDTH * 0.5 - d : d - RING_WIDTH * 0.5)
                               : vec2(d - RING_WIDTH * 0.5, rivet);
  float rivet_distance = length(rivet_offset);
  metal *= 1.0 - 0.6 * cover_disc(rivet_distance, 2.6);
  vec3 dome = mix(BRASS_LIGHT * 1.15, BRASS * 0.45, clamp(0.5 + rivet_offset.y * 0.3, 0.0, 1.0));
  metal = mix(metal, dome, cover_disc(rivet_distance, 1.7));

  metal *= is_lit ? 1.15 : 0.62;
  return blend_over(result, metal, 1.0 - smoothstep(RING_WIDTH - 0.5, RING_WIDTH + 0.5, d));
}

vec4 border(vec2 uv) {
  // Most pixels are inside the window, so skip them before any other work.
  vec2 from_center = abs(uv - umbriel_border_hole.xy - umbriel_border_hole.zw * 0.5);
  vec2 beyond_edge = (from_center - umbriel_border_hole.zw * 0.5) * umbriel_size;
  if (max(beyond_edge.x, beyond_edge.y) < -8.0) {
    return vec4(0.0);
  }
  return paint_frame(uv) * read_opacity();
}
