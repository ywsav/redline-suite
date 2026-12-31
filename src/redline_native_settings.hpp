// Redline Suite — GTA VI Native Settings Screen Controller (src/redline_native_settings.hpp)
// Header-only C++20 integration with VISE 1.2+ `vise_core_get_gameui_api` (`settings_page_*`).
// Designed to be included inside `redline_pause.hpp` (which `plugin.cpp` includes inside an
// anonymous namespace after `<vise.hpp>`, `<windows.h>`, `<algorithm>`, `<atomic>`, `<cstdio>`,
// `<cstring>`, `<string_view>`) or standalone in C++20 unit tests after those headers.
//
// Strictly attaches ONLY when invoked from Redline's existing bundled `VISE Plugins > Redline Suite`
// pause entry (zero top-level Pause Menu entries). Automatically returns `false` from `open()` on
// older VISE builds without `vise_core_get_gameui_api`, allowing seamless fallback to the legacy
// overlay in `redline_pause.hpp`.
#pragma once

namespace native_settings {

// -----------------------------------------------------------------------------
// VISE 1.2.2 Native GameUI Settings Pages C-ABI mirror (works both with and
// without `<vise/game_ui.hpp>` so standard VISE SDK builds compile cleanly).
// -----------------------------------------------------------------------------
#ifdef VISE_GAME_UI_HPP
using SettingsRowDescV1 = ::vise_gameui_settings_row_desc_v1;
using GameUiApiV1 = ::vise_gameui_api_v1;
inline constexpr uint32_t kGameUiApiVersion = VISE_GAMEUI_API_VERSION;
inline constexpr uint32_t kRowKindBool = VISE_SETTINGS_ROW_BOOL;
inline constexpr uint32_t kRowKindInt = VISE_SETTINGS_ROW_INT;
inline constexpr uint32_t kRowKindFloat = VISE_SETTINGS_ROW_FLOAT;
inline constexpr uint32_t kRowKindList = VISE_SETTINGS_ROW_LIST;
inline constexpr uint32_t kRowKindAction = VISE_SETTINGS_ROW_ACTION;
#else
inline constexpr uint32_t kGameUiApiVersion = 1u;
inline constexpr uint32_t kRowKindBool = 0u;
inline constexpr uint32_t kRowKindInt = 1u;
inline constexpr uint32_t kRowKindFloat = 2u;
inline constexpr uint32_t kRowKindList = 3u;
inline constexpr uint32_t kRowKindAction = 4u;

struct SettingsRowDescV1 {
    uint32_t size;
    uint32_t kind;
    const char* label;
    const char* help;
    int32_t int_value;
    int32_t int_min;
    int32_t int_max;
    int32_t int_step;
    int32_t int_default;
    float float_value;
    float float_min;
    float float_max;
    float float_step;
    float float_default;
    const char* const* options;
    uint32_t option_count;
    uint32_t flags;
};

struct GameUiApiV1 {
    uint32_t size;
    uint32_t version;
    uint32_t available;
    uint32_t reserved;
    void* ctx;
    void* reserved_slots[96];

    vise_status_t (VISE_CALL* settings_page_create)(
        void* ctx, const char* title, uint32_t* out_page_id);
    vise_status_t (VISE_CALL* settings_page_destroy)(
        void* ctx, uint32_t page_id);
    vise_status_t (VISE_CALL* settings_page_tab_add)(
        void* ctx, uint32_t page_id, const char* label, uint32_t* out_tab_id);
    vise_status_t (VISE_CALL* settings_page_section_add)(
        void* ctx, uint32_t tab_id, const char* label, uint32_t* out_section_id);
    vise_status_t (VISE_CALL* settings_page_row_add)(
        void* ctx, uint32_t section_id, const SettingsRowDescV1* desc, uint32_t* out_row_id);
    vise_status_t (VISE_CALL* settings_page_row_set_int)(
        void* ctx, uint32_t row_id, int32_t value);
    vise_status_t (VISE_CALL* settings_page_row_set_float)(
        void* ctx, uint32_t row_id, float value);
    vise_status_t (VISE_CALL* settings_page_row_set_range)(
        void* ctx, uint32_t row_id,
        int32_t int_min, int32_t int_max, int32_t int_step,
        float float_min, float float_max, float float_step);
    vise_status_t (VISE_CALL* settings_page_row_poll)(
        void* ctx, uint32_t row_id,
        int32_t* out_int_value, float* out_float_value, int32_t* out_changed);
    vise_status_t (VISE_CALL* settings_page_open)(
        void* ctx, uint32_t page_id);
    vise_status_t (VISE_CALL* settings_page_is_open)(
        void* ctx, uint32_t page_id, int32_t* out_open);
    vise_status_t (VISE_CALL* settings_page_row_set_help)(
        void* ctx, uint32_t row_id, const char* help);
    vise_status_t (VISE_CALL* settings_page_get_focused_row)(
        void* ctx, uint32_t page_id, uint32_t* out_row_id);
    vise_status_t (VISE_CALL* settings_page_select_tab)(
        void* ctx, uint32_t page_id, uint32_t tab_id);
    void* reserved_raster_frame;
    void* reserved_sprite_budget;
    vise_status_t (VISE_CALL* settings_page_row_set_visible_when)(
        void* ctx, uint32_t row_id, uint32_t controller_row_id,
        int32_t min_value, int32_t max_value);
};
#endif

// Compile-time ABI verification against VISE 1.2.2 C-ABI.
static_assert(sizeof(SettingsRowDescV1) == 80u,
              "vise_gameui_settings_row_desc_v1 size mismatch (expected 80 bytes)");
static_assert(offsetof(SettingsRowDescV1, int_value) == 24u);
static_assert(offsetof(SettingsRowDescV1, float_value) == 44u);
static_assert(offsetof(SettingsRowDescV1, options) == 64u);
static_assert(offsetof(SettingsRowDescV1, option_count) == 72u);

static_assert(offsetof(GameUiApiV1, size) == 0u);
static_assert(offsetof(GameUiApiV1, ctx) == 16u);
static_assert(offsetof(GameUiApiV1, settings_page_create) == 792u);
static_assert(offsetof(GameUiApiV1, settings_page_destroy) == 800u);
static_assert(offsetof(GameUiApiV1, settings_page_tab_add) == 808u);
static_assert(offsetof(GameUiApiV1, settings_page_section_add) == 816u);
static_assert(offsetof(GameUiApiV1, settings_page_row_add) == 824u);
static_assert(offsetof(GameUiApiV1, settings_page_row_set_int) == 832u);
static_assert(offsetof(GameUiApiV1, settings_page_row_set_float) == 840u);
static_assert(offsetof(GameUiApiV1, settings_page_row_set_range) == 848u);
static_assert(offsetof(GameUiApiV1, settings_page_row_poll) == 856u);
static_assert(offsetof(GameUiApiV1, settings_page_open) == 864u);
static_assert(offsetof(GameUiApiV1, settings_page_is_open) == 872u);
static_assert(offsetof(GameUiApiV1, settings_page_row_set_help) == 880u);
static_assert(offsetof(GameUiApiV1, settings_page_get_focused_row) == 888u);
static_assert(offsetof(GameUiApiV1, settings_page_select_tab) == 896u);
static_assert(offsetof(GameUiApiV1, settings_page_row_set_visible_when) == 920u);

using GetGameUiApiFn = int (VISE_CALL*)(void* out_api, uint32_t api_size);

inline constexpr size_t kTabCount = 5u;
inline constexpr size_t kSectionCount = 8u;
inline constexpr size_t kRowCount = 43u;
inline constexpr uint64_t kOpenGraceMs = 1500u;

// Canonical 43 upstream Redline settings organized into 5 native tabs.
enum RowId : uint8_t {
    // Tab 1: Overview & Volume (9 rows)
    kRowMaster = 0,
    kRowDriveMode,        // style1 (LIST 4)
    kRowLevel,            // level (INT 0..100 step 10)
    kRowMixEngine,        // mix3
    kRowMixPops,          // mix4
    kRowMixTurbo,         // mix5
    kRowMixSupercharger,  // mix6
    kRowMixBov,           // mix7
    kRowMixBlips,         // mix8

    // Tab 2: Engine & Shifts (8 rows)
    kRowOptEngineRun,     // option6
    kRowOptEngineStart,   // option7
    kRowOptLiftShift,     // option8
    kRowOptDownshiftBlip, // option5 (default 0)
    kRowStyleEngineChar,  // style4 (LIST 3)
    kRowStyleRoomRefl,    // style11
    kRowOptElectricMotor, // option9
    kRowOptEvIntake,      // option18 (default 0, visible_when option9)

    // Tab 3: Exhaust & Flames (14 rows)
    kRowOptLaunchPops,    // option1
    kRowOptLiftoffPops,   // option2
    kRowOptShiftPops,     // option15
    kRowOptLimiterPops,   // option16
    kRowOptBurble,        // option13
    kRowOptTrafficPops,   // option4
    kRowOptFlames,        // option3
    kRowOptBigFlames,     // option17
    kRowMixHeatGlow,      // mix1
    kRowMixHeatSmoke,     // mix2
    kRowStyleFlameColor,  // style2 (LIST 7)
    kRowStyleFlameSize,   // style3 (LIST 4)
    kRowFlameContact,     // flamecontact (default 0)
    kRowStyleNitrous,     // style10

    // Tab 4: Boost & Street (9 rows)
    kRowOptTurboSpool,    // option10
    kRowOptBov,           // option11
    kRowOptFlutter,       // option14
    kRowOptSupercharger,  // option12
    kRowStyleCrowd,       // style5
    kRowStyleRevReplies,  // style8 (default 0)
    kRowStyleAlarms,      // style9 (default 0)
    kRowStyleNoiseWarn,   // style6
    kRowStyleOneStar,     // style7 (default 0)

    // Tab 5: System (3 rows)
    kRowStyleAddonMatch,  // style12
    kRowCompat,           // compat (LIST 3)
    kRowReset,            // reset (ACTION)

    kRowTotalCount
};
static_assert(static_cast<size_t>(kRowTotalCount) == kRowCount);

struct RowText {
    const char* label;
    const char* help;
};

struct Catalog {
    const char* page_title;
    const char* tabs[kTabCount];
    const char* sections[kSectionCount];
    RowText rows[kRowCount];
    const char* drive_mode_opts[4];
    const char* engine_char_opts[3];
    const char* flame_color_opts[7];
    const char* flame_size_opts[4];
    const char* compat_opts[3];
};

inline constexpr Catalog kCatalog = {
    "Redline Suite",
    {
        "Overview & Volume",
        "Engine & Shifts",
        "Exhaust & Flames",
        "Boost & Street",
        "System"
    },
    {
        "Suite",
        "Audio levels",
        "Engine and shifts",
        "Pops and exhaust",
        "Flames and heat",
        "Turbo and supercharger",
        "Street reactions",
        "Compatibility and reset"
    },
    {
        // Tab 1: Overview & Volume (9)
        {"Enable Redline", "Keep individual choices when off."},
        {"Drive mode", "Street keeps your mix. Quiet holds pops. Show unlocks optional events."},
        {"Redline volume", "Master volume for all Redline synthesized engine, exhaust, and boost audio (0% to 100%)."},
        {"Engine and starts", "Adjusts volume for synthesized engine running tone, startups, and shift accents."},
        {"Player pops", "Adjusts volume for your vehicle's exhaust pops, bangs, and overrun burble."},
        {"Turbo spool", "Adjusts volume for turbocharger turbine whistle and boost spooling."},
        {"Supercharger", "Adjusts volume for belt-driven supercharger whine under throttle."},
        {"Blow-off and flutter", "Adjusts volume for blow-off valve release and compressor surge flutter on throttle lift."},
        {"Downshift blips", "Adjusts volume for automatic throttle rev-match blips during downshifts."},

        // Tab 2: Engine & Shifts (8)
        {"Engine running sound", "Synthesized multi-harmonic engine tone matched to vehicle class, RPM, and throttle load."},
        {"Engine starts", "Adds starter crank and ignition bark when firing up the engine."},
        {"Lift and shift accents", "Adds mechanical intake, driveline, and throttle-close transients on gear changes and lift-off."},
        {"Downshift rev-match blips", "Blips throttle RPM on downshifts for crisp rev-matched gear changes. Defaults to off."},
        {"Engine character", "Changes the engine load blend. No changes to power or gear ratios."},
        {"Room reflections", "Engine reflections in covered spaces. Changes apply on resume."},
        {"Electric motors", "Synthesized inverter and traction motor whine for electric and hybrid vehicles."},
        {"EV intake sound", "Optional air sound under load. Requires Electric motors."},

        // Tab 3: Exhaust & Flames (14)
        {"Launch control pops", "Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs."},
        {"Lift-off pops and anti-lag", "Triggers overrun pops and aggressive turbo anti-lag bangs when lifting off high-RPM throttle."},
        {"Shift pops", "Fires crisp exhaust ignition pops during full-throttle upshifts."},
        {"Rev limiter pops", "Adds rapid exhaust crackles when bouncing off the engine rev limiter."},
        {"Exhaust burble", "Adds low-frequency overrun exhaust burble when coasting off throttle."},
        {"Traffic pops", "Allows nearby tuned sports and supercar NPC traffic to produce occasional exhaust pops."},
        {"Exhaust flames", "Renders dynamic exhaust tailpipe flames synchronized with backfire events."},
        {"Big flames", "Allows larger multi-frame flame plumes on heavy anti-lag, high-load shifts, and launch bursts."},
        {"Exhaust heat glow", "Requires Exhaust flames. Pops stay independent."},
        {"Hot exhaust smoke", "Emits subtle heat vapor from hot tailpipes after sustained bursts. Requires Exhaust flames."},
        {"Flame color", "Player flames only. Nitrous keeps its blue tint."},
        {"Flame size", "Player only. Heat, traffic and frame protection stay independent."},
        {"Ignite pedestrians on repeated hits", "Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police."},
        {"Nitrous effects", "Requires fitted NOS. Follows burble and flame switches."},

        // Tab 4: Boost & Street (9)
        {"Turbo whistle and spool", "Enables dynamic turbocharger boost building and turbine whistle on turbocharged vehicles."},
        {"Blow-off valve", "Releases pressurized intake air with a crisp blow-off hiss when closing throttle after boost."},
        {"Turbo flutter", "Adds compressor surge flutter on partial-boost lift-off and high-pressure setups."},
        {"Supercharger whine", "Enables RPM-locked supercharger gear whine on supercharged muscle and performance cars."},
        {"Crowd reactions", "Bystanders may watch, film, approach, cheer or disapprove."},
        {"Rev replies", "Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio."},
        {"Parked alarms", "Show mode. Loud revs or pops near empty parked cars can set off several alarms."},
        {"Noise warnings", "Nearby officers can warn you after repeated loud events."},
        {"One star after warning", "Show only. Requires a visible warning and repeated noise."},

        // Tab 5: System (3)
        {"Add-on matching", "Only exact known aliases. Unknown vehicles keep original audio."},
        {"Exhaust compatibility", "Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices."},
        {"Restore defaults", "Reset settings. Downshift blips and EV intake default to off."}
    },
    {"Street", "Quiet", "Race", "Show"},
    {"Auto", "Touring", "Sport"},
    {"Fitted", "Amber", "Blue", "Violet", "Red", "Green", "White"},
    {"Normal", "Small", "Medium", "Large"},
    {"Auto", "Share", "Full"}
};

constexpr bool valid_gameui_text(const char* s) noexcept {
    if (!s || s[0] == '\0') return false;
    size_t len = 0u;
    while (s[len] != '\0') {
        const auto ch = static_cast<unsigned char>(s[len]);
        if (ch < 0x20u || ch == 0x7Fu) return false;
        ++len;
        if (len > 255u) return false;
    }
    return len >= 1u && len <= 255u;
}

template <size_t N>
constexpr bool valid_text_array(const char* const (&arr)[N]) noexcept {
    for (size_t i = 0u; i < N; ++i) {
        if (!valid_gameui_text(arr[i])) return false;
    }
    return true;
}

constexpr bool validate_catalog(const Catalog& c) noexcept {
    if (!valid_gameui_text(c.page_title)) return false;
    if (!valid_text_array(c.tabs)) return false;
    if (!valid_text_array(c.sections)) return false;
    for (size_t i = 0u; i < kRowCount; ++i) {
        if (!valid_gameui_text(c.rows[i].label)) return false;
        if (!valid_gameui_text(c.rows[i].help)) return false;
    }
    return valid_text_array(c.drive_mode_opts) &&
           valid_text_array(c.engine_char_opts) &&
           valid_text_array(c.flame_color_opts) &&
           valid_text_array(c.flame_size_opts) &&
           valid_text_array(c.compat_opts);
}
static_assert(validate_catalog(kCatalog), "Native Settings catalog failed 255-byte UTF-8 check");

// Canonical defaults matching scripts/Redline.luau:
// defaults = "11110" .. string.rep("1", 12) .. "0" (option5 & option18 default off).
// standard = "000011000111".
inline constexpr uint8_t kDefaultOptions[18] = {
    1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0
};
inline constexpr int32_t kDefaultStyles[12] = {
    0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1
};
inline constexpr int32_t kStyleOptionCounts[12] = {
    4, 7, 4, 3, 2, 2, 2, 2, 2, 2, 2, 2
};

struct State {
    bool master = true;
    uint8_t options[18] = {1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0};
    int32_t level_hex = 10; // 0..10 -> 0..100%
    uint8_t mix_bool[2] = {1, 1};
    int32_t mix_vol_hex[6] = {10, 10, 10, 10, 10, 10}; // mix3..mix8
    int32_t style[12] = {0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1};
    bool flame_contact = false;
    int32_t compat = 0; // 0=Auto, 1=Share, 2=Full
    bool compat_detected = false;

    void reset_defaults() noexcept {
        master = true;
        std::memcpy(options, kDefaultOptions, sizeof(options));
        level_hex = 10;
        mix_bool[0] = 1;
        mix_bool[1] = 1;
        for (int i = 0; i < 6; ++i) mix_vol_hex[i] = 10;
        std::memcpy(style, kDefaultStyles, sizeof(style));
        flame_contact = false;
        compat = 0;
    }
};

inline int32_t parse_hex_digit(char ch) noexcept {
    if (ch >= '0' && ch <= '9') return ch - '0';
    if (ch == 'A' || ch == 'a') return 10;
    return -1;
}

inline char format_hex_digit(int32_t val) noexcept {
    const int32_t clamped = std::clamp(val, 0, 10);
    return clamped == 10 ? 'A' : static_cast<char>('0' + clamped);
}

inline int32_t row_value_from_state(const State& s, RowId id) noexcept {
    switch (id) {
    case kRowMaster:           return s.master ? 1 : 0;
    case kRowDriveMode:        return s.style[0];
    case kRowLevel:            return std::clamp(s.level_hex, 0, 10) * 10;
    case kRowMixEngine:        return std::clamp(s.mix_vol_hex[0], 0, 10) * 10;
    case kRowMixPops:          return std::clamp(s.mix_vol_hex[1], 0, 10) * 10;
    case kRowMixTurbo:         return std::clamp(s.mix_vol_hex[2], 0, 10) * 10;
    case kRowMixSupercharger:  return std::clamp(s.mix_vol_hex[3], 0, 10) * 10;
    case kRowMixBov:           return std::clamp(s.mix_vol_hex[4], 0, 10) * 10;
    case kRowMixBlips:         return std::clamp(s.mix_vol_hex[5], 0, 10) * 10;

    case kRowOptEngineRun:     return s.options[5];
    case kRowOptEngineStart:   return s.options[6];
    case kRowOptLiftShift:     return s.options[7];
    case kRowOptDownshiftBlip: return s.options[4];
    case kRowStyleEngineChar:  return s.style[3];
    case kRowStyleRoomRefl:    return s.style[10];
    case kRowOptElectricMotor: return s.options[8];
    case kRowOptEvIntake:      return s.options[17];

    case kRowOptLaunchPops:    return s.options[0];
    case kRowOptLiftoffPops:   return s.options[1];
    case kRowOptShiftPops:     return s.options[14];
    case kRowOptLimiterPops:   return s.options[15];
    case kRowOptBurble:        return s.options[12];
    case kRowOptTrafficPops:   return s.options[3];
    case kRowOptFlames:        return s.options[2];
    case kRowOptBigFlames:     return s.options[16];
    case kRowMixHeatGlow:      return s.mix_bool[0];
    case kRowMixHeatSmoke:     return s.mix_bool[1];
    case kRowStyleFlameColor:  return s.style[1];
    case kRowStyleFlameSize:   return s.style[2];
    case kRowFlameContact:     return s.flame_contact ? 1 : 0;
    case kRowStyleNitrous:     return s.style[9];

    case kRowOptTurboSpool:    return s.options[9];
    case kRowOptBov:           return s.options[10];
    case kRowOptFlutter:       return s.options[13];
    case kRowOptSupercharger:  return s.options[11];
    case kRowStyleCrowd:       return s.style[4];
    case kRowStyleRevReplies:  return s.style[7];
    case kRowStyleAlarms:      return s.style[8];
    case kRowStyleNoiseWarn:   return s.style[5];
    case kRowStyleOneStar:     return s.style[6];

    case kRowStyleAddonMatch:  return s.style[11];
    case kRowCompat:           return std::clamp(s.compat, 0, 2);
    case kRowReset:
    case kRowTotalCount:
    default:                   return 0;
    }
}

struct SettingsPagesApi {
    void* ctx = nullptr;
    decltype(GameUiApiV1::settings_page_create) page_create = nullptr;
    decltype(GameUiApiV1::settings_page_destroy) page_destroy = nullptr;
    decltype(GameUiApiV1::settings_page_tab_add) tab_add = nullptr;
    decltype(GameUiApiV1::settings_page_section_add) section_add = nullptr;
    decltype(GameUiApiV1::settings_page_row_add) row_add = nullptr;
    decltype(GameUiApiV1::settings_page_row_set_int) row_set_int = nullptr;
    decltype(GameUiApiV1::settings_page_row_poll) row_poll = nullptr;
    decltype(GameUiApiV1::settings_page_open) page_open = nullptr;
    decltype(GameUiApiV1::settings_page_is_open) page_is_open = nullptr;
    decltype(GameUiApiV1::settings_page_row_set_help) row_set_help = nullptr;
    decltype(GameUiApiV1::settings_page_row_set_visible_when) row_set_visible_when = nullptr;

    static bool resolve(SettingsPagesApi& out, GetGameUiApiFn override_getter = nullptr) noexcept {
        GetGameUiApiFn get_fn = override_getter;
        if (!get_fn) {
            HMODULE mod = GetModuleHandleW(L"vise_core.dll");
            if (mod) {
                get_fn = reinterpret_cast<GetGameUiApiFn>(
                    reinterpret_cast<void*>(GetProcAddress(mod, "vise_core_get_gameui_api")));
            }
        }
        if (!get_fn) return false;

        GameUiApiV1 raw{};
        if (!get_fn(&raw, static_cast<uint32_t>(sizeof(raw)))) return false;

        constexpr size_t kMinReq =
            offsetof(GameUiApiV1, settings_page_is_open) + sizeof(void*);
        if (raw.size < kMinReq || raw.version != kGameUiApiVersion ||
            !raw.ctx || !raw.available) {
            return false;
        }
        if (!raw.settings_page_create || !raw.settings_page_destroy ||
            !raw.settings_page_tab_add || !raw.settings_page_section_add ||
            !raw.settings_page_row_add || !raw.settings_page_row_set_int ||
            !raw.settings_page_row_poll || !raw.settings_page_open ||
            !raw.settings_page_is_open) {
            return false;
        }

        out = {};
        out.ctx = raw.ctx;
        out.page_create = raw.settings_page_create;
        out.page_destroy = raw.settings_page_destroy;
        out.tab_add = raw.settings_page_tab_add;
        out.section_add = raw.settings_page_section_add;
        out.row_add = raw.settings_page_row_add;
        out.row_set_int = raw.settings_page_row_set_int;
        out.row_poll = raw.settings_page_row_poll;
        out.page_open = raw.settings_page_open;
        out.page_is_open = raw.settings_page_is_open;
        if (raw.size >= offsetof(GameUiApiV1, settings_page_row_set_help) + sizeof(void*)) {
            out.row_set_help = raw.settings_page_row_set_help;
        }
        if (raw.size >= offsetof(GameUiApiV1, settings_page_row_set_visible_when) + sizeof(void*)) {
            out.row_set_visible_when = raw.settings_page_row_set_visible_when;
        }
        return true;
    }
};

inline void emit_json_string_deferred(
    const vise_host_api_v1* host,
    std::string_view topic,
    std::string_view raw_value) noexcept {
    if (!host ||
        host->size < offsetof(vise_host_api_v1, emit_event) + sizeof(void*) ||
        !host->emit_event) {
        return;
    }
    char json_buf[256]{};
    const int n = std::snprintf(json_buf, sizeof(json_buf), "\"%.*s\"",
                                static_cast<int>(raw_value.size()), raw_value.data());
    if (n >= 2 && static_cast<size_t>(n) < sizeof(json_buf)) {
        const vise_str_view_t name_v{topic.data(), topic.size()};
        const vise_str_view_t payload_v{json_buf, static_cast<size_t>(n)};
        (void)host->emit_event(host->ctx, name_v, payload_v, VISE_EVENT_EMIT_DEFERRED);
    }
}

class Controller {
public:
    void set_api_getter_for_test(GetGameUiApiFn getter) noexcept {
        AcquireSRWLockExclusive(&page_lock_);
        test_getter_ = getter;
        ReleaseSRWLockExclusive(&page_lock_);
    }

    bool is_active() const noexcept {
        return active_.load(std::memory_order_acquire);
    }

    bool open() noexcept {
        State snap{};
        {
            AcquireSRWLockShared(&state_lock_);
            snap = state_;
            ReleaseSRWLockShared(&state_lock_);
        }

        AcquireSRWLockExclusive(&page_lock_);
        if (!has_page_) {
            SettingsPagesApi resolved{};
            if (!SettingsPagesApi::resolve(resolved, test_getter_) ||
                !build_locked(resolved, snap)) {
                ReleaseSRWLockExclusive(&page_lock_);
                return false;
            }
        } else {
            sync_rows_locked(snap, true);
            drain_stale_polls_locked();
        }

        if (api_.page_open(api_.ctx, page_id_) != VISE_OK) {
            ReleaseSRWLockExclusive(&page_lock_);
            return false;
        }
        opened_at_ms_ = GetTickCount64();
        seen_open_ = false;
        active_.store(true, std::memory_order_release);
        ReleaseSRWLockExclusive(&page_lock_);
        return true;
    }

    void unmount() noexcept {
        AcquireSRWLockExclusive(&page_lock_);
        destroy_locked();
        ReleaseSRWLockExclusive(&page_lock_);
    }

    void on_panel(std::string_view msg) noexcept {
        if (msg.size() >= 2u && msg.front() == '"' && msg.back() == '"') {
            msg = msg.substr(1u, msg.size() - 2u);
        }
        if (msg.empty()) return;

        if (msg == "U") {
            unmount();
            return;
        }

        bool updated = false;
        State snap{};
        {
            AcquireSRWLockExclusive(&state_lock_);
            if (msg.size() == 2u && msg[0] == 'G') {
                const int32_t v = parse_hex_digit(msg[1]);
                if (v >= 0) {
                    state_.level_hex = v;
                    updated = true;
                }
            } else if (msg.size() == 9u && msg[0] == 'M') {
                bool valid = (msg[1] == '0' || msg[1] == '1') &&
                             (msg[2] == '0' || msg[2] == '1');
                int32_t vols[6]{};
                for (int i = 0; valid && i < 6; ++i) {
                    vols[i] = parse_hex_digit(msg[static_cast<size_t>(3 + i)]);
                    if (vols[i] < 0) valid = false;
                }
                if (valid) {
                    state_.mix_bool[0] = msg[1] == '1' ? 1u : 0u;
                    state_.mix_bool[1] = msg[2] == '1' ? 1u : 0u;
                    for (int i = 0; i < 6; ++i) state_.mix_vol_hex[i] = vols[i];
                    updated = true;
                }
            } else if (msg.size() == 3u && msg[0] == 'C' &&
                       msg[1] >= '0' && msg[1] <= '2' &&
                       (msg[2] == '0' || msg[2] == '1')) {
                state_.compat = msg[1] - '0';
                state_.compat_detected = (msg[2] == '1');
                updated = true;
            } else if (msg.size() == 13u && msg[0] == 'D') {
                bool valid = true;
                int32_t parsed[12]{};
                for (size_t i = 0u; i < 12u; ++i) {
                    const char c = msg[1u + i];
                    if (c < '0' || c > '9') {
                        valid = false;
                        break;
                    }
                    const int32_t v = c - '0';
                    if (v >= kStyleOptionCounts[i]) {
                        valid = false;
                        break;
                    }
                    parsed[i] = v;
                }
                if (valid) {
                    std::memcpy(state_.style, parsed, sizeof(parsed));
                    updated = true;
                }
            } else if (msg.size() == 2u && msg[0] == 'F' &&
                       (msg[1] == '0' || msg[1] == '1')) {
                state_.flame_contact = (msg[1] == '1');
                updated = true;
            } else if ((msg.size() == 19u || msg.size() == 20u) && msg[0] == 'R') {
                bool valid = (msg[1] == '0' || msg[1] == '1');
                uint8_t opts[18]{};
                std::memcpy(opts, state_.options, sizeof(opts));
                for (size_t i = 0u; valid && (i + 2u) < msg.size(); ++i) {
                    const char c = msg[i + 2u];
                    if (c != '0' && c != '1') {
                        valid = false;
                    } else {
                        opts[i] = (c == '1') ? 1u : 0u;
                    }
                }
                if (valid) {
                    state_.master = (msg[1] == '1');
                    std::memcpy(state_.options, opts, sizeof(opts));
                    updated = true;
                }
            }
            if (updated) snap = state_;
            ReleaseSRWLockExclusive(&state_lock_);
        }

        if (!updated) return;

        AcquireSRWLockExclusive(&page_lock_);
        if (has_page_) {
            sync_rows_locked(snap, false);
        }
        ReleaseSRWLockExclusive(&page_lock_);
    }

    void poll(const vise_host_api_v1* host) noexcept {
        if (!active_.load(std::memory_order_acquire)) return;

        AcquireSRWLockExclusive(&page_lock_);
        if (!has_page_) {
            active_.store(false, std::memory_order_release);
            ReleaseSRWLockExclusive(&page_lock_);
            return;
        }

        int32_t polled_val[kRowCount]{};
        bool polled_changed[kRowCount]{};
        bool any_changed = false;

        for (size_t i = 0u; i < kRowCount; ++i) {
            if (row_ids_[i] == 0u) continue;
            int32_t iv = 0;
            int32_t ch = 0;
            if (api_.row_poll(api_.ctx, row_ids_[i], &iv, nullptr, &ch) == VISE_OK && ch != 0) {
                polled_val[i] = iv;
                polled_changed[i] = true;
                any_changed = true;
            }
        }

        if (any_changed) {
            if (polled_changed[kRowReset]) {
                State snap_after{};
                {
                    AcquireSRWLockExclusive(&state_lock_);
                    state_.reset_defaults();
                    snap_after = state_;
                    ReleaseSRWLockExclusive(&state_lock_);
                }
                sync_rows_locked(snap_after, true);
                drain_stale_polls_locked();
                emit_json_string_deferred(host, "redline.editreset", "1");
            } else {
                bool edit_bits_dirty = false;
                bool compat_dirty = false;
                char edit_mask[22]{}; // "C" + compat + 19-char mask + NUL
                edit_mask[0] = 'C';
                edit_mask[1] = '0';
                std::memset(edit_mask + 2, '.', 19u);
                edit_mask[21] = '\0';

                bool level_dirty = false;
                char level_char = 'A';

                bool mix_dirty = false;
                char mix_mask[9] = "........";

                bool style_dirty = false;
                char style_mask[13] = "............";

                bool contact_dirty = false;
                bool contact_val = false;

                State snap_after{};
                {
                    AcquireSRWLockExclusive(&state_lock_);
                    edit_mask[1] = static_cast<char>('0' + std::clamp(state_.compat, 0, 2));

                    auto set_opt = [&](size_t opt_idx, int32_t v) noexcept {
                        const uint8_t bit = (v != 0) ? 1u : 0u;
                        state_.options[opt_idx] = bit;
                        edit_mask[3u + opt_idx] = bit ? '1' : '0';
                        edit_bits_dirty = true;
                    };

                    if (polled_changed[kRowMaster]) {
                        state_.master = (polled_val[kRowMaster] != 0);
                        edit_mask[2] = state_.master ? '1' : '0';
                        edit_bits_dirty = true;
                    }
                    if (polled_changed[kRowCompat]) {
                        state_.compat = std::clamp(polled_val[kRowCompat], 0, 2);
                        edit_mask[1] = static_cast<char>('0' + state_.compat);
                        compat_dirty = true;
                    }

                    if (polled_changed[kRowOptLaunchPops])    set_opt(0,  polled_val[kRowOptLaunchPops]);
                    if (polled_changed[kRowOptLiftoffPops])   set_opt(1,  polled_val[kRowOptLiftoffPops]);
                    if (polled_changed[kRowOptFlames])        set_opt(2,  polled_val[kRowOptFlames]);
                    if (polled_changed[kRowOptTrafficPops])   set_opt(3,  polled_val[kRowOptTrafficPops]);
                    if (polled_changed[kRowOptDownshiftBlip]) set_opt(4,  polled_val[kRowOptDownshiftBlip]);
                    if (polled_changed[kRowOptEngineRun])     set_opt(5,  polled_val[kRowOptEngineRun]);
                    if (polled_changed[kRowOptEngineStart])   set_opt(6,  polled_val[kRowOptEngineStart]);
                    if (polled_changed[kRowOptLiftShift])     set_opt(7,  polled_val[kRowOptLiftShift]);
                    if (polled_changed[kRowOptElectricMotor]) set_opt(8,  polled_val[kRowOptElectricMotor]);
                    if (polled_changed[kRowOptTurboSpool])    set_opt(9,  polled_val[kRowOptTurboSpool]);
                    if (polled_changed[kRowOptBov])           set_opt(10, polled_val[kRowOptBov]);
                    if (polled_changed[kRowOptSupercharger])  set_opt(11, polled_val[kRowOptSupercharger]);
                    if (polled_changed[kRowOptBurble])        set_opt(12, polled_val[kRowOptBurble]);
                    if (polled_changed[kRowOptFlutter])       set_opt(13, polled_val[kRowOptFlutter]);
                    if (polled_changed[kRowOptShiftPops])     set_opt(14, polled_val[kRowOptShiftPops]);
                    if (polled_changed[kRowOptLimiterPops])   set_opt(15, polled_val[kRowOptLimiterPops]);
                    if (polled_changed[kRowOptBigFlames])     set_opt(16, polled_val[kRowOptBigFlames]);
                    if (polled_changed[kRowOptEvIntake])      set_opt(17, polled_val[kRowOptEvIntake]);

                    if (polled_changed[kRowLevel]) {
                        state_.level_hex = std::clamp((polled_val[kRowLevel] + 5) / 10, 0, 10);
                        level_char = format_hex_digit(state_.level_hex);
                        level_dirty = true;
                    }

                    if (polled_changed[kRowMixHeatGlow]) {
                        state_.mix_bool[0] = (polled_val[kRowMixHeatGlow] != 0) ? 1u : 0u;
                        mix_mask[0] = state_.mix_bool[0] ? '1' : '0';
                        mix_dirty = true;
                    }
                    if (polled_changed[kRowMixHeatSmoke]) {
                        state_.mix_bool[1] = (polled_val[kRowMixHeatSmoke] != 0) ? 1u : 0u;
                        mix_mask[1] = state_.mix_bool[1] ? '1' : '0';
                        mix_dirty = true;
                    }
                    static constexpr RowId kMixVolRows[6] = {
                        kRowMixEngine, kRowMixPops, kRowMixTurbo,
                        kRowMixSupercharger, kRowMixBov, kRowMixBlips
                    };
                    for (size_t m = 0u; m < 6u; ++m) {
                        const RowId mrid = kMixVolRows[m];
                        if (polled_changed[mrid]) {
                            state_.mix_vol_hex[m] = std::clamp((polled_val[mrid] + 5) / 10, 0, 10);
                            mix_mask[2u + m] = format_hex_digit(state_.mix_vol_hex[m]);
                            mix_dirty = true;
                        }
                    }

                    static constexpr RowId kStyleRows[12] = {
                        kRowDriveMode, kRowStyleFlameColor, kRowStyleFlameSize, kRowStyleEngineChar,
                        kRowStyleCrowd, kRowStyleNoiseWarn, kRowStyleOneStar, kRowStyleRevReplies,
                        kRowStyleAlarms, kRowStyleNitrous, kRowStyleRoomRefl, kRowStyleAddonMatch
                    };
                    for (size_t si = 0u; si < 12u; ++si) {
                        const RowId srid = kStyleRows[si];
                        if (polled_changed[srid]) {
                            const int32_t clamped = std::clamp(polled_val[srid], 0, kStyleOptionCounts[si] - 1);
                            state_.style[si] = clamped;
                            style_mask[si] = static_cast<char>('0' + clamped);
                            style_dirty = true;
                        }
                    }

                    if (polled_changed[kRowFlameContact]) {
                        state_.flame_contact = (polled_val[kRowFlameContact] != 0);
                        contact_val = state_.flame_contact;
                        contact_dirty = true;
                    }

                    snap_after = state_;
                    ReleaseSRWLockExclusive(&state_lock_);
                }

                // Record synced values so incoming redline.panel echo does not trigger redundant writes.
                for (size_t i = 0u; i < kRowCount; ++i) {
                    if (i != kRowReset) {
                        last_synced_[i] = row_value_from_state(snap_after, static_cast<RowId>(i));
                    }
                }

                if (compat_dirty) {
                    emit_json_string_deferred(host, "redline.edit", {edit_mask, 21u});
                } else if (edit_bits_dirty) {
                    emit_json_string_deferred(host, "redline.edit", {edit_mask + 2, 19u});
                }
                if (level_dirty) {
                    emit_json_string_deferred(host, "redline.editlevel", {&level_char, 1u});
                }
                if (mix_dirty) {
                    emit_json_string_deferred(host, "redline.editmix", {mix_mask, 8u});
                }
                if (style_dirty) {
                    emit_json_string_deferred(host, "redline.editstyle", {style_mask, 12u});
                }
                if (contact_dirty) {
                    emit_json_string_deferred(host, "redline.editcontact", contact_val ? "1" : "0");
                }
            }
        }

        int32_t is_open = 0;
        const bool open_ok =
            api_.page_is_open(api_.ctx, page_id_, &is_open) == VISE_OK && is_open != 0;
        if (open_ok) {
            seen_open_ = true;
            ReleaseSRWLockExclusive(&page_lock_);
            return;
        }

        const uint64_t now = GetTickCount64();
        if (seen_open_ || (now - opened_at_ms_) >= kOpenGraceMs) {
            opened_at_ms_ = 0u;
            seen_open_ = false;
            active_.store(false, std::memory_order_release);
        }
        ReleaseSRWLockExclusive(&page_lock_);
    }

private:
    static SettingsRowDescV1 make_bool_desc(
        const RowText& txt, int32_t initial, int32_t def_val) noexcept {
        SettingsRowDescV1 d{};
        d.size = static_cast<uint32_t>(sizeof(d));
        d.kind = kRowKindBool;
        d.label = txt.label;
        d.help = txt.help;
        d.int_value = initial ? 1 : 0;
        d.int_min = 0;
        d.int_max = 1;
        d.int_step = 1;
        d.int_default = def_val ? 1 : 0;
        return d;
    }

    static SettingsRowDescV1 make_int_desc(
        const RowText& txt, int32_t initial,
        int32_t min_v, int32_t max_v, int32_t step_v, int32_t def_val) noexcept {
        SettingsRowDescV1 d{};
        d.size = static_cast<uint32_t>(sizeof(d));
        d.kind = kRowKindInt;
        d.label = txt.label;
        d.help = txt.help;
        d.int_value = std::clamp(initial, min_v, max_v);
        d.int_min = min_v;
        d.int_max = max_v;
        d.int_step = step_v;
        d.int_default = def_val;
        return d;
    }

    template <size_t N>
    static SettingsRowDescV1 make_list_desc(
        const RowText& txt, const char* const (&opts)[N],
        int32_t initial, int32_t def_val) noexcept {
        SettingsRowDescV1 d{};
        d.size = static_cast<uint32_t>(sizeof(d));
        d.kind = kRowKindList;
        d.label = txt.label;
        d.help = txt.help;
        d.int_value = std::clamp(initial, 0, static_cast<int32_t>(N - 1u));
        d.int_min = 0;
        d.int_max = static_cast<int32_t>(N - 1u);
        d.int_step = 1;
        d.int_default = std::clamp(def_val, 0, static_cast<int32_t>(N - 1u));
        d.options = opts;
        d.option_count = static_cast<uint32_t>(N);
        return d;
    }

    static SettingsRowDescV1 make_action_desc(const RowText& txt) noexcept {
        SettingsRowDescV1 d{};
        d.size = static_cast<uint32_t>(sizeof(d));
        d.kind = kRowKindAction;
        d.label = txt.label;
        d.help = txt.help;
        return d;
    }

    void destroy_locked() noexcept {
        if (has_page_ && page_id_ != 0u && api_.page_destroy) {
            (void)api_.page_destroy(api_.ctx, page_id_);
        }
        has_page_ = false;
        page_id_ = 0u;
        std::memset(tab_ids_, 0, sizeof(tab_ids_));
        std::memset(section_ids_, 0, sizeof(section_ids_));
        std::memset(row_ids_, 0, sizeof(row_ids_));
        std::memset(last_synced_, 0, sizeof(last_synced_));
        opened_at_ms_ = 0u;
        seen_open_ = false;
        active_.store(false, std::memory_order_release);
    }

    void drain_stale_polls_locked() noexcept {
        if (!has_page_ || !api_.row_poll) return;
        for (size_t i = 0u; i < kRowCount; ++i) {
            if (row_ids_[i] != 0u) {
                int32_t iv = 0;
                int32_t ch = 0;
                (void)api_.row_poll(api_.ctx, row_ids_[i], &iv, nullptr, &ch);
            }
        }
    }

    void sync_rows_locked(const State& snap, bool force) noexcept {
        if (!has_page_ || !api_.row_set_int) return;
        for (size_t i = 0u; i < kRowCount; ++i) {
            const auto id = static_cast<RowId>(i);
            if (id == kRowReset || row_ids_[i] == 0u) continue;
            const int32_t v = row_value_from_state(snap, id);
            if (force || last_synced_[i] != v) {
                (void)api_.row_set_int(api_.ctx, row_ids_[i], v);
                last_synced_[i] = v;
            }
        }
    }

    bool build_locked(const SettingsPagesApi& resolved, const State& snap) noexcept {
        destroy_locked();

        uint32_t pid = 0u;
        if (resolved.page_create(resolved.ctx, kCatalog.page_title, &pid) != VISE_OK || pid == 0u) {
            return false;
        }

        api_ = resolved;
        page_id_ = pid;
        has_page_ = true;

        for (size_t t = 0u; t < kTabCount; ++t) {
            if (api_.tab_add(api_.ctx, page_id_, kCatalog.tabs[t], &tab_ids_[t]) != VISE_OK ||
                tab_ids_[t] == 0u) {
                destroy_locked();
                return false;
            }
        }

        // 8 sections across 5 tabs:
        // Tab 0 -> Sec 0 (Suite), Sec 1 (Audio levels)
        // Tab 1 -> Sec 2 (Engine and shifts)
        // Tab 2 -> Sec 3 (Pops and exhaust), Sec 4 (Flames and heat)
        // Tab 3 -> Sec 5 (Turbo and supercharger), Sec 6 (Street reactions)
        // Tab 4 -> Sec 7 (Compatibility and reset)
        static constexpr uint8_t kSectionTabMap[kSectionCount] = {
            0u, 0u, 1u, 2u, 2u, 3u, 3u, 4u
        };
        for (size_t s = 0u; s < kSectionCount; ++s) {
            if (api_.section_add(api_.ctx, tab_ids_[kSectionTabMap[s]], kCatalog.sections[s],
                                 &section_ids_[s]) != VISE_OK ||
                section_ids_[s] == 0u) {
                destroy_locked();
                return false;
            }
        }

        auto add = [&](size_t sec_idx, RowId rid, const SettingsRowDescV1& desc) noexcept -> bool {
            uint32_t out_id = 0u;
            if (api_.row_add(api_.ctx, section_ids_[sec_idx], &desc, &out_id) != VISE_OK ||
                out_id == 0u) {
                return false;
            }
            row_ids_[rid] = out_id;
            last_synced_[rid] = desc.int_value;
            if (api_.row_set_help && desc.help && desc.help[0] != '\0') {
                (void)api_.row_set_help(api_.ctx, out_id, desc.help);
            }
            return true;
        };
        auto val = [&](RowId rid) noexcept { return row_value_from_state(snap, rid); };

        const bool ok =
            // Tab 1: Overview & Volume (9 rows)
            add(0, kRowMaster,          make_bool_desc(kCatalog.rows[kRowMaster], val(kRowMaster), 1)) &&
            add(0, kRowDriveMode,       make_list_desc(kCatalog.rows[kRowDriveMode], kCatalog.drive_mode_opts, val(kRowDriveMode), 0)) &&
            add(1, kRowLevel,           make_int_desc(kCatalog.rows[kRowLevel], val(kRowLevel), 0, 100, 10, 100)) &&
            add(1, kRowMixEngine,       make_int_desc(kCatalog.rows[kRowMixEngine], val(kRowMixEngine), 0, 100, 10, 100)) &&
            add(1, kRowMixPops,         make_int_desc(kCatalog.rows[kRowMixPops], val(kRowMixPops), 0, 100, 10, 100)) &&
            add(1, kRowMixTurbo,        make_int_desc(kCatalog.rows[kRowMixTurbo], val(kRowMixTurbo), 0, 100, 10, 100)) &&
            add(1, kRowMixSupercharger, make_int_desc(kCatalog.rows[kRowMixSupercharger], val(kRowMixSupercharger), 0, 100, 10, 100)) &&
            add(1, kRowMixBov,          make_int_desc(kCatalog.rows[kRowMixBov], val(kRowMixBov), 0, 100, 10, 100)) &&
            add(1, kRowMixBlips,        make_int_desc(kCatalog.rows[kRowMixBlips], val(kRowMixBlips), 0, 100, 10, 100)) &&

            // Tab 2: Engine & Shifts (8 rows)
            add(2, kRowOptEngineRun,     make_bool_desc(kCatalog.rows[kRowOptEngineRun], val(kRowOptEngineRun), 1)) &&
            add(2, kRowOptEngineStart,   make_bool_desc(kCatalog.rows[kRowOptEngineStart], val(kRowOptEngineStart), 1)) &&
            add(2, kRowOptLiftShift,     make_bool_desc(kCatalog.rows[kRowOptLiftShift], val(kRowOptLiftShift), 1)) &&
            add(2, kRowOptDownshiftBlip, make_bool_desc(kCatalog.rows[kRowOptDownshiftBlip], val(kRowOptDownshiftBlip), 0)) &&
            add(2, kRowStyleEngineChar,  make_list_desc(kCatalog.rows[kRowStyleEngineChar], kCatalog.engine_char_opts, val(kRowStyleEngineChar), 0)) &&
            add(2, kRowStyleRoomRefl,    make_bool_desc(kCatalog.rows[kRowStyleRoomRefl], val(kRowStyleRoomRefl), 1)) &&
            add(2, kRowOptElectricMotor, make_bool_desc(kCatalog.rows[kRowOptElectricMotor], val(kRowOptElectricMotor), 1)) &&
            add(2, kRowOptEvIntake,      make_bool_desc(kCatalog.rows[kRowOptEvIntake], val(kRowOptEvIntake), 0)) &&

            // Tab 3: Exhaust & Flames (14 rows)
            add(3, kRowOptLaunchPops,   make_bool_desc(kCatalog.rows[kRowOptLaunchPops], val(kRowOptLaunchPops), 1)) &&
            add(3, kRowOptLiftoffPops,  make_bool_desc(kCatalog.rows[kRowOptLiftoffPops], val(kRowOptLiftoffPops), 1)) &&
            add(3, kRowOptShiftPops,    make_bool_desc(kCatalog.rows[kRowOptShiftPops], val(kRowOptShiftPops), 1)) &&
            add(3, kRowOptLimiterPops,  make_bool_desc(kCatalog.rows[kRowOptLimiterPops], val(kRowOptLimiterPops), 1)) &&
            add(3, kRowOptBurble,       make_bool_desc(kCatalog.rows[kRowOptBurble], val(kRowOptBurble), 1)) &&
            add(3, kRowOptTrafficPops,  make_bool_desc(kCatalog.rows[kRowOptTrafficPops], val(kRowOptTrafficPops), 1)) &&
            add(4, kRowOptFlames,       make_bool_desc(kCatalog.rows[kRowOptFlames], val(kRowOptFlames), 1)) &&
            add(4, kRowOptBigFlames,    make_bool_desc(kCatalog.rows[kRowOptBigFlames], val(kRowOptBigFlames), 1)) &&
            add(4, kRowMixHeatGlow,     make_bool_desc(kCatalog.rows[kRowMixHeatGlow], val(kRowMixHeatGlow), 1)) &&
            add(4, kRowMixHeatSmoke,    make_bool_desc(kCatalog.rows[kRowMixHeatSmoke], val(kRowMixHeatSmoke), 1)) &&
            add(4, kRowStyleFlameColor, make_list_desc(kCatalog.rows[kRowStyleFlameColor], kCatalog.flame_color_opts, val(kRowStyleFlameColor), 0)) &&
            add(4, kRowStyleFlameSize,  make_list_desc(kCatalog.rows[kRowStyleFlameSize], kCatalog.flame_size_opts, val(kRowStyleFlameSize), 0)) &&
            add(4, kRowFlameContact,    make_bool_desc(kCatalog.rows[kRowFlameContact], val(kRowFlameContact), 0)) &&
            add(4, kRowStyleNitrous,    make_bool_desc(kCatalog.rows[kRowStyleNitrous], val(kRowStyleNitrous), 1)) &&

            // Tab 4: Boost & Street (9 rows)
            add(5, kRowOptTurboSpool,   make_bool_desc(kCatalog.rows[kRowOptTurboSpool], val(kRowOptTurboSpool), 1)) &&
            add(5, kRowOptBov,          make_bool_desc(kCatalog.rows[kRowOptBov], val(kRowOptBov), 1)) &&
            add(5, kRowOptFlutter,      make_bool_desc(kCatalog.rows[kRowOptFlutter], val(kRowOptFlutter), 1)) &&
            add(5, kRowOptSupercharger, make_bool_desc(kCatalog.rows[kRowOptSupercharger], val(kRowOptSupercharger), 1)) &&
            add(6, kRowStyleCrowd,      make_bool_desc(kCatalog.rows[kRowStyleCrowd], val(kRowStyleCrowd), 1)) &&
            add(6, kRowStyleRevReplies, make_bool_desc(kCatalog.rows[kRowStyleRevReplies], val(kRowStyleRevReplies), 0)) &&
            add(6, kRowStyleAlarms,     make_bool_desc(kCatalog.rows[kRowStyleAlarms], val(kRowStyleAlarms), 0)) &&
            add(6, kRowStyleNoiseWarn,  make_bool_desc(kCatalog.rows[kRowStyleNoiseWarn], val(kRowStyleNoiseWarn), 1)) &&
            add(6, kRowStyleOneStar,    make_bool_desc(kCatalog.rows[kRowStyleOneStar], val(kRowStyleOneStar), 0)) &&

            // Tab 5: System (3 rows)
            add(7, kRowStyleAddonMatch, make_bool_desc(kCatalog.rows[kRowStyleAddonMatch], val(kRowStyleAddonMatch), 1)) &&
            add(7, kRowCompat,          make_list_desc(kCatalog.rows[kRowCompat], kCatalog.compat_opts, val(kRowCompat), 0)) &&
            add(7, kRowReset,           make_action_desc(kCatalog.rows[kRowReset]));

        if (!ok) {
            destroy_locked();
            return false;
        }

        if (api_.row_set_visible_when) {
            (void)api_.row_set_visible_when(
                api_.ctx, row_ids_[kRowOptEvIntake], row_ids_[kRowOptElectricMotor], 1, 1);
        }

        drain_stale_polls_locked();
        return true;
    }

    SRWLOCK state_lock_ = SRWLOCK_INIT;
    State state_{};

    SRWLOCK page_lock_ = SRWLOCK_INIT;
    std::atomic<bool> active_{false};
    GetGameUiApiFn test_getter_ = nullptr;
    bool has_page_ = false;
    SettingsPagesApi api_{};
    uint32_t page_id_ = 0u;
    uint32_t tab_ids_[kTabCount]{};
    uint32_t section_ids_[kSectionCount]{};
    uint32_t row_ids_[kRowCount]{};
    int32_t last_synced_[kRowCount]{};
    uint64_t opened_at_ms_ = 0u;
    bool seen_open_ = false;
};

inline Controller& instance() noexcept {
    static Controller ctrl;
    return ctrl;
}

inline bool open() noexcept { return instance().open(); }
inline bool is_active() noexcept { return instance().is_active(); }
inline void on_panel(std::string_view msg) noexcept { instance().on_panel(msg); }
inline void poll(const vise_host_api_v1* host) noexcept { instance().poll(host); }
inline void unmount() noexcept { instance().unmount(); }

} // namespace native_settings
