#pragma once

// Tap-hold (applies to: F, Ctrl/Esc, and the two thumb bars)
#define TAPPING_TERM 175
#define PERMISSIVE_HOLD
// ...except on the Space/NAV bar (get_permissive_hold in keymap.c)
#define PERMISSIVE_HOLD_PER_KEY

// Tap, then hold again = hold (never auto-repeat the tap)
#define QUICK_TAP_TERM 0

// F only becomes Alt across hands (see chordal_hold_layout in keymap.c)
#define CHORDAL_HOLD

// Tap-hold keys pressed within this many ms of the previous key are taps
#define FLOW_TAP_TERM 150
