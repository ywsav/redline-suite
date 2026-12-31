-- Redline Suite Live In-Car Native-Sprite Quick Menu (scripts/lib/redline_quick_ui.luau)
-- Renders a 5-tab GTA VI native-sprite ui_kit.page overlay while driving without
-- pausing engine audio. Shares a single settings owner with scripts/Redline.luau.

local QuickUI = {}
QuickUI.__index = QuickUI

local ROW_LABELS = {
    "Launch control pops",
    "Lift-off pops and anti-lag",
    "Exhaust flames",
    "Traffic pops",
    "Downshift rev-match blips",
    "Engine running sound",
    "Engine starts",
    "Lift and shift accents",
    "Electric motors",
    "Turbo whistle and spool",
    "Blow-off valve",
    "Supercharger whine",
    "Exhaust burble",
    "Turbo flutter",
    "Shift pops",
    "Rev limiter pops",
    "Big flames",
    "EV intake sound",
}

local ROW_DESCS = {
    [1] = "Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs.",
    [2] = "Triggers overrun pops and aggressive turbo anti-lag bangs when lifting off high-RPM throttle.",
    [3] = "Renders dynamic exhaust tailpipe flames synchronized with backfire events.",
    [4] = "Allows nearby tuned sports and supercar NPC traffic to produce occasional exhaust pops.",
    [5] = "Blips throttle RPM on downshifts for crisp rev-matched gear changes. Defaults to off.",
    [6] = "Synthesized multi-harmonic engine tone matched to vehicle class, RPM, and throttle load.",
    [7] = "Adds starter crank and ignition bark when firing up the engine.",
    [8] = "Adds mechanical intake, driveline, and throttle-close transients on gear changes and lift-off.",
    [9] = "Synthesized inverter and traction motor whine for electric and hybrid vehicles.",
    [10] = "Enables dynamic turbocharger boost building and turbine whistle on turbocharged vehicles.",
    [11] = "Releases pressurized intake air with a crisp blow-off hiss when closing throttle after boost.",
    [12] = "Enables RPM-locked supercharger gear whine on supercharged muscle and performance cars.",
    [13] = "Adds low-frequency overrun exhaust burble when coasting off throttle.",
    [14] = "Adds compressor surge flutter on partial-boost lift-off and high-pressure setups.",
    [15] = "Fires crisp exhaust ignition pops during full-throttle upshifts.",
    [16] = "Adds rapid exhaust crackles when bouncing off the engine rev limiter.",
    [17] = "Allows larger multi-frame flame plumes on heavy anti-lag, high-load shifts, and launch bursts.",
    [18] = "Optional air sound under load. Requires Electric motors.",
}

local MIX_LABELS = {
    "Exhaust heat glow",
    "Hot exhaust smoke",
    "Engine and starts",
    "Player pops",
    "Turbo spool",
    "Supercharger",
    "Blow-off and flutter",
    "Downshift blips",
}

local MIX_DESCS = {
    "Requires Exhaust flames. Pops stay independent.",
    "Emits subtle heat vapor from hot tailpipes after sustained bursts. Requires Exhaust flames.",
    "Adjusts volume for synthesized engine running tone, startups, and shift accents.",
    "Adjusts volume for your vehicle's exhaust pops, bangs, and overrun burble.",
    "Adjusts volume for turbocharger turbine whistle and boost spooling.",
    "Adjusts volume for belt-driven supercharger whine under throttle.",
    "Adjusts volume for blow-off valve release and compressor surge flutter on throttle lift.",
    "Adjusts volume for automatic throttle rev-match blips during downshifts.",
}

local STYLE_ROWS = {
    { "Drive mode", { "Street", "Quiet", "Race", "Show" }, "Street keeps your mix. Quiet holds pops. Show unlocks optional events." },
    { "Flame color", { "Fitted", "Amber", "Blue", "Violet", "Red", "Green", "White" }, "Player flames only. Nitrous keeps its blue tint." },
    { "Flame size", { "Normal", "Small", "Medium", "Large" }, "Player only. Heat, traffic and frame protection stay independent." },
    { "Engine character", { "Auto", "Touring", "Sport" }, "Changes the engine load blend. No changes to power or gear ratios." },
    { "Crowd reactions", { "Off", "On" }, "Bystanders may watch, film, approach, cheer or disapprove." },
    { "Noise warnings", { "Off", "On" }, "Nearby officers can warn you after repeated loud events." },
    { "One star after warning", { "Off", "On" }, "Show only. Requires a visible warning and repeated noise." },
    { "Rev replies", { "Off", "On" }, "Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio." },
    { "Parked alarms", { "Off", "On" }, "Show mode. Loud revs or pops near empty parked cars can set off several alarms." },
    { "Nitrous effects", { "Off", "On" }, "Requires fitted NOS. Follows burble and flame switches." },
    { "Room reflections", { "Off", "On" }, "Engine reflections in covered spaces. Changes apply on resume." },
    { "Add-on matching", { "Off", "On" }, "Only exact known aliases. Unknown vehicles keep original audio." },
}

local COMPAT_OPTIONS = { "Auto", "Share", "Full" }

local function loadUiKit()
    local ok, kit = pcall(require, "ui_kit")
    if ok
        and type(kit) == "table"
        and type(kit.page) == "function"
        and type(kit.tick) == "function"
        and type(kit.is_open) == "function"
        and type(kit.close_all) == "function"
        and type(kit.toggle) == "function"
        and type(kit.slider) == "function"
        and type(kit.choice) == "function"
        and type(kit.action) == "function"
    then
        return kit
    end
    return nil
end

function QuickUI.new(host)
    if type(host) ~= "table" then
        return nil
    end
    local UI = loadUiKit()
    if UI == nil then
        return nil
    end

    local self = setmetatable({}, QuickUI)
    self._ui = UI
    self._host = host
    self._rows = {}
    self._dirty = true
    self._tail = 0

    local function headerRow(id, label)
        return { kind = "header", id = id, label = label }
    end

    local function optToggle(id, idx)
        local desc = ROW_DESCS[idx]
        return UI.toggle(ROW_LABELS[idx], host.getOption(idx), function(v)
            host.setOption(idx, v)
            self:sync()
        end, { id = id, detail = if desc then { body = desc } else nil })
    end

    local function styleToggle(id, idx)
        local row = STYLE_ROWS[idx]
        return UI.toggle(row[1], host.getStyle(idx) ~= 0, function(v)
            host.setStyle(idx, if v then 1 else 0)
            self:sync()
        end, { id = id, detail = { body = row[3] } })
    end

    local function styleChoice(id, idx)
        local row = STYLE_ROWS[idx]
        local opts = row[2]
        local count = #opts
        return UI.choice(row[1], opts, math.clamp(host.getStyle(idx) + 1, 1, count), function(_text, optIdx)
            host.setStyle(idx, math.clamp(optIdx - 1, 0, count - 1))
            self:sync()
        end, { id = id, detail = { body = row[3] } })
    end

    local function mixToggle(id, idx)
        return UI.toggle(MIX_LABELS[idx], host.getMixBool(idx), function(v)
            host.setMixBool(idx, v)
            self:sync()
        end, { id = id, detail = { body = MIX_DESCS[idx] } })
    end

    local function mixSlider(id, idx)
        return UI.slider(MIX_LABELS[idx], {
            id = id,
            min = 0,
            max = 100,
            step = 10,
            value = math.clamp(host.getMixPercent(idx), 0, 100),
            format = "%d%%",
            detail = { body = MIX_DESCS[idx] },
        }, function(v)
            host.setMixPercent(idx, v)
            self:sync()
        end)
    end

    -- Tab 1: Overview & Volume (9 controls)
    local tab1Rows = {
        headerRow("hdr_suite", "Suite"),
        UI.toggle("Enable Redline", host.getMaster(), function(v)
            host.setMaster(v)
            self:sync()
        end, { id = "master", detail = { body = "Keep individual choices when off." } }),
        styleChoice("style1", 1),
        headerRow("hdr_levels", "Audio levels"),
        UI.slider("Redline volume", {
            id = "level",
            min = 0,
            max = 100,
            step = 10,
            value = math.clamp(host.getLevelPercent(), 0, 100),
            format = "%d%%",
            detail = { body = "Master volume for all Redline synthesized engine, exhaust, and boost audio (0% to 100%)." },
        }, function(v)
            host.setLevelPercent(v)
            self:sync()
        end),
        mixSlider("mix3", 3),
        mixSlider("mix4", 4),
        mixSlider("mix5", 5),
        mixSlider("mix6", 6),
        mixSlider("mix7", 7),
        mixSlider("mix8", 8),
    }

    -- Tab 2: Engine & Shifts (8 controls)
    local tab2Rows = {
        optToggle("option6", 6),
        optToggle("option7", 7),
        optToggle("option8", 8),
        optToggle("option5", 5),
        styleChoice("style4", 4),
        styleToggle("style11", 11),
        optToggle("option9", 9),
        UI.toggle(ROW_LABELS[18], host.getOption(18), function(v)
            host.setOption(18, v)
            self:sync()
        end, { id = "option18", disabled = not host.getOption(9), detail = { body = ROW_DESCS[18] } }),
    }

    -- Tab 3: Exhaust & Flames (14 controls)
    local tab3Rows = {
        headerRow("hdr_pops", "Pops and exhaust"),
        optToggle("option1", 1),
        optToggle("option2", 2),
        optToggle("option15", 15),
        optToggle("option16", 16),
        optToggle("option13", 13),
        optToggle("option4", 4),
        headerRow("hdr_flames", "Flames and heat"),
        optToggle("option3", 3),
        optToggle("option17", 17),
        mixToggle("mix1", 1),
        mixToggle("mix2", 2),
        styleChoice("style2", 2),
        styleChoice("style3", 3),
        UI.toggle("Ignite pedestrians on repeated hits", host.getContact(), function(v)
            host.setContact(v)
            self:sync()
        end, {
            id = "flamecontact",
            detail = { body = "Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police." },
        }),
        styleToggle("style10", 10),
    }

    -- Tab 4: Boost & Street (9 controls)
    local tab4Rows = {
        headerRow("hdr_boost", "Turbo and supercharger"),
        optToggle("option10", 10),
        optToggle("option11", 11),
        optToggle("option14", 14),
        optToggle("option12", 12),
        headerRow("hdr_street", "Street reactions"),
        styleToggle("style5", 5),
        styleToggle("style8", 8),
        styleToggle("style9", 9),
        styleToggle("style6", 6),
        styleToggle("style7", 7),
    }

    -- Tab 5: System (3 controls)
    local tab5Rows = {
        styleToggle("style12", 12),
        UI.choice("Exhaust compatibility", COMPAT_OPTIONS, math.clamp(host.getCompat() + 1, 1, 3), function(_text, idx)
            host.setCompat(math.clamp(idx - 1, 0, 2))
            self:sync()
        end, {
            id = "compat",
            detail = { body = "Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices." },
        }),
        UI.action("Restore defaults", function()
            host.restore()
            self:sync()
        end, {
            id = "reset",
            detail = { body = "Reset settings. Downshift blips and EV intake default to off." },
        }),
    }

    self._page = UI.page({
        title = "Redline Suite",
        backdrop = true,
        hints = {
            { "tab_left", "Switch Tab" },
            { "left", "Adjust" },
            { "accept", "Select" },
        },
        tabs = {
            { name = "Overview & Volume", rows = tab1Rows },
            { name = "Engine & Shifts", rows = tab2Rows },
            { name = "Exhaust & Flames", rows = tab3Rows },
            { name = "Boost & Street", rows = tab4Rows },
            { name = "System", rows = tab5Rows },
        },
        on_open = function()
            self:sync()
        end,
        on_close = function()
            self._tail = math.max(self._tail, 0.5)
        end,
    })

    -- UI.page clones row specs into live list rows; index live rows by id so
    -- sync() updates what ui_kit actually renders.
    for _, tab in ipairs(self._page.tabs or {}) do
        local list = tab.list
        if list ~= nil and type(list.rows) == "table" then
            for _, r in ipairs(list.rows) do
                if type(r) == "table" and type(r.id) == "string" then
                    self._rows[r.id] = r
                end
            end
        end
    end

    self:sync()
    return self
end

function QuickUI:sync()
    local R = self._rows
    local host = self._host

    if R.master then R.master.value = host.getMaster() == true end
    if R.level then R.level.value = math.clamp(host.getLevelPercent(), 0, 100) end
    for i = 1, 2 do
        local r = R["mix" .. i]
        if r then r.value = host.getMixBool(i) == true end
    end
    for i = 3, 8 do
        local r = R["mix" .. i]
        if r then r.value = math.clamp(host.getMixPercent(i), 0, 100) end
    end
    for i = 1, 18 do
        local r = R["option" .. i]
        if r then r.value = host.getOption(i) == true end
    end
    if R.option18 then
        R.option18.disabled = not (host.getOption(9) == true)
    end
    for i = 1, 12 do
        local r = R["style" .. i]
        if r then
            if r.kind == "choice" then
                r.index = math.clamp(host.getStyle(i) + 1, 1, math.max(1, #(r.options or {})))
            else
                r.value = host.getStyle(i) ~= 0
            end
        end
    end
    if R.flamecontact then R.flamecontact.value = host.getContact() == true end
    if R.compat then
        R.compat.label = "Exhaust compatibility" .. (if host.isSharing() then " (sharing)" else "")
        R.compat.index = math.clamp(host.getCompat() + 1, 1, 3)
    end

    self._dirty = false
end

function QuickUI:mark_dirty()
    self._dirty = true
end

function QuickUI:is_open()
    return self._ui.is_open(self._page) == true
end

function QuickUI:open()
    if not self:is_open() then
        self:sync()
        self._page:open()
    end
end

function QuickUI:close()
    if self:is_open() then
        self._page:close()
        self._tail = math.max(self._tail, 0.5)
    end
end

function QuickUI:toggle(isPaused)
    if self:is_open() then
        self:close()
    elseif not isPaused then
        self:open()
    end
end

function QuickUI:tick(dt, isPaused)
    local open = self:is_open()
    if isPaused and open then
        self:close()
        open = false
    end
    if open then
        if self._dirty then
            self:sync()
        end
        self._tail = 0.5
        self._ui.tick(dt)
    elseif self._tail > 0 then
        self._tail = math.max(0, self._tail - math.max(0, tonumber(dt) or (1 / 30)))
        self._ui.tick(dt)
    end
end

function QuickUI:destroy()
    if self:is_open() then
        self._page:close()
    end
    if type(self._ui.close_all) == "function" and type(self._ui.busy) == "function" and self._ui.busy() then
        self._ui.close_all()
    end
    self._tail = 0
end

return QuickUI
