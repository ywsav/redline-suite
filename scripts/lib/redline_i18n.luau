-- Redline Suite Localization Module (`scripts/lib/redline_i18n.luau`)
-- Supports default English ("en"), Simplified Chinese ("zh-CN"), automatic VISE/game locale
-- detection, and contributor drop-in locale tables (`scripts/lib/redline_locales/<code>.luau`).

local I18n = {}

I18n.ORDER = { "en", "zh-CN" }

I18n.LOCALE_NAMES = {
    en = "English",
    ["zh-CN"] = "简体中文",
}

I18n.LOCALES = {
    en = {
        menu_title = "Redline Suite",
        menu_desc = "Engine, exhaust, rev matching and boost",
        toast_title = "Redline",

        master_label = "Enable Redline",
        master_desc = "Keep individual choices when off.",

        row_1 = "Launch control pops",
        row_2 = "Lift-off pops and anti-lag",
        row_3 = "Exhaust flames",
        row_4 = "Traffic pops",
        row_5 = "Downshift rev-match blips",
        row_6 = "Engine running sound",
        row_7 = "Engine starts",
        row_8 = "Lift and shift accents",
        row_9 = "Electric motors",
        row_10 = "Turbo whistle and spool",
        row_11 = "Blow-off valve",
        row_12 = "Supercharger whine",
        row_13 = "Exhaust burble",
        row_14 = "Turbo flutter",
        row_15 = "Shift pops",
        row_16 = "Rev limiter pops",
        row_17 = "Big flames",
        row_18 = "EV intake sound",
        row_1_desc = "Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs.",
        row_18_desc = "Optional air sound under load. Requires Electric motors.",

        level_fmt = "Redline volume - {1}%",
        level_desc = "Redline audio only. Lower by 10%, then wrap to 100%. Use VISE Plugins for left and right.",

        mix_1 = "Exhaust heat glow",
        mix_2 = "Hot exhaust smoke",
        mix_3 = "Engine and starts",
        mix_4 = "Player pops",
        mix_5 = "Turbo spool",
        mix_6 = "Supercharger",
        mix_7 = "Blow-off and flutter",
        mix_8 = "Downshift blips",
        mix_heat_desc = "Requires Exhaust flames. Pops stay independent.",
        mix_vol_fmt = "{1} volume - {2}%",
        mix_vol_desc = "Select to lower by 10%. Wraps to 100% after mute. Use VISE Plugins for sliders.",

        style_fmt = "{1} - {2}",
        opt_off = "Off",
        opt_on = "On",

        style_1 = "Drive mode",
        style_1_opt_1 = "Street",
        style_1_opt_2 = "Quiet",
        style_1_opt_3 = "Race",
        style_1_opt_4 = "Show",
        style_1_desc = "Street keeps your mix. Quiet holds pops. Show unlocks optional events.",

        style_2 = "Flame color",
        style_2_opt_1 = "Fitted",
        style_2_opt_2 = "Amber",
        style_2_opt_3 = "Blue",
        style_2_opt_4 = "Violet",
        style_2_opt_5 = "Red",
        style_2_opt_6 = "Green",
        style_2_opt_7 = "White",
        style_2_desc = "Player flames only. Nitrous keeps its blue tint.",

        style_3 = "Flame size",
        style_3_opt_1 = "Normal",
        style_3_opt_2 = "Small",
        style_3_opt_3 = "Medium",
        style_3_opt_4 = "Large",
        style_3_desc = "Player only. Heat, traffic and frame protection stay independent.",

        style_4 = "Engine character",
        style_4_opt_1 = "Auto",
        style_4_opt_2 = "Touring",
        style_4_opt_3 = "Sport",
        style_4_desc = "Changes the engine load blend. No changes to power or gear ratios.",

        style_5 = "Crowd reactions",
        style_5_desc = "Bystanders may watch, film, approach, cheer or disapprove.",

        style_6 = "Noise warnings",
        style_6_desc = "Nearby officers can warn you after repeated loud events.",

        style_7 = "One star after warning",
        style_7_desc = "Show only. Requires a visible warning and repeated noise.",

        style_8 = "Rev replies",
        style_8_desc = "Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio.",

        style_9 = "Parked alarms",
        style_9_desc = "Show mode. Loud revs or pops near empty parked cars can set off several alarms.",

        style_10 = "Nitrous effects",
        style_10_desc = "Requires fitted NOS. Follows burble and flame switches.",

        style_11 = "Room reflections",
        style_11_desc = "Engine reflections in covered spaces. Changes apply on resume.",

        style_12 = "Add-on matching",
        style_12_desc = "Only exact known aliases. Unknown vehicles keep original audio.",

        flamecontact_label = "Ignite pedestrians on repeated hits",
        flamecontact_desc = "Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police.",

        group_1 = "Audio levels",
        group_2 = "Engine and shifts",
        group_3 = "Pops and exhaust",
        group_4 = "Flames and heat",
        group_5 = "Turbo and supercharger",
        group_6 = "Street reactions",
        group_7 = "Compatibility and reset",
        section_fmt = "{1}  >",
        section_desc = "Open Redline settings.",
        home_root = "<  Redline Suite",
        home_fmt = "<  Redline Suite  /  {1}",
        home_desc = "Return to all sections.",
        next_label = "Next setting",
        next_fmt = "Next setting  ({1}/{2})",
        next_desc = "Cycle through settings when VISE is nearly full.",

        compat_mode_1 = "Auto",
        compat_mode_2 = "Share",
        compat_mode_3 = "Full",
        compat_sharing = " (sharing)",
        compat_fmt = "Exhaust compatibility - {1}{2}",
        compat_desc = "Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices.",

        lang_auto_fmt = "Language - Auto ({1})",
        lang_explicit_fmt = "Language - {1}",
        lang_desc = "Auto follows VISE or game language (defaults to English). Select to switch.",

        reset_label = "Restore defaults",
        reset_desc = "Reset settings. Downshift blips and EV intake default to off.",

        phone_app_title = "Redline Audio",
        phone_brand_left = "REDLINE",
        phone_brand_right = "AUDIO",
        phone_home_title = "Sound controls",
        phone_confirm_title = "Reset settings?",
        phone_confirm_line1 = "Restore all sound and effect settings",
        phone_confirm_line2 = "to their original Redline values?",
        phone_cancel = "Cancel",
        phone_heading_1 = "Audio mixer",
        phone_heading_2 = "Engine & shifts",
        phone_heading_3 = "Pops & exhaust",
        phone_heading_4 = "Flames & heat",
        phone_heading_5 = "Forced induction",
        phone_heading_6 = "Street reactions",
        phone_heading_7 = "Preferences",
        phone_name_master = "Enable Redline",
        phone_name_level = "Master volume",
        phone_name_compat = "Exhaust sharing",
        phone_name_lang = "Language",
        phone_lang_auto_fmt = "Auto ({1})",
        phone_name_flamecontact = "Flame contact",
        phone_name_reset = "Restore defaults",
        phone_name_option2 = "Lift-off & anti-lag",
        phone_name_option5 = "Downshift blips",
        phone_name_option8 = "Lift & shift accents",
        phone_name_option10 = "Turbo spool",
        phone_name_option11 = "Blow-off valve",
        phone_name_style7 = "One-star escalation",
        phone_name_style11 = "Room reflections",
        phone_name_mix1 = "Heat glow",
        phone_name_mix2 = "Hot smoke",
        phone_name_mix3 = "Engine & startup",
        phone_name_mix4 = "Exhaust pops",
        phone_name_mix7 = "Blow-off & flutter",
        phone_hint_master = "Your settings stay saved when off.",
        phone_hint_style1 = "Show unlocks street events.",
        phone_hint_option1 = "Hold brake, gas and handbrake.",
        phone_hint_option18 = "Requires an electric motor.",
        phone_hint_mix1 = "Requires exhaust flames.",
        phone_hint_mix2 = "Requires exhaust flames.",
        phone_hint_style7 = "Show only. Requires noise warnings.",
        phone_hint_style8 = "Show only. Rev near slow traffic.",
        phone_hint_style9 = "Show only. Rev near parked cars.",
        phone_hint_style10 = "Requires fitted nitrous.",
        phone_hint_flamecontact = "Show only. Big flames can ignite NPCs.",
        phone_hint_compat = "Share yields exhaust and turbo effects.",
        phone_hint_lang = "Auto follows VISE or game language.",
        phone_hint_reset = "Resets all Redline settings and levels.",
        phone_hint_off = "Redline is off. Edits are still saved.",
        phone_hint_sharing = "Sharing exhaust and turbo effects.",
        phone_hint_sections = "L1 / R1    Previous / next section",
        phone_hint_home = "Choose a section to adjust settings.",
        phone_bar_kb = "Arrows   Adjust     Enter   Select     Backspace   Back",
        phone_bar_pad = "D-pad   Adjust      X / A   Select      O / B   Back",

        notice_backfire_held = "Backfire.asi detected. Redline exhaust effects held.",
        notice_backfire_full = "Backfire.asi detected. Full mode allows overlapping exhaust.",
        notice_kziox_held = "KZIOX detected. Redline exhaust and turbo effects held.",
        notice_kziox_full = "KZIOX detected. Full mode allows overlapping effects.",
        install_suite_files = "suite files",
        install_sep = ", ",
        notice_install_fmt = "Check {1}. Install the latest full Redline download.",

        police_warning = "Police warning: ease off the throttle and move on.",
    },

    ["zh-CN"] = {
        menu_title = "Redline 套件",
        menu_desc = "引擎声浪、排气回火、降档补油与增压控制",
        toast_title = "Redline 套件",

        master_label = "启用 Redline",
        master_desc = "关闭时仍保留各项独立开关设置。",

        row_1 = "弹射起步回火",
        row_2 = "收油回火与偏时点火",
        row_3 = "排气火焰",
        row_4 = "交通车辆回火",
        row_5 = "降档补油轰油",
        row_6 = "引擎运转声浪",
        row_7 = "引擎启动声浪",
        row_8 = "收油与换挡声浪细节",
        row_9 = "电机声浪",
        row_10 = "涡轮哨音与起压",
        row_11 = "泄压阀声",
        row_12 = "机械增压啸叫",
        row_13 = "排气低频咕噜声",
        row_14 = "涡轮松油颤音",
        row_15 = "换挡回火",
        row_16 = "断油回火",
        row_17 = "大型排气火焰",
        row_18 = "电车进气声",
        row_1_desc = "装备改装排气并停稳时，同时按住刹车、油门与手刹（PlayStation 手柄为 L2 + R2 + X）触发弹射回火；仅按手刹加踩油门可原地空轰油门。",
        row_18_desc = "负载时的可选进气气流声，需同时开启电机声浪。",

        level_fmt = "Redline 总音量 - {1}%",
        level_desc = "仅控制 Redline 音效音量。每次点击降低 10%，静音后回到 100%；可在 VISE Plugins 面板中左右微调。",

        mix_1 = "排气高温红热",
        mix_2 = "高温排气烟雾",
        mix_3 = "引擎与启动",
        mix_4 = "玩家回火",
        mix_5 = "涡轮起压",
        mix_6 = "机械增压",
        mix_7 = "泄压与颤音",
        mix_8 = "降档补油",
        mix_heat_desc = "需要开启“排气火焰”；回火声效保持独立运作。",
        mix_vol_fmt = "{1}音量 - {2}%",
        mix_vol_desc = "点击降低 10%，静音后回到 100%；可在 VISE Plugins 面板中使用滑条左右微调。",

        style_fmt = "{1} - {2}",
        opt_off = "关闭",
        opt_on = "开启",

        style_1 = "驾驶模式",
        style_1_opt_1 = "街道",
        style_1_opt_2 = "静音",
        style_1_opt_3 = "赛道",
        style_1_opt_4 = "展示",
        style_1_desc = "街道模式保留当前混音；静音模式抑制回火；展示模式解锁可选街头互动事件。",

        style_2 = "火焰颜色",
        style_2_opt_1 = "随车匹配",
        style_2_opt_2 = "琥珀橙",
        style_2_opt_3 = "湛蓝",
        style_2_opt_4 = "紫罗兰",
        style_2_opt_5 = "赤红",
        style_2_opt_6 = "翠绿",
        style_2_opt_7 = "纯白",
        style_2_desc = "仅影响玩家车辆排气火焰；氮气喷射始终保持蓝色火焰。",

        style_3 = "火焰大小",
        style_3_opt_1 = "标准",
        style_3_opt_2 = "小",
        style_3_opt_3 = "中",
        style_3_opt_4 = "大",
        style_3_desc = "仅影响玩家车辆；排气热效、交通车辆与帧率保护保持独立。",

        style_4 = "引擎风格",
        style_4_opt_1 = "自动",
        style_4_opt_2 = "巡航",
        style_4_opt_3 = "运动",
        style_4_desc = "调整引擎负载声浪混合风格，不改变车辆动力或齿比。",

        style_5 = "路人反应",
        style_5_desc = "路人可能会驻足围观、举手机拍摄、靠近、欢呼或表示不满。",

        style_6 = "噪音警告",
        style_6_desc = "连续制造高分贝声浪后，附近的警员可能会发出警告。",

        style_7 = "警告后一星通缉",
        style_7_desc = "仅限展示模式。需先收到警方提示警告并继续制造噪音才会触发。",

        style_8 = "轰油门互动",
        style_8_desc = "展示模式。在慢速车流旁轰油门并松开，附近车辆可能会轰油门回应（需开启引擎声浪）。",

        style_9 = "触发停放车辆警报",
        style_9_desc = "展示模式。在无人停放的车辆旁大声轰油门或回火可触发多辆车防盗警报。",

        style_10 = "氮气特效",
        style_10_desc = "需要车辆已安装氮气系统，音效与视觉分别遵循咕噜声与火焰开关。",

        style_11 = "室内声学反射",
        style_11_desc = "车库、隧道等封闭空间内的引擎混响反射，返回游戏后生效。",

        style_12 = "附加车辆自动匹配",
        style_12_desc = "仅匹配已知精确别名车型；未知附加车辆保留原版音效。",

        flamecontact_label = "连续喷火点燃行人",
        flamecontact_desc = "仅限展示模式。同一行人连续两次被大型火焰命中时才会被点燃，可能造成伤害并引来警察。",

        group_1 = "音量控制",
        group_2 = "引擎与换挡",
        group_3 = "回火与排气",
        group_4 = "火焰与热效",
        group_5 = "涡轮与机增",
        group_6 = "街头互动",
        group_7 = "兼容性与重置",
        section_fmt = "{1}  >",
        section_desc = "打开此分类下的 Redline 设置。",
        home_root = "<  Redline 套件",
        home_fmt = "<  Redline 套件  /  {1}",
        home_desc = "返回所有设置分类。",
        next_label = "下一项设置",
        next_fmt = "下一项设置  ({1}/{2})",
        next_desc = "当 VISE 菜单容量接近上限时循环切换各项设置。",

        compat_mode_1 = "自动",
        compat_mode_2 = "共享",
        compat_mode_3 = "完整",
        compat_sharing = " (共享中)",
        compat_fmt = "排气兼容模式 - {1}{2}",
        compat_desc = "自动模式会检测 KZIOX 与 Backfire.asi；共享模式暂挂排气与涡轮；完整模式按已保存设置运行。",

        lang_auto_fmt = "界面语言 - 自动 ({1})",
        lang_explicit_fmt = "界面语言 - {1}",
        lang_desc = "自动模式跟随 VISE 或游戏语言（默认回退英文）；点击可切换语言。",

        reset_label = "恢复默认设置",
        reset_desc = "重置全部设置。降档补油轰油与电车进气声默认关闭。",

        phone_app_title = "Redline 音频",
        phone_brand_left = "REDLINE",
        phone_brand_right = "音频",
        phone_home_title = "声浪控制",
        phone_confirm_title = "确认重置设置？",
        phone_confirm_line1 = "是否将全部声浪与特效设置",
        phone_confirm_line2 = "恢复为 Redline 初始默认值？",
        phone_cancel = "取消",
        phone_heading_1 = "音量混音",
        phone_heading_2 = "引擎与换挡",
        phone_heading_3 = "回火与排气",
        phone_heading_4 = "火焰与热效",
        phone_heading_5 = "强制进气",
        phone_heading_6 = "街头互动",
        phone_heading_7 = "偏好与重置",
        phone_name_master = "启用 Redline",
        phone_name_level = "主音量",
        phone_name_compat = "排气共享兼容",
        phone_name_lang = "界面语言",
        phone_lang_auto_fmt = "自动 ({1})",
        phone_name_flamecontact = "火焰引燃行人",
        phone_name_reset = "恢复默认设置",
        phone_name_option2 = "收油与偏时点火",
        phone_name_option5 = "降档补油",
        phone_name_option8 = "收油与换挡细节",
        phone_name_option10 = "涡轮起压",
        phone_name_option11 = "泄压阀声",
        phone_name_style7 = "警告后一星通缉",
        phone_name_style11 = "室内声学反射",
        phone_name_mix1 = "尾喉红热",
        phone_name_mix2 = "高温烟雾",
        phone_name_mix3 = "引擎与启动",
        phone_name_mix4 = "排气回火",
        phone_name_mix7 = "泄压与颤音",
        phone_hint_master = "关闭时仍会保留已保存的各项设置。",
        phone_hint_style1 = "展示模式可解锁街头互动事件。",
        phone_hint_option1 = "停稳后同时按住刹车、油门与手刹。",
        phone_hint_option18 = "需要开启电机声浪并驾驶电动车型。",
        phone_hint_mix1 = "需要开启排气火焰。",
        phone_hint_mix2 = "需要开启排气火焰。",
        phone_hint_style7 = "仅限展示模式，且需开启噪音警告。",
        phone_hint_style8 = "仅限展示模式。在慢速车流旁轰油触发。",
        phone_hint_style9 = "仅限展示模式。在停放车辆旁轰油触发。",
        phone_hint_style10 = "需要车辆已安装氮气加速系统。",
        phone_hint_flamecontact = "仅限展示模式。大型火焰可点燃路人。",
        phone_hint_compat = "共享模式会暂挂排气与涡轮效果。",
        phone_hint_lang = "自动模式跟随 VISE 或游戏界面语言。",
        phone_hint_reset = "将全部 Redline 设置与音量恢复默认。",
        phone_hint_off = "Redline 已关闭，修改仍会自动保存。",
        phone_hint_sharing = "当前正与其他模组共享排气与涡轮效果。",
        phone_hint_sections = "L1 / R1    上一分类 / 下一分类",
        phone_hint_home = "选择一个分类以调整详细设置。",
        phone_bar_kb = "方向键   调整     Enter   确认     Backspace   返回",
        phone_bar_pad = "十字键   调整      X / A   确认      O / B   返回",

        notice_backfire_held = "检测到 Backfire.asi，已暂挂 Redline 排气效果。",
        notice_backfire_full = "检测到 Backfire.asi，完整模式允许排气效果叠加。",
        notice_kziox_held = "检测到 KZIOX，已暂挂 Redline 排气与涡轮音效。",
        notice_kziox_full = "检测到 KZIOX，完整模式允许音效叠加。",
        install_suite_files = "套件文件",
        install_sep = "、",
        notice_install_fmt = "请检查 {1}，并安装最新的完整版 Redline 套件。",

        police_warning = "警方警告：请收油门并尽快驶离。",
    },
}

-- Game 1.0.2.1 `LOCALIZATION::GET_CURRENT_LANGUAGE` returns the RAGE 32-bit JOAAT hash
-- of the lowercase locale tag (e.g. `joaat("zh-hans") == 0xB45136C5`), or legacy 0..12 enum IDs.
local VARIANTS = {
    en = { "en", "en-us", "en-gb", "en-au", "en-ca", "en_us", "en_gb", "american", "english" },
    fr = { "fr", "fr-fr", "fr-ca", "fr_fr", "french" },
    de = { "de", "de-de", "de_de", "german" },
    it = { "it", "it-it", "it_it", "italian" },
    ["es-ES"] = { "es", "es-es", "es_es", "spanish" },
    ["es-MX"] = { "es-mx", "es_mx", "es-419", "es-la", "es-us", "es-ar", "es-cl", "es-co", "mexican" },
    ["pt-BR"] = { "pt", "pt-br", "pt_br", "portuguese", "brazilian" },
    ["pt-PT"] = { "pt-pt", "pt_pt" },
    pl = { "pl", "pl-pl", "pl_pl", "polish" },
    ru = { "ru", "ru-ru", "ru_ru", "russian" },
    ko = { "ko", "ko-kr", "ko_kr", "korean" },
    ja = { "ja", "ja-jp", "ja_jp", "japanese" },
    ["zh-CN"] = { "zh", "zh-cn", "zh_cn", "zh-sg", "zh-hans", "zh_hans", "zh-chs", "chs", "cn", "chinese", "chinesesimp" },
    ["zh-TW"] = { "zh-tw", "zh_tw", "zh-hk", "zh_hk", "zh-mo", "zh-hant", "zh_hant", "zh-cht", "cht", "tw", "hk", "chinesetrad" },
}

local LEGACY_IDS = {
    [0] = "en",
    [1] = "fr",
    [2] = "de",
    [3] = "it",
    [4] = "es-ES",
    [5] = "pt-BR",
    [6] = "pl",
    [7] = "ru",
    [8] = "ko",
    [9] = "zh-TW",
    [10] = "ja",
    [11] = "es-MX",
    [12] = "zh-CN",
}

local function joaat32(tag)
    local hash = 0
    for i = 1, #tag do
        hash = bit32.band(hash + string.byte(tag, i), 0xFFFFFFFF)
        hash = bit32.band(hash + bit32.lshift(hash, 10), 0xFFFFFFFF)
        hash = bit32.bxor(hash, bit32.rshift(hash, 6))
    end
    hash = bit32.band(hash + bit32.lshift(hash, 3), 0xFFFFFFFF)
    hash = bit32.bxor(hash, bit32.rshift(hash, 11))
    return bit32.band(hash + bit32.lshift(hash, 15), 0xFFFFFFFF)
end

local BY_HASH = {}
local ALIAS_MAP = {}
for canonical, aliases in VARIANTS do
    ALIAS_MAP[string.lower(canonical)] = canonical
    for _, alias in aliases do
        local lower = string.lower(alias)
        ALIAS_MAP[lower] = canonical
        BY_HASH[joaat32(lower)] = canonical
    end
end

local attemptedExternal = {}
local activeLocale = "en"

function I18n.register_locale(code, display_name, strings)
    if type(code) ~= "string" or code == "" or type(strings) ~= "table" then
        return false
    end
    I18n.LOCALES[code] = strings
    ALIAS_MAP[string.lower(code)] = code
    if type(display_name) == "string" and display_name ~= "" then
        I18n.LOCALE_NAMES[code] = display_name
    elseif not I18n.LOCALE_NAMES[code] then
        I18n.LOCALE_NAMES[code] = code
    end
    local listed = false
    for _, existing in I18n.ORDER do
        if existing == code then
            listed = true
            break
        end
    end
    if not listed then
        table.insert(I18n.ORDER, code)
    end
    return true
end

local loadOptionalModule = require

local function tryLoadExternal(code)
    if I18n.LOCALES[code] then
        return true
    end
    if attemptedExternal[code] then
        return false
    end
    attemptedExternal[code] = true
    local slug = string.gsub(string.lower(code), "-", "_")
    local candidates = { "redline_locales/" .. code, "redline_locales/" .. slug }
    for _, modName in candidates do
        local ok, ext = pcall(loadOptionalModule, modName)
        if ok and type(ext) == "table" then
            local strings = if type(ext.strings) == "table" then ext.strings else ext
            local name = if type(ext.name) == "string" then ext.name else code
            if I18n.register_locale(code, name, strings) then
                return true
            end
        end
    end
    return false
end

function I18n.normalize(tag)
    if type(tag) ~= "string" then
        return nil
    end
    local cleaned = string.match(tag, "^%s*(.-)%s*$")
    if not cleaned or cleaned == "" then
        return nil
    end
    local lower = string.gsub(string.lower(cleaned), "_", "-")
    if lower == "auto" then
        return "auto"
    end
    if ALIAS_MAP[lower] then
        return ALIAS_MAP[lower]
    end
    for code, _ in I18n.LOCALES do
        if string.lower(code) == lower then
            return code
        end
    end
    if string.sub(lower, 1, 3) == "en-" then
        return "en"
    end
    local lang, region = string.match(lower, "^(%a%a%a?)%-(%w+)$")
    if lang and region then
        if #region == 2 then
            return lang .. "-" .. string.upper(region)
        end
        return lang .. "-" .. region
    end
    if string.match(lower, "^%a%a%a?$") then
        return lower
    end
    return nil
end

local function resolveSupported(tag)
    local norm = I18n.normalize(tag)
    if not norm or norm == "auto" then
        return nil
    end
    if I18n.LOCALES[norm] or tryLoadExternal(norm) then
        return norm
    end
    return nil
end

function I18n.detect_game_locale()
    local native = if vise then vise.native else nil
    if not (native and type(native.available) == "function" and type(native.call) == "function") then
        return nil
    end
    local okAvail, ready = pcall(native.available)
    if not (okAvail and ready) then
        return nil
    end
    local okCall, raw = pcall(native.call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->u32")
    if not okCall or type(raw) ~= "number" or raw % 1 ~= 0 then
        return nil
    end
    local key = bit32.band(raw, 0xFFFFFFFF)
    return BY_HASH[key] or LEGACY_IDS[key]
end

function I18n.resolve(setting, host_lang, game_lang)
    return resolveSupported(setting)
        or resolveSupported(host_lang)
        or resolveSupported(game_lang)
        or "en"
end

function I18n.set_locale(code)
    activeLocale = resolveSupported(code) or "en"
    return activeLocale
end

function I18n.get_locale()
    return activeLocale
end

function I18n.format(template, ...)
    if type(template) ~= "string" then
        return ""
    end
    if select("#", ...) == 0 then
        return template
    end
    local args = { ... }
    return (string.gsub(template, "{([1-9])}", function(index)
        local val = args[tonumber(index)]
        return if val == nil then "" else tostring(val)
    end))
end

function I18n.t(key, ...)
    local catalog = I18n.LOCALES[activeLocale] or I18n.LOCALES.en
    local template = (catalog and catalog[key]) or I18n.LOCALES.en[key] or tostring(key)
    return I18n.format(template, ...)
end

return I18n
