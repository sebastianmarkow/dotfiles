#include QMK_KEYBOARD_H

/*
 * MNK40 (Singa x Monokei Neko) -- macOS + EurKEY, nvim/tmux/Hammerspoon.
 *
 * Physical layout (48 keys, HHKB-ish 40%):
 *
 *   14 x 1u
 *   1.25u | 11 x 1u | 1.75u
 *   1.75u | 10 x 1u | 1.25u | 1u
 *   (blocker) 1u 1.25u 1u | 2.25u | 2.75u | 1u 1.25u 1u (blocker)
 *
 *   LAYOUT has 49 positions: the PCB's split space is 2u | 1u | 2u, and the
 *   bars sit on the outer two. The middle 1u position is unused (xxxxxxx).
 *
 * Ideas:
 *   - Left Option  = Alt/Meta in Ghostty (macos-option-as-alt = left) -> tmux/nvim M-hjkl.
 *     Right Option = EurKEY level 3 -> umlauts.
 *     Meta lives on F (hold) for the left hand and on a plain key for the right hand;
 *     right Option is the second key from the left, Cmd sits next to the left bar.
 *   - F is the only tap-hold letter. Every other letter is a plain key, so h/j/k/l
 *     repeat when held and nothing else on the alphas depends on timing.
 *   - Right bar = Space, hold = NAV (hjkl arrows, plain mods under the left hand).
 *     Left bar  = Backspace, hold = SYM (number row moved down one row, shifted symbols
 *     below it). _ and - sit under the right hand, which is free then.
 *     Both bars = FN  (F-keys, media, bootloader).
 */

// Inactive key
#define xxxxxxx KC_NO

// The one home row mod: left Alt (terminal Meta) for M-h/j/k/l
#define HM_F LALT_T(KC_F)

// Caps Lock position: tap Esc, hold Ctrl (tmux prefix = this + Space)
#define CTL_ESC LCTL_T(KC_ESC)

// Thumbs
#define SYM_BSP LT(SYM, KC_BSPC)
#define NAV_SPC LT(NAV, KC_SPC)

// Hammerspoon leader (ctrl+alt) as one key; add Shift / Cmd for the other two leaders
#define HS_LEAD LCA(KC_NO)

// EurKEY: Option+5
#define EU_EURO RALT(KC_5)

enum layers {
    BASE = 0,
    SYM,
    NAV,
    FN,
};

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {

    /* BASE
     * Tab   Q   W   E   R   T   Y   U   I   O   P   [   ]   Bspc
     * Esc/Ctl A   S   D  F/⌥L G   H   J   K   L   ;   '      Enter
     * ⇧ (     Z   X   C   V   B   N   M   ,   .   /   ⇧ )   CapsWord
     *      HSlead ROpt LCmd  [Bspc/SYM] [Space/NAV]  RCmd LOpt RCtl
     */
    [BASE] = LAYOUT(
        KC_TAB,  KC_Q,    KC_W,    KC_E,    KC_R,    KC_T,    KC_Y,    KC_U,    KC_I,    KC_O,    KC_P,    KC_LBRC, KC_RBRC, KC_BSPC,
        CTL_ESC, KC_A,    KC_S,    KC_D,    HM_F,    KC_G,    KC_H,    KC_J,    KC_K,    KC_L,    KC_SCLN, KC_QUOT,          KC_ENT,
        SC_LSPO,          KC_Z,    KC_X,    KC_C,    KC_V,    KC_B,    KC_N,    KC_M,    KC_COMM, KC_DOT,  KC_SLSH, SC_RSPC, CW_TOGG,
                 HS_LEAD, KC_ROPT, KC_LCMD,          SYM_BSP, xxxxxxx, NAV_SPC,          KC_RCMD, KC_LOPT, KC_RCTL
    ),

    /* SYM (hold left bar): the number row, one row lower.
     * Home row = Shift+number of the key above it, except { } under 9 0: ( ) are on the
     * Shift keys. Bottom row = what is left, _ and - under the right hand.
     *  `    1   2   3   4   5   6   7   8   9   0   -   =   Bspc
     *  _     !   @   #   $   %   ^   &   *   {   }   \      _
     *  _       ~   |   +   =   €   _   -   ,   .   /   _    _
     */
    [SYM] = LAYOUT(
        KC_GRV,  KC_1,    KC_2,    KC_3,    KC_4,    KC_5,    KC_6,    KC_7,    KC_8,    KC_9,    KC_0,    KC_MINS, KC_EQL,  KC_BSPC,
        _______, KC_EXLM, KC_AT,   KC_HASH, KC_DLR,  KC_PERC, KC_CIRC, KC_AMPR, KC_ASTR, KC_LCBR, KC_RCBR, KC_BSLS,          _______,
        _______,          KC_TILD, KC_PIPE, KC_PLUS, KC_EQL,  EU_EURO, KC_UNDS, KC_MINS, _______, _______, _______, _______, _______,
                 _______, _______, _______,          _______, _______, _______,          _______, _______, _______
    ),

    /* NAV (hold right bar): vim arrows, paging above them, plain mods under the left hand.
     * Opt is on F here too, so F + bar + H is Opt+Left in either order.
     *  _    .   .   .   .   .  Home PgDn PgUp End  .   .   .   Del
     *  _    Cmd Ctl Sft Opt  .   ←   ↓   ↑   →   .   .      _
     */
    [NAV] = LAYOUT(
        _______, _______, _______, _______, _______, _______, KC_HOME, KC_PGDN, KC_PGUP, KC_END,  _______, _______, _______, KC_DEL,
        _______, KC_LCMD, KC_LCTL, KC_LSFT, KC_LOPT, _______, KC_LEFT, KC_DOWN, KC_UP,   KC_RGHT, _______, _______,          _______,
        _______,          _______, _______, _______, _______, _______, _______, _______, _______, _______, _______, _______, _______,
                 _______, _______, _______,          _______, _______, _______,          _______, _______, _______
    ),

    /* FN (hold both bars)
     *  _   F1  F2  F3  F4  F5  F6  F7  F8  F9  F10 F11 F12  Bspc
     *  _    .   .   .   .   .  Prev Vol- Vol+ Next Play Mute  _
     *  _      .   .   .   .  Boot Bri- Bri+  .   .   .   _    _
     */
    [FN] = LAYOUT(
        _______, KC_F1,   KC_F2,   KC_F3,   KC_F4,   KC_F5,   KC_F6,   KC_F7,   KC_F8,   KC_F9,   KC_F10,  KC_F11,  KC_F12,  KC_BSPC,
        _______, xxxxxxx, xxxxxxx, xxxxxxx, xxxxxxx, xxxxxxx, KC_MPRV, KC_VOLD, KC_VOLU, KC_MNXT, KC_MPLY, KC_MUTE,          _______,
        _______,          xxxxxxx, xxxxxxx, xxxxxxx, xxxxxxx, QK_BOOT, KC_BRID, KC_BRIU, xxxxxxx, xxxxxxx, xxxxxxx, _______, xxxxxxx,
                 _______, _______, _______,          _______, _______, _______,          _______, _______, _______
    )

};

// Chordal Hold: F only becomes Alt when the next key is on the OTHER hand, so
// same-hand rolls ("fa", "fr", "ft") always type letters. Thumbs, Ctrl/Esc and
// the Shift keys are exempt ('*'): Ctrl+C works, and F then Shift still gives Alt+Shift.
const char chordal_hold_layout[MATRIX_ROWS][MATRIX_COLS] PROGMEM = LAYOUT(
    'L',     'L',     'L',     'L',     'L',     'L',     'R',     'R',     'R',     'R',     'R',     'R',     'R',     'R',
    '*',     'L',     'L',     'L',     'L',     'L',     'R',     'R',     'R',     'R',     'R',     'R',              'R',
    '*',              'L',     'L',     'L',     'L',     'L',     'R',     'R',     'R',     'R',     'R',     '*',     'R',
             '*',     '*',     '*',              '*',     '*',     '*',              '*',     '*',     '*'
);

// Permissive Hold on every tap-hold key but the Space/NAV bar: rolling from Space
// into the next word (letter pressed and released while Space is still down)
// types "space + letter". NAV needs the bar held past TAPPING_TERM.
bool get_permissive_hold(uint16_t keycode, keyrecord_t *record) {
    return keycode != NAV_SPC;
}

layer_state_t layer_state_set_user(layer_state_t state) {
    return update_tri_layer_state(state, SYM, NAV, FN);
}

bool process_record_user(uint16_t keycode, keyrecord_t *record) {
    switch (keycode) {
        case CTL_ESC:
            // Cmd+Esc (and Cmd+Shift+Esc) -> Cmd+` : cycle windows of the front app.
            // Cmd+Opt+Esc (Force Quit) is left alone.
            if (record->tap.count > 0 && (get_mods() & MOD_MASK_GUI) && !(get_mods() & (MOD_MASK_CTRL | MOD_MASK_ALT))) {
                if (record->event.pressed) {
                    tap_code(KC_GRV);
                }
                return false;
            }
            return true;
    }
    return true;
}
