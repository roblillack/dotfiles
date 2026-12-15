// Cursor trail, loosely modelled on kitty's `cursor_trail`.
//
// When the cursor jumps, a translucent band connects its previous and its new
// position. The tail end then eases toward the cursor and fades out.

const vec3  TRAIL_COLOR  = vec3(160.0, 180.0, 240.0) / 255.0; // #a0b4f0
const float DURATION     = 0.25; // seconds until the tail has caught up
const float OPACITY      = 0.8;
const float MIN_DISTANCE = 2.0;  // in cells, like kitty's cursor_trail_start_threshold
const int   SAMPLES      = 24;

float sdBox(vec2 p, vec2 halfSize) {
    vec2 d = abs(p) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float easeOutCubic(float t) {
    t = 1.0 - t;
    return 1.0 - t * t * t;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    // iCurrentCursor/iPreviousCursor: xy = top-left corner (y grows upward),
    // zw = width/height, all in pixels.
    if (iFocus == 0 || iPreviousCursor.z <= 0.0) return;

    float t = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    if (t >= 1.0) return;

    vec2 curHalf  = iCurrentCursor.zw * 0.5;
    vec2 prevHalf = iPreviousCursor.zw * 0.5;
    vec2 cur  = iCurrentCursor.xy  + vec2(curHalf.x,  -curHalf.y);
    vec2 prev = iPreviousCursor.xy + vec2(prevHalf.x, -prevHalf.y);

    // Rough cell size, independent of the cursor shape (bar cursors are thin,
    // underline cursors are flat).
    float cellW = max(iCurrentCursor.z, iCurrentCursor.w * 0.45);
    vec2 cells = (cur - prev) / vec2(cellW, cellW * 2.0);
    if (length(cells) < MIN_DISTANCE) return;

    // Leave the cursor itself untouched.
    if (sdBox(fragCoord - cur, curHalf) < 0.0) return;

    float e = easeOutCubic(t);
    vec2 tail     = mix(prev, cur, e);
    vec2 tailHalf = mix(prevHalf, curHalf, e);

    // Distance to the box swept from the tail to the cursor.
    float d = 1e9;
    for (int i = 0; i <= SAMPLES; i++) {
        float s = float(i) / float(SAMPLES);
        d = min(d, sdBox(fragCoord - mix(tail, cur, s), mix(tailHalf, curHalf, s)));
    }

    float alpha = OPACITY * (1.0 - e) * (1.0 - smoothstep(-0.5, 0.5, d));
    fragColor.rgb = mix(fragColor.rgb, TRAIL_COLOR, alpha);
}
