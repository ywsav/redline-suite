-- Redline Automotive Overhaul 1.0.0 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline Suite 1.0.0 | VISE menu only. No extra driving inputs.
local ui, bus, db = vise.ui, vise.events, vise.storage
if not (ui and ui.on_menu and bus and bus.on and bus.emit) then
    vise.log("[Redline] VISE menu or events unavailable. Component defaults active.")
    return
end
local key = "redline.suite.v1"
local rows = {
    "Launch control pops", "Lift-off pops and anti-lag", "Exhaust flames", "Traffic pops",
    "Downshift rev-match blips", "Engine running sound", "Engine starts", "Lift and shift accents", "Electric motors",
    "Turbo whistle and spool", "Blow-off valve", "Supercharger whine", "Exhaust burble",
    "Turbo flutter", "Shift pops", "Rev limiter pops", "Big flames",
}
local groups = {[1]="Exhaust", [5]="Drivetrain", [10]="Forced induction"}
local order={1,2,15,16,13,3,17,4,5,6,7,8,9,10,11,14,12}
local defaults = string.rep("1",#rows)
local flags,master = defaults,true
local ok,saved=pcall(function() return db.get(key) end)
if ok and type(saved)=="string" and #saved==#rows+2 and saved:match("^R[01]+$") then
    master=saved:sub(2,2)=="1"
    flags=saved:sub(3)
end
local send,save,status = true,false,"Changes apply automatically"
local function refresh() send=true end
bus.on("redline.request",refresh)
bus.on("overrun.renderer",refresh)
local function publish(bits)
    bus.emit("redline.options",bits)
    bus.emit("redline.boost","B"..bits:sub(10,14))
end
-- Latch once per transition, even when the host stops advancing game time.
local suspended,previous,still,grace=false,nil,0,0
local unsupported={}
local function hit(fn,name)
    if not fn or unsupported[name] then return false end
    local ok,pressed=pcall(fn,name)
    if not ok then unsupported[name]=true end
    return ok and pressed==true
end
local function pauseStep(dt)
    local input=vise.input
    local native=vise.native
    local elapsed=type(dt)=="number" and dt or 0
    local edge=input and (hit(input.pad_just_pressed,"START") or hit(input.just_pressed,"ESCAPE") or hit(input.just_pressed,"ESC"))
    grace=edge and .12 or math.max(0,grace-math.max(0,elapsed))
    local halt=elapsed<=0 or grace>0
    if native and native.available() then
        local ok,flags=pcall(native.call,"MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        if ok and type(flags)=="number" and bit32.band(flags,3)~=0 then halt=true end
        local valid,stamp=pcall(native.call,"0x582C0998B0981713","->i32")
        if valid and type(stamp)=="number" and stamp~=0 and stamp==previous then
            still+=math.max(0,elapsed)
            halt=halt or still>=.08
        else
            previous,still=stamp,0
        end
    end
    if halt~=suspended then
        suspended=halt
        if halt then pcall(bus.emit,"redline.boost","P") end
        pcall(bus.emit,"redline.pause",halt)
    end
end
vise.on_tick(function(dt)
    if master then pauseStep(dt) end
    if not send then return end
    if suspended then pcall(bus.emit,"redline.pause",true) end
    send=false
    local bits=master and flags or string.rep("0",#rows)
    if not pcall(publish,bits) then
        status="Could not apply settings"
        vise.log("[Redline] Settings event failed")
        return
    end
    if save then
        save=false
        local value="R"..(master and "1" or "0")..flags
        local written=pcall(function()
            db.set(key,value)
            assert(db.get(key)==value)
        end)
        status=written and "Saved" or "Applied for this session only"
        vise.log("[Redline] "..status.." "..value)
    end
end)
vise.on_unload(function() pcall(bus.emit,"redline.pause",false) pcall(publish,defaults) end)
local function changed()
    send,save,status=true,true,"Applying..."
end
local function body()
    local enabled=ui.checkbox("Enable Redline",master)
    if type(enabled)=="boolean" and enabled~=master then master=enabled changed() end
    if master then
        for _,i in order do
            local label=rows[i]
            if groups[i] then ui.separator() ui.text(groups[i]) end
            local old=flags:sub(i,i)=="1"
            local value=ui.checkbox(label,old)
            if type(value)=="boolean" and value~=old then
                flags=flags:sub(1,i-1)..(value and "1" or "0")..flags:sub(i+1)
                changed()
            end
        end
    else
        ui.text("Off. Your choices are kept.")
    end
    ui.separator()
    if ui.button("Restore defaults") then flags,master=defaults,true changed() end
    ui.text(status)
end
local size={w=355,h=685}
vise.ui.on_menu(function() ui.window("Redline",body,size) end)
vise.log("[Redline] Suite 1.0.0 ready - Insert > Redline (pause guard 2)")

