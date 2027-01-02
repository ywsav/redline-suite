-- Redline Automotive Overhaul 1.1.4 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline Suite 1.1.4. Settings revision 12. Handset 5. Redline Audio and both VISE routes share settings. No global shortcuts.
local bus,db=vise.events,vise.storage
if not (bus and bus.on and bus.emit) then
    vise.log("[Redline] Event bus unavailable. Component defaults active.")
    return
end
local key="redline.suite.v1"
local rows={
    "Launch control pops", "Lift-off pops and anti-lag", "Exhaust flames", "Traffic pops",
    "Downshift rev-match blips", "Engine running sound", "Engine starts", "Lift and shift accents", "Electric motors",
    "Turbo whistle and spool", "Blow-off valve", "Supercharger whine", "Exhaust burble",
    "Turbo flutter", "Shift pops", "Rev limiter pops", "Big flames", "EV intake sound",
}
local order={1,2,15,16,13,3,17,4,5,6,7,8,9,18,10,11,14,12}
-- Preserve the original 17 settings and event layout, including on rollback.
local airKey="redline.evair.v1"
local defaults,off="11110"..string.rep("1",12).."0",string.rep("0",#rows)
local flags,master=defaults,true
local ok,saved=pcall(function() return db.get(key) end)
if ok and type(saved)=="string" and #saved==19 and saved:match("^R[01]+$") then
    master=saved:sub(2,2)=="1"
    flags=saved:sub(3).."0"
end
local readAir,savedAir=pcall(function() return db.get(airKey) end)
if readAir and savedAir=="1" then flags=flags:sub(1,17).."1" end
local saveAir=false
local send,save=true,false
local initialized,changed=false,false
local compatKey="redline.compat.v1"
local read,value=pcall(function() return db.get(compatKey) end)
local compat=(read and (value=="1" or value=="2")) and tonumber(value) or 0
local dirtyMode,detected,external=false,false,false
local modes={"Auto","Share","Full"}
local function sharing() return compat==1 or (compat==0 and (detected or external)) end
local function compatLabel()
    return "Exhaust compatibility - "..modes[compat+1]..(sharing() and " (sharing)" or "")
end
local function setMode(n)
    if n==compat then return end
    compat,dirtyMode,send,changed=n,true,true,true
end
local function notice(msg)
    vise.log("[Redline] "..msg)
    local ui=vise.gameui
    if ui and type(ui.notice)=="function" and type(ui.available)=="function" then
        local ok,ready=pcall(ui.available)
        if ok and ready then pcall(ui.notice,"toast","Redline",msg,nil,5) end
    end
end
bus.on("redline.backfire",function(found)
    if type(found)~="boolean" or external==found then return end
    external,send,changed=found,true,true
    if found then notice(sharing() and "Backfire.asi detected. Redline exhaust effects held." or "Backfire.asi detected. Full mode allows overlapping exhaust.") end
end)
local reported=false
bus.on("redline.install",function(result)
    if reported or type(result)~="string" or not result:match("^I[0-7]$") then return end
    reported=true
    local n=tonumber(result:sub(2))
    if n==0 then return end
    local missing={}
    if bit32.band(n,1)~=0 then table.insert(missing,"EngineToneAudio") end
    if bit32.band(n,2)~=0 then table.insert(missing,"OverrunAudio") end
    if bit32.band(n,4)~=0 then table.insert(missing,"suite files") end
    notice("Check "..table.concat(missing,", ")..". Install the latest full Redline download.")
end)
local elapsed,scan=0,1
local times={0,1,5}
local function inspect()
    local list=vise.perf.stats().scripts
    if type(list)~="table" then return nil end
    for _,row in list do
        if type(row)=="table" and type(row.name)=="string" then
            local path=row.name:lower():gsub("\\","/")
            local leaf=path:match("([^/]+)$") or ""
            if leaf=="kz_exhaust" or leaf=="kz_exhaust.luau" or leaf=="kz_exhaust.lua" then return true end
        end
    end
    return false
end
local function scanStartup(dt)
    elapsed+=math.max(0,dt or 0)
    if elapsed<times[scan] then return end
    scan+=1
    local valid,found=pcall(inspect)
    if valid and found~=nil and found~=detected then
        detected,send,changed=found,true,true
        if found then
            scan=#times+1
            notice(sharing() and "KZIOX detected. Redline exhaust and turbo effects held." or "KZIOX detected. Full mode allows overlapping effects.")
        end
    end
    if scan>#times and not detected then
        vise.log(valid and found~=nil and "[Redline] No kz_exhaust entry in startup script list." or "[Redline] Script list unavailable. Use Share for another exhaust mod.")
    end
end
local function refresh() send=true end
bus.on("redline.request",refresh)
bus.on("overrun.renderer",refresh)
-- Keep the original toggle protocol intact. Each gain is 0..10, with A = approved mix.
local mixKey,normal="redline.mix.v1","11AAAAAA"
local titles={"Exhaust heat glow","Hot exhaust smoke","Engine and starts","Player pops","Turbo spool","Supercharger","Blow-off and flutter","Downshift blips"}
local function valid(v) return type(v)=="string" and #v==8 and v:match("^[01][01][0-9A]+$") end
local loaded,preset=pcall(function() return db.get(mixKey) end)
local mix,saveMix=loaded and valid(preset) and preset or normal,false
-- Volume is independent of Enable Redline, top speed, heat and the component mix.
local levelKey="redline.level.v1"
local readLevel,savedLevel=pcall(function() return db.get(levelKey) end)
local level=readLevel and type(savedLevel)=="string" and savedLevel:match("^[0-9A]$") or "A"
local saveLevel,resetId=false,nil
local function levelLabel() return "Redline volume - "..(10*tonumber(level,16)).."%" end
local function setLevel(v)
    if type(v)~="string" or not v:match("^[0-9A]$") or level==v then return end
    level,saveLevel,send,changed=v,true,true,true
end
bus.on("redline.editlevel",setLevel)
bus.on("redline.resetvolume",function(id)
    if type(id)~="string" or #id~=16 or not id:match("^[0-9A-F]+$") then return end
    local ok,prior=pcall(function() return db.get("redline.lastVolumeReset") end)
    if ok and prior==id then pcall(bus.emit,"redline.boost","K"..id) return end
    level,saveLevel,resetId="A",true,id
    mix,saveMix,changed,send=mix:sub(1,2).."AAAAAA",true,true,true
end)
local function setMix(i,v)
    if mix:sub(i,i)==v then return end
    mix=mix:sub(1,i-1)..v..mix:sub(i+1)
    changed,send,saveMix=true,true,true
end
local function mixLabel(i)
    return titles[i].." volume - "..tostring(tonumber(mix:sub(i,i),16)*10).."%"
end
bus.on("redline.editmix",function(v)
    if type(v)~="string" or #v~=8 or not v:match("^[01.][01.][0-9A.]+$") then return end
    for i=1,8 do
        local code=v:sub(i,i)
        if code~="." then setMix(i,code) end
    end
end)
-- Versioned separately so older builds never misread style values as switches.
local styleRows={
    {"Drive mode",{"Street", "Quiet", "Race", "Show"},"Street keeps your mix. Quiet holds pops. Show unlocks optional events."},
    {"Flame color",{"Fitted", "Amber", "Blue", "Violet", "Red", "Green", "White"},"Player flames only. Nitrous keeps its blue tint."},
    {"Flame size",{"Normal", "Small", "Medium", "Large"},"Player only. Heat, traffic and frame protection stay independent."},
    {"Engine character",{"Auto", "Touring", "Sport"},"Changes the engine load blend. No changes to power or gear ratios."},
    {"Crowd reactions",{"Off", "On"},"Bystanders may watch, film, approach, cheer or disapprove."},
    {"Noise warnings",{"Off", "On"},"Nearby officers can warn you after repeated loud events."},
    {"One star after warning",{"Off", "On"},"Show only. Requires a visible warning and repeated noise."},
    {"Rev replies",{"Off", "On"},"Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio."},
    {"Parked alarms",{"Off", "On"},"Show mode. Loud revs or pops near empty parked cars can set off several alarms."},
    {"Nitrous effects",{"Off", "On"},"Requires fitted NOS. Follows burble and flame switches."},
    {"Room reflections",{"Off", "On"},"Engine reflections in covered spaces. Changes apply on resume."},
    {"Add-on matching",{"Off", "On"},"Only exact known aliases. Unknown vehicles keep original audio."},
    {"Pipe warm-up",{"Normal","Gradual","Slow"},"Heat gain at 100%, 75% or 50%. Cooling stays the same."},
}
local styleKey,standard="redline.style.v1","0000110001110"
local style,styleSave=standard,false
local function setStyle(edit,opening)
    if type(edit)~="string" or #edit~=#styleRows then return end
    local result=style
    for i,row in styleRows do
        local c=edit:sub(i,i)
        if c~="." or opening then
            if not c:match("^%d$") or not row[2][tonumber(c)+1] then return end
            result=result:sub(1,i-1)..c..result:sub(i+1)
        end
    end
    if result==style then return end
    style=result
    if not opening then styleSave,send,changed=true,true,true end
end
local loadedStyle,priorStyle=pcall(function()return db.get(styleKey)end)
if loadedStyle and type(priorStyle)=="string" and #priorStyle==12 then
    setStyle(priorStyle.."0",true)
end
do
    local ok,h=pcall(function()return db.get("redline.warmup.v1")end)
    if ok and (h=="1" or h=="2") then setStyle(style:sub(1,12)..h,true) end
end
local function styleLabel(i)
    local row=styleRows[i]
    return row[1].." - "..row[2][tonumber(style:sub(i,i))+1]
end
bus.on("redline.editstyle",function(edit)
    if type(edit)=="string" and #edit==12 then setStyle(edit..".",false) end
end)
local fireKey="redline.contact.v1"
local readFire,storedFire=pcall(function()return db.get(fireKey) end)
local contact,saveContact=readFire and storedFire=="1",false
local function publish(bits,reset)
    local effective=reset and standard or style
    local selected=effective:sub(1,1)
    if not reset and not master then effective="000000000000"
    elseif selected=="1" or (sharing() and not reset) then
        effective=effective:sub(1,4).."000000"..effective:sub(11)
        if selected=="1" then bits="0000".."0"..bits:sub(6,7).."0"..bits:sub(9,12).."00000"..bits:sub(18) end
    elseif selected~="3" then
        effective=effective:sub(1,6).."000"..effective:sub(10)
    elseif bits:sub(2,2)~="1" then
        effective=effective:sub(1,6).."0"..effective:sub(8)
    end
    if effective:sub(6,6)=="0" then effective=effective:sub(1,6).."0"..effective:sub(8) end
    bus.emit("redline.style",effective:sub(1,12))
    pcall(bus.emit,"redline.heat","H"..(reset and "0" or style:sub(13)))
    bus.emit("redline.contact",not reset and master and contact and not sharing() and selected=="3"
        and bits:sub(3,3)=="1" and bits:sub(17,17)=="1" and "1" or "0")
    local v=reset and normal or mix
    local scale=reset and "A" or level
    bus.emit("redline.level",scale)
    bus.emit("redline.boost","G"..scale)
    bus.emit("enginetone.motion","G"..scale..v:sub(3,3))
    bus.emit("redline.mix",v)
    bus.emit("redline.boost","V"..v:sub(5))
    bus.emit("redline.options",bits:sub(1,17))
    -- Only the optional EV air layer. The synth ramps it without restarting the motor.
    bus.emit("enginetone.motion",(bits:sub(9,9)=="1" and bits:sub(18,18)=="1") and "A1" or "A0")
    bus.emit("redline.boost","B"..bits:sub(10,14))
end
local function enabled(i)
    if i==0 then return master end
    return flags:sub(i,i)=="1"
end
local function change(i,on)
    if type(on)~="boolean" or on==enabled(i) then return end
    if i==0 then master=on else
        flags=flags:sub(1,i-1)..(on and "1" or "0")..flags:sub(i+1)
    end
    send=true
    if i==18 then saveAir=true else save=true end
end
local function restore()
    contact,saveContact=false,true
    setStyle(standard,false)
    setLevel("A")
    mix,saveMix,changed=normal,true,true
    setMode(0)
    flags,master,send,save,saveAir=defaults,true,true,true,true
end


local bridge,page
local failures,retry=0,0
local function snapshot()
    return "R"..(master and "1" or "0")..flags
end

-- Only edited fields cross from the native Pause page. Keep other mods' events
-- and any unrelated edits made through Extensions while paused intact.
bus.on("redline.edit",function(mask)
    if type(mask)~="string" then return end
    local mode=nil
    if (#mask==#rows+3 or #mask==#rows+2) and mask:match("^C[012]") then
        mode=tonumber(mask:sub(2,2))
        mask=mask:sub(3)
    end
    if #mask==18 then mask=mask.."." end -- previous panel, no EV field
    if #mask~=#rows+1 or not mask:match("^[01.]+$") then return end
    if mode then setMode(mode) end
    for i=0,#rows do
        local v=mask:sub(i+1,i+1)
        if v~="." then change(i,v=="1") end
    end
    changed,send=true,true
end)

-- The VISE library aggregates other add-ons and routes by unique menu id.
-- Only publish the visible Redline rows. VISE combines all scripts into
-- one bounded document. Keep all original callbacks and setting IDs.
local fitRows
    local groups={
        {"Audio levels","level","mix3","mix4","mix5","mix6","mix7","mix8"},
        {"Engine and shifts","option6","option7","option8","option5","style4","style11","option9","option18"},
        {"Pops and exhaust","option1","option2","option15","option16","option13","option4"},
        {"Flames and heat","option3","option17","mix1","mix2","style13","style2","style3","flamecontact","style10"},
        {"Turbo and supercharger","option10","option11","option14","option12"},
        {"Street reactions","style5","style8","style9","style6","style7"},
        {"Compatibility and reset","style12","compat","reset"},
    }
local function organize(p,shared)
    if type(p._items)~="table" or type(p._items_by_id)~="table" then return end
    local all=p._items_by_id
    local flat={"master","style1"}
    for _,g in groups do
        for j=2,#g do table.insert(flat,g[j]) end
    end
    -- Estimate shared JSON values once, leaving every other page intact.
    local room=1024-2
    for _,peer in shared do
        room-=5
        if peer~=p and type(peer._items)=="table" then
            for _,item in peer._items do room-=if item.kind=="toggle" then 6 else 5 end
        end
    end
    local sizes={#flat,8,4,2}
    local tier,offset=1,0
    local function render(delta)
        local width=sizes[tier]
        local pages=math.ceil(#flat/width)
        local index=(math.floor(offset/width)+delta)%pages
        offset=index*width
        local visible={}
        for j=offset+1,math.min(#flat,offset+width) do
            table.insert(visible,(assert(all[flat[j]])))
        end
        if pages>1 then
            if width>=4 then table.insert(visible,all.prev) end
            p:set_label("next","Next page  ("..(index+1).."/"..pages..")")
            table.insert(visible,all.next)
        end
        p._items=visible
    end
    p:add_action("prev","Previous page","",function() render(-1) end)
    p:add_action("next","Next page","",function() render(1) end)
    fitRows=function()
        if tier>=#sizes then return false end
        tier+=1
        if tier==2 then
            p.description=""
            for _,id in flat do all[id].description="" end
        end
        render(0)
        return true
    end
    render(0)
    while #p._items*6>room and fitRows() do end
end
local function syncPage()
    repeat
        if bridge:sync(true) then return true end
    until not fitRows or not fitRows()
    return false
end
-- Load once at script initialization. Mount the complete page on tick one.
local menuLib
if vise.menu and vise.menu.sync and vise.menu.poll_cmd then
    local ok,lib=pcall(require,"menu_bridge")
    if ok then menuLib=lib end
end
local function extensions()
    if not (vise.menu and vise.menu.sync and vise.menu.poll_cmd) then return false end
    local lib=menuLib or require("menu_bridge")
    local candidate=lib.new()
    if type(candidate._shared)~="table" then return false end
    local p=candidate:add_menu("ywsav.redline","Redline Suite","Engine, exhaust, rev matching and boost")
    p:add_toggle("master","Enable Redline","Keep individual choices when off.",master,function(v) change(0,v) end)
    for _,i in order do
        p:add_toggle("option"..i,rows[i],i==1 and "Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs." or i==18 and "Optional air sound under load. Requires Electric motors." or "",enabled(i),function(v) change(i,v) end)
    end
    p:add_action("level",levelLabel(),"Redline audio only. Lower by 10%, then wrap to 100%. Use VISE Plugins for left and right.",function()
        setLevel(string.format("%X",(tonumber(level,16)+10)%11))
    end)
    for i=1,8 do
        local id="mix"..i
        if i<=2 then
            p:add_toggle(id,titles[i],if i==1 then "Hot tips glow briefly after flames. Pops stay independent." else "Requires Exhaust flames. Pops stay independent.",mix:sub(i,i)=="1",function(v) setMix(i,v and "1" or "0") end)
        else
            p:add_action(id,mixLabel(i),"Select to lower by 10%. Wraps to 100% after mute. Use VISE Plugins for sliders.",function()
                setMix(i,string.format("%X",(tonumber(mix:sub(i,i),16)+10)%11))
            end)
        end
    end
    for i,row in styleRows do
        p:add_action("style"..i,styleLabel(i),row[3],function()
            local nextValue=(tonumber(style:sub(i,i))+1)%#row[2]
            setStyle(style:sub(1,i-1)..nextValue..style:sub(i+1),false)
        end)
    end
    p:add_toggle("flamecontact","Ignite pedestrians on repeated hits","Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police.",contact,function(v)
        if type(v)=="boolean" and contact~=v then contact,saveContact,send,changed=v,true,true,true end
    end)
    p:add_action("compat",compatLabel(),"Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices.",function()
        setMode((compat+1)%3)
    end)
    p:add_action("reset","Restore defaults","Reset settings. Downshift blips and EV intake default to off.",function()
        restore()
        p:set_toggle("master",true)
        for _,i in order do p:set_toggle("option"..i,enabled(i)) end
    end)
    organize(p,candidate._shared)
    bridge,page=candidate,p
    return syncPage()
end

-- Retry only our original bridge. A refused sync can be transient even
-- after startup. Never add another page or clear the shared menu list.
local function retryPage()
    failures=math.min(7,failures+1)
    retry=if failures<=3 then failures else math.min(60,10*2^(failures-4))
    if failures==1 then
        vise.log("[Redline] VISE Extensions busy. Retrying the existing page.")
    elseif failures==4 then
        vise.log("[Redline] Extensions still pending. Retrying slowly. Use Pause > VISE Plugins > Redline Suite.")
    end
end
local function mount()
    initialized=true
    local ok,result=pcall(extensions)
    if ok and result then
        vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite | rows="..#page._items)
    elseif bridge then
        retryPage()
    else
        vise.log("[Redline] Extensions unavailable. Keeping the pause link and saved choices.")
    end
end
local menuDelay,interactive=0,1
local function label(id,value)
    local item=page._items_by_id and page._items_by_id[id]
    if not item or item.label~=value then page:set_label(id,value) end
end
local function toggle(id,value)
    local item=page._items_by_id and page._items_by_id[id]
    if not item or item.value~=value then page:set_toggle(id,value) end
end
local function poll(dt,isPaused)
    -- The bridge retains its last command. Read it at most 30 times/sec while
    -- idle and on every tick for two seconds after an interaction.
    local elapsed=math.max(0,tonumber(dt) or 0)
    interactive-=elapsed
    if interactive<=0 and not isPaused and not changed and failures==0 and not send then
        menuDelay-=elapsed
        if menuDelay>.00001 then return end
        menuDelay=1/30
    else
        menuDelay=0
    end
    local cmd=bridge:poll()
    if cmd or changed then interactive=2 end
    if changed then
        for i=1,#styleRows do label("style"..i,styleLabel(i)) end
        label("compat",compatLabel())
        label("level",levelLabel())
        toggle("master",master)
        toggle("flamecontact",contact)
        for _,i in order do toggle("option"..i,enabled(i)) end
        for i=1,8 do
            if i<=2 then toggle("mix"..i,mix:sub(i,i)=="1")
            else label("mix"..i,mixLabel(i)) end
        end
        changed=false
    end
    if failures>0 or (cmd and cmd.menu_id==page.id) or bridge:is_dirty() then
        if not syncPage() then return false end
        if failures>0 then vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite | rows="..#page._items) end
        failures=0
    end
end

-- Read only. Let the game handle Escape and controller Start normally.
local suspended,previous,still,grace=false,nil,0,0
local unsupported={}
local function hit(fn,name)
    if not fn or unsupported[name] then return false end
    local ok,pressed=pcall(fn,name)
    if not ok then unsupported[name]=true end
    return ok and pressed==true
end
local function announce()
    pcall(bus.emit,"redline.boost",suspended and "H" or "R")
    pcall(bus.emit,"redline.pause",suspended)
end
local function pauseStep(dt)
    local input,native=vise.input,vise.native
    local elapsed=type(dt)=="number" and dt or 0
    local edge=input and (hit(input.pad_just_pressed,"START") or hit(input.just_pressed,"ESCAPE")
        or hit(input.pad_is_down,"START") or hit(input.is_down,"ESCAPE"))
    grace=edge and .18 or math.max(0,grace-math.max(0,elapsed))
    local halt=elapsed<=0 or grace>0
    if native and native.available() then
        local ok,value=pcall(native.call,"MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        if ok and type(value)=="number" and bit32.band(value,3)~=0 then halt=true end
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
        if not send then announce() end
    end
end
-- Private timing. Disjoint costs, at most one report per ten seconds.
local tm=vise.time and vise.time.clock
local began,lastReport,phoneStart,phoneEnd,panelEnd,paintMS,writeMS,stage=0,-math.huge,0,0,0,0,0,"idle"
local function reportTick()
    if not tm then return end
    local stop=tm()
    local ms=(stop-began)*1000
    if ms<2 or stop-lastReport<10 then return end
    lastReport=stop
    vise.log(string.format("[Redline] slow tick %.3f ms (%s) | guard %.3f phone %.3f draw %.3f VISE %.3f events %.3f save %.3f",
        ms,stage,(phoneStart-began)*1000,math.max(0,(phoneEnd-phoneStart)*1000-paintMS),
        paintMS,(panelEnd-phoneEnd)*1000,math.max(0,(stop-panelEnd)*1000-writeMS),writeMS))
end
-- Redline Audio | handset 5. No second settings store, audio tick, or key subscription.
local function makeHandset()
    local gui, native, input = vise.gameui, vise.native, vise.input
    local phone = gui and gui.phone
    if not (phone and native and input and gui.picture_rgba and phone.app_add and phone.app_remove
        and phone.app_poll and phone.overlay_set and phone.screen_state and input.pad_just_pressed
        and input.just_pressed and native.handle_valid and native.call) then return end

    -- Initialize before the first input tick. A missing toolkit must leave VISE available.
    local loadedAt=tm and tm()
    local available,draw=pcall(require,"ui_kit_draw")
    if not available or type(draw)~="table" or type(draw.begin_frame)~="function" then
        vise.log("[Redline] Phone drawing unavailable. Use VISE Plugins.")
        return
    end
    if loadedAt then vise.log(string.format("[Redline] Phone toolkit loaded at initialization in %.3f ms",(tm()-loadedAt)*1000)) end
    local tile, icon, surface
    local visible, armed, dirty, queuedClose = false,false,false,false
    local tries, idle, waiting, age = 0,0,0,0
    local pending, retryAfter = 0,1.5
    local section, index, confirm, held, repeatIn, keyboard = 0,1,false,nil,0,false
    local cursors = {}
    local menu = {"master","style1"}
    local pages = {[0]=menu}
    for i,g in groups do
        menu[i+2]="go"..i
        local list={}
        for j=2,#g do list[j-1]=g[j] end
        pages[i]=list
    end
    local headings = {"Audio mixer","Engine & shifts","Pops & exhaust","Flames & heat","Forced induction","Street reactions","Preferences"}
    local names = {
        master="Enable Redline", level="Master volume", compat="Exhaust sharing",
        flamecontact="Flame contact",reset="Restore defaults",option2="Lift-off & anti-lag",
        option5="Downshift blips",option8="Lift & shift accents",option10="Turbo spool",option11="Blow-off valve",
        style7="One-star escalation",style11="Room reflections",mix1="Heat glow",mix2="Hot smoke",
        mix3="Engine & startup",mix4="Exhaust pops",mix7="Blow-off & flutter",
    }
    local hints = {
        master="Your settings stay saved when off.",style1="Show unlocks street events.",
        option1="Hold brake, gas and handbrake.", option18="Requires an electric motor.",
        mix1="Requires exhaust flames.",mix2="Requires exhaust flames.",
        style7="Show only. Requires noise warnings.",style8="Show only. Rev near slow traffic.",
        style9="Show only. Rev near parked cars.",style10="Requires fitted nitrous.",
        flamecontact="Show only. Big flames can ignite NPCs.",
        compat="Share yields exhaust and turbo effects.",
        reset="Resets all Redline settings and levels.",
    }
    local function describe(id)
        local explicit=names[id]
        local i=tonumber(id:match("%d+$"))
        if id=="master" then return explicit,master end
        if id=="level" then return explicit,tonumber(level,16) end
        if id=="compat" then return explicit,modes[compat+1] end
        if id=="flamecontact" then return explicit,contact end
        if id=="reset" then return explicit,nil end
        if id:sub(1,2)=="go" then return headings[i],nil end
        if id:sub(1,3)=="mix" then
            local v=tonumber(mix:sub(i,i),16)
            if i<=2 then return explicit,v==1 end
            return explicit or titles[i],v
        end
        if id:sub(1,5)=="style" then
            local row=styleRows[i]
            local n=tonumber(style:sub(i,i))
            if row[2][1]=="Off" then return explicit or row[1],n==1 end
            return explicit or row[1],row[2][n+1]
        end
        return explicit or rows[i],enabled(i)
    end
    local function go(n)
        cursors[section]=index
        if n==0 and section>0 then cursors[0]=section+2 end
        section,index,confirm,dirty=n,cursors[n] or 1,false,true
    end
    local function adjust(step,accept)
        local id=pages[section][index]
        local i=tonumber(id:match("%d+$"))
        local _,v=describe(id)
        local on=if accept then not v else step>0
        if id:sub(1,2)=="go" then
            if accept or step>0 then go(i) end
            return
        elseif id=="reset" then
            if accept then confirm=true; dirty=true; index=1; armed=false end
            return
        elseif type(v)=="boolean" and on==v then return
        elseif id=="master" then change(0,on)
        elseif id=="compat" then setMode((compat+step)%#modes)
        elseif id=="flamecontact" then
            if contact~=on then contact,saveContact,changed,send=on,true,true,true end
        elseif type(v)=="number" then
            if accept or v+step<0 or v+step>10 then return end
            local hex=string.format("%X",math.clamp(v+step,0,10))
            if id=="level" then setLevel(hex) else setMix(i,hex) end
        elseif id:sub(1,3)=="mix" then setMix(i,on and "1" or "0")
        elseif id:sub(1,5)=="style" then
            local n=if type(v)=="boolean" then (on and 1 or 0)
                else (tonumber(style:sub(i,i))+step)%#styleRows[i][2]
            setStyle(string.rep(".",i-1)..n..string.rep(".",#styleRows-i),false)
        else change(i,on) end
        dirty,changed=true,true
    end

    -- The Split R is built once as a 96 px phone icon. The three bars identify Audio.
    local iconName="ywsav_redline_audio_icon"
    local function makeIcon()
        local b=buffer.create(96*96*4)
        -- Reuse three solid rows. Keep the rounded edges and logo pixels identical.
        local solid=buffer.create(96*4*3)
        for x=0,95 do
            buffer.writeu32(solid,x*4,0xFF191614)
            buffer.writeu32(solid,(x+96)*4,0xFFF6F6F6)
            buffer.writeu32(solid,(x+192)*4,0xFF4735FF)
        end
        local function span(y,x,last,c)
            local row=if c==0xFF191614 then 0 elseif c==0xFFF6F6F6 then 384 else 768
            buffer.copy(b,(y*96+x)*4,solid,row,(last-x+1)*4)
        end
        local red,white=0xFF4735FF,0xFFF6F6F6
        for y=0,95 do
            local dy=math.max(21-y,y-74,0)
            local x=math.floor(21-math.sqrt(441-dy*dy)+.5)
            span(y,x,95-x,0xFF191614)
        end
        for y=0,49 do
            local x=16+math.floor((49-y)*.16)
            local u=y-15
            if y<=30 then
                local last=math.floor(38+18*math.sqrt(math.max(0,1-u*u/225)))
                local first=0
                if y>=9 and y<=20 then first=math.floor(37+7*math.sqrt(1-u*u/36)) end
                span(14+y,x+first,x+last,white)
            else
                span(14+y,x,x+11,white)
                if y>=33 then local k=x+24+math.floor((y-33)*1.1);span(14+y,k,k+15,red) end
            end
        end
        for i,h in ipairs({6,13,9}) do
            for j=0,h-1 do span(80-j,27+i*10,32+i*10,red) end
        end
        return gui.picture_rgba(iconName,96,96,b)
    end

    -- 690 x 1206 render target, 618 x 1080 UI units. Leave room for rounded corners.
    local bg,ink,silver,red={18,19,23,1},{245,246,248,1},{217,221,228,1},{255,53,71,1}
    local mid,muted,stroke={33,36,42,1},{170,178,191,1},{65,70,80,1}
    local function text(label,x,y,size,c,align,width,bold)
        draw.text(label,x,y,{size=size,color=c,align=align or "left",max_width=width,bold=bold})
    end
    local function paint()
        local rect=draw.rect
        rect(0,0,618,1080,bg)
        draw.image({key=icon,name=iconName},36,63,64,64)
        text("REDLINE",112,76,32,ink,"left",216,true)
        text("AUDIO",579,82,24,muted,"right",164,true)
        local title=confirm and "Reset settings?" or headings[section] or "Sound controls"
        text(title,36,131,43,ink,"left",460,true)
        local list=pages[section]
        if section>0 and not confirm then
            text(section.." / "..#groups,578,151,23,muted,"right",96)
        end
        rect(38,202,542,2,stroke)
        rect(38+(math.max(1,section)-1)*77,200,section==0 and 110 or 77,6,red)
        if confirm then
            text("Restore all sound and effect settings",40,274,29,ink,"left",541)
            text("to their original Redline values?",40,318,29,ink,"left",541)
            list={"Cancel","Restore defaults"}
        end
        local stride=if confirm then 93 elseif section==1 then 95 elseif section==0 then 76 else 84
        for j,id in ipairs(list) do
            local y=(confirm and 437 or 222)+(j-1)*stride
            local focus=j==index
            local fg=focus and bg or ink
            local label,v
            if confirm then label=id else label,v=describe(id) end
            rect(32,y,554,stride-6,focus and silver or mid)
            if focus then rect(32,y,7,stride-6,red) end
            local ty=y+(type(v)=="number" and 9 or math.floor((stride-44)/2))
            text(label,56,ty,30,fg,"left",type(v)=="string" and 322 or 399,focus)
            if type(v)=="number" then
                text(tostring(v*10).."%",559,ty,29,fg,"right",108,true)
                rect(57,y+61,498,7,focus and muted or stroke)
                if v>0 then rect(57,y+61,49.8*v,7,red) end
                rect(55+49.8*v,y+55,6,19,fg)
            elseif type(v)=="boolean" then
                text(v and "On" or "Off",509,ty+2,26,focus and bg or (v and ink or muted),"right",64)
                rect(520,ty+9,42,18,v and red or (focus and muted or stroke))
                rect(v and 545 or 523,ty+12,14,12,ink)
            elseif type(v)=="string" then
                text(v,559,ty,29,fg,"right",168,true)
            elseif not confirm then
                text(">",559,ty,29,focus and bg or muted,"right",42,true)
            end
        end
        local hint=hints[list[index]]
        if not confirm then
            if not master and section~=0 then hint="Redline is off. Edits are still saved."
            elseif not hint and sharing() then hint="Sharing exhaust and turbo effects." end
            text(hint or (section>0 and "L1 / R1    Previous / next section" or "Choose a section to adjust settings."),309,918,23,muted,"center",546)
        end
        rect(38,964,542,2,stroke)
        text(keyboard and "Arrows   Adjust     Enter   Select     Backspace   Back" or "D-pad   Adjust      X / A   Select      O / B   Back",309,981,22,ink,"center",550,true)
    end


    local function call(name,signature,...)
        local ok,v=pcall(native.call,name,signature,...)
        if ok then return v end
    end
    local function target(e)
        return call("HUD::_GET_ENTITY_RENDER_TARGET_ID","h,i32->i32",e,0)
    end
    local function bind(e,t)
        return call("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY","h,i32,i32->i32",e,0,t)==1
    end
    local function release()
        local q=surface
        if not q then return true end
        if q.bound and native.handle_valid(q.entity) then
            local alive=call("ENTITY::DOES_ENTITY_EXIST","h->b",q.entity)
            if alive==nil then return false end
            if alive then
                local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",q.entity)
                if not model then return false end
                if model==q.model then
                    local current=target(q.entity)
                    if type(current)~="number" or current<=0 then return false end
                    -- A new app or incoming call can already own the handset.
                    if (current==q.id or current==q.original) and not bind(q.entity,q.original) then return false end
                end
            end
        end
        call("GRAPHICS::_DEALLOCATE_RENDER_TARGET","i32->",q.id)
        surface=nil
        return true
    end
    -- The native grid can still act on the same press that VISE reports to Audio.
    -- One tick at a time, only while this tile owns the phone.
    local phoneActions={
        0xDD833287,0x308588E6,0x22A3B800,0x156F7119, -- Cancel
        0xDC264018,0x43DBF61F,0x37933367,0xC7B5340A, -- Select
        0x911CB09E,0x0DC15ADD,0x6319DB71,0x4403F97F,0xB1DA5574,0x05CA7C52,
        0xAD7FCC5B,0x1AF81D9E,0xA65EBAB4,0x65F9EC5B,0x82A9B758,0xDEB34313,
        0x8CFFE0A1,0x78114AB3,0x877F1027,0x08BD758C, -- frontend navigation
        0xD2EE3B1E,0x82196002,0x3ABBE990,0xD25EFDCD,0xCB4E1798,0x47CD0F3B,
    }
    local settle=0
    local backHeld,leaving=false,false
    local function guardGrid()
        for _,hash in phoneActions do
            native.call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,hash,false)
        end
    end
    local function close()
        backHeld,leaving=false,false
        pending=0
        if visible then
            visible,armed,held,confirm=false,false,nil,false
            queuedClose=true
            settle=.15
        end
        if queuedClose then
            local good,st=pcall(phone.screen_state)
            if good and st and st.overlay_token~=tile then queuedClose=false
            else
                local ok,result=pcall(phone.overlay_set,tile,false)
                queuedClose=not ok or result==false
            end
        end
        return release() and not queuedClose
    end
    local function acquire()
        local ped=call("PLAYER::PLAYER_PED_ID","->h")
        if not ped or not native.handle_valid(ped) then return end
        local model=call("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED","h->u64",ped)
        if type(model)~="string" then return end
        for _,hand in ipairs({"ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND","ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND"}) do
            local e=call(hand,"h->h",ped)
            if e and native.handle_valid(e) and call("ENTITY::DOES_ENTITY_EXIST","h->b",e)
                and call("ENTITY::GET_ENTITY_MODEL","h->u64",e)==model then
                local original=target(e)
                if type(original)~="number" or original<=0 then return end
                local id=call("GRAPHICS::_ALLOCATE_RENDER_TARGET","i32,i32,i32,b->i32",690,1206,28,false)
                if type(id)~="number" or id<=0 or original==id then return end
                surface={entity=e,model=model,original=original,id=id,bound=false}
                return
            end
        end
    end
    local function present(dt,observed)
        if not surface then acquire() end
        local q=surface
        if not q then return false end
        age+=1
        if not dirty and age~=5 and age~=14 then return true end
        local prior=observed or target(q.entity)
        if prior~=q.id and prior~=q.original then close();return false end
        local default=call("HUD::GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID","->i32")
        if type(default)~="number" or default<0 then return false end
        draw.begin_frame(dt)
        if draw.backend()~="game" then draw.end_frame();return false end
        draw.set_screen(690,1206)
        local ok,err=pcall(native.call,"HUD::SET_TEXT_RENDER_ID","i32->",q.id)
        if ok then ok,err=pcall(paint) end
        local restored=pcall(native.call,"HUD::SET_TEXT_RENDER_ID","i32->",default)
        draw.end_frame()
        if not ok or not restored then error(err or "target restore failed") end
        if draw.count()==0 then return false end
        if (prior~=q.id or age==5) and not bind(q.entity,q.id) then return false end
        if not q.bound then vise.log("[Redline] Audio phone screen active") end
        q.bound,dirty=true,false
        return true
    end

    local function pressed(fn,key)
        if not fn then return false end
        local ok,v=pcall(fn,key)
        return ok and v==true
    end
    local function down(pad,key)
        return pressed(input.pad_is_down,pad) or pressed(input.is_down,key)
    end
    local function tap(pad,key)
        if pressed(input.pad_just_pressed,pad) then keyboard=false;return true end
        if pressed(input.just_pressed,key) then keyboard=true;return true end
        return false
    end
    local function axis(name)
        if not input.pad_axis then return 0 end
        local ok,n=pcall(input.pad_axis,name)
        return (ok and type(n)=="number") and n or 0
    end
    local function backStep()
        local pressedNow=tap("B","BACKSPACE") or down("B","BACKSPACE")
        if backHeld then
            if not pressedNow then
                backHeld=false
                if leaving then
                    close()
                    vise.log("[Redline] Audio Back released, returned control to phone")
                end
            end
            return true
        end
        if not pressedNow then return false end
        backHeld,held=true,nil
        if confirm then confirm=false;index=#pages[section];dirty=true
        elseif section~=0 then go(0)
        else leaving=true end
        return true
    end
    local function controls(dt)
        if not armed then
            if not down("A","ENTER") and not down("B","BACKSPACE") then armed=true end
            return
        end
        if tap("A","ENTER") then
            if confirm then
                if index==2 then restore();vise.log("[Redline] Phone defaults restored") end
                confirm=false;index=#pages[section];dirty=true;armed=false
            else adjust(1,true) end
            return
        end
        if not confirm then
            if tap("LB","Q") then go(section<=1 and #groups or section-1);return end
            if tap("RB","E") then go(section%#groups+1);return end
        end
        local x,y=axis("LX"),axis("LY")
        local dir
        if tap("DPAD_UP","UP") or down("DPAD_UP","UP") then dir="up"
        elseif tap("DPAD_DOWN","DOWN") or down("DPAD_DOWN","DOWN") then dir="down"
        elseif tap("DPAD_LEFT","LEFT") or down("DPAD_LEFT","LEFT") then dir="left"
        elseif tap("DPAD_RIGHT","RIGHT") or down("DPAD_RIGHT","RIGHT") then dir="right"
        elseif math.abs(y)>.62 and math.abs(y)>=math.abs(x) then dir=y>0 and "up" or "down";keyboard=false
        elseif math.abs(x)>.68 then dir=x<0 and "left" or "right";keyboard=false end
        if not dir then held=nil;return end
        if held==dir then
            repeatIn-=dt
            if repeatIn>0 then return end
            if dir=="left" or dir=="right" then
                if confirm or type(select(2,describe(pages[section][index])))~="number" then return end
            end
            repeatIn=.115
        else held,repeatIn=dir,.38 end
        if dir=="up" or dir=="down" then
            local size=confirm and 2 or #pages[section]
            index=(index-1+(dir=="up" and -1 or 1))%size+1
            dirty=true
        elseif not confirm then
            local from=section
            adjust(dir=="left" and -1 or 1,false)
            if from~=section then repeatIn=math.huge end
        end
    end
    local function step(dt,paused)
        dt=math.clamp(dt or 0,0,.1)
        if not visible then
            if (surface or queuedClose) and not close() then return end
            -- Discard only our own queued launches until a quiet handoff.
            -- Never block the native grid or other apps after releasing focus.
            if tile and settle>0 then
                if phone.app_poll(tile)==tile then settle=.15
                else settle=math.max(0,settle-dt) end
                idle=0
                return
            end
            idle+=dt
            if not tile then
                if tries>=7 or idle<retryAfter then return end
                idle=0
                tries+=1
                if tries>=5 then retryAfter=15 end
                if not icon then
                    stage="icon"
                    local value=makeIcon()
                    if type(value)=="number" or type(value)=="string" then icon=value end
                end
                if icon then
                    local id,why=phone.app_add("ywsav_redline_audio","Redline Audio",icon)
                    if type(id)=="number" and id>0 then
                        tile=id
                        vise.log("[Redline] Phone tile registered "..id)
                    elseif why=="already_registered" then
                        tries=7
                        vise.log("[Redline] Phone app already registered. Keeping the existing tile.")
                        return
                    end
                end
                if not tile and tries>=7 then vise.log("[Redline] No phone slot. VISE settings remain available.") end
                return
            end
            -- VISE can deliver the click while the home grid is still filling.
            -- Only wait for our own tile. Never select by slot or touch another app.
            if pending<=0 and idle<.075 then return end
            idle=0
            local selected=phone.app_poll(tile)==tile
            if pending<=0 and not selected then return end
            if paused or down("B","BACKSPACE") or tap("B","BACKSPACE") then pending=0;return end
            local st=phone.screen_state()
            if not st or not st.home_active or st.native_overlay_busy or (st.overlay_token or 0)~=0 then
                pending=0
                return
            end
            if pending>0 and (down("DPAD_UP","UP") or down("DPAD_DOWN","DOWN")
                or down("DPAD_LEFT","LEFT") or down("DPAD_RIGHT","RIGHT")
                or math.abs(axis("LX"))>.68 or math.abs(axis("LY"))>.62) then pending=0;return end
            if st.home_fill_active then
                pending=if pending>0 then math.max(0,pending-dt) else .75
                return
            end
            pending=0
            stage="open"
            if not phone.overlay_set(tile,true,"Redline Audio") then return end
            visible,armed,held,waiting,dirty,age,confirm,section,index=true,false,nil,0,true,0,false,0,1
            guardGrid()
            return
        end
        local st=phone.screen_state()
        if paused or not st or not st.home_active or st.overlay_token~=tile
            or (pressed(input.just_pressed,"F7") and pressed(input.is_down,"CTRL")) then close();return end
        local observed
        if surface and surface.bound then
            if not native.handle_valid(surface.entity) then close();return end
            -- Some third-party apps draw directly, without taking the VISE token.
            local current=target(surface.entity)
            observed=current
            if type(current)=="number" and current>0 and current~=surface.id and current~=surface.original then
                close()
                vise.log("[Redline] Audio yielded to another phone screen")
                return
            end
        end
        phone.app_poll(tile) -- consume queued self-clicks even on Back's release frame
        guardGrid()
        stage="active"
        local consumed=backStep()
        if not visible or leaving then return end
        if not consumed and surface and surface.bound then controls(dt) end
        -- The Extensions bridge may be absent and leave its own changed flag set.
        if send then dirty=true end
        local t=tm and tm()
        if dirty or not surface or age==4 or age==13 then stage=if age==0 then "first draw" else "repaint" end
        local shown=present(dt,observed)
        if t then paintMS=(tm()-t)*1000 end
        if shown then waiting=0 else
            waiting+=dt
            if waiting>1.5 then close();vise.log("[Redline] Handset unavailable. Use VISE Plugins.") end
        end
    end
    local function shutdown()
        close()
        if tile then pcall(phone.app_remove,tile);tile=nil end
    end
    return step,shutdown
end
local phoneTick,phoneUnload=makeHandset()

-- RedlineMenu owns a native VISE page only after the two-way handshake.
-- The existing setters remain the sole owners of validation and persistence.
local nativePage,waitFrames=false,0
local function snapshotMenu()
    return (master and "1" or "0")..flags..mix..level..style..compat..(contact and "1" or "0")
end
local function fromMenu(msg)
    if msg=="ready" and not initialized and waitFrames>0 then
        nativePage,initialized,send=true,true,true
        vise.log("[Redline] Native VISE Redline Suite ready | controls=44")
        return
    end
    if not nativePage or type(msg)~="string" or #msg~=3 or not msg:match("^%d%d[0-9A]$") then return end
    local id,v=tonumber(msg:sub(1,2)),msg:sub(3)
    local n=tonumber(v,16)
    if id<=18 then
        if n<=1 then change(id,n==1) end
    elseif id<=26 then
        if id>=21 or n<=1 then setMix(id-18,v) end
    elseif id==27 then setLevel(v)
    elseif id<=40 then
        local i=id-27
        setStyle(style:sub(1,i-1)..v..style:sub(i+1),false)
    elseif id==41 and n<=2 then setMode(n)
    elseif id==42 and n<=1 then
        contact,saveContact,send,changed=n==1,true,true,true
    elseif id==43 and n==1 then restore() end
end
local subscribed,token=pcall(bus.on,"redline.scroll.edit",fromMenu)
if subscribed and token~=false then waitFrames=12 end




vise.on_tick(function(dt)
    if tm then began=tm();stage="idle";paintMS,writeMS=0,0 end
    if scan<=#times then stage="startup";scanStartup(dt) end
    if master or suspended then pauseStep(dt) end
    if tm then phoneStart=tm() end
    if phoneTick then
        local ok,why=pcall(phoneTick,dt,suspended)
        if not ok then
            phoneTick=nil
            pcall(phoneUnload)
            vise.log("[Redline] Phone stopped. Use VISE Plugins. "..tostring(why))
        end
    end
    if tm then phoneEnd=tm() end
    if not initialized and waitFrames>0 then
        if waitFrames==12 or waitFrames==7 then pcall(bus.emit,"redline.scroll.state","P"..snapshotMenu()) end
        waitFrames-=1
        if waitFrames==0 and not initialized then
            pcall(bus.emit,"redline.scroll.state","U")
            stage="mount";mount()
        end
    elseif not initialized then stage="mount";mount()
    elseif bridge then
        if retry>0 then
            retry=math.max(0,retry-math.max(0,dt or 0))
        else
            local ok,result=pcall(poll,dt,suspended)
            if not ok or result==false then retryPage() end
        end
    end
    if tm then panelEnd=tm() end
    if not send then reportTick();return end
    send=false
    if nativePage then pcall(bus.emit,"redline.scroll.state","S"..snapshotMenu()) end
    announce()
    pcall(bus.emit,"redline.panel","C"..tostring(compat)..((detected or external) and "1" or "0"))
    pcall(bus.emit,"redline.panel","G"..level)
    pcall(bus.emit,"redline.panel","M"..mix)
    pcall(bus.emit,"redline.panel","D"..style:sub(1,12))
    pcall(bus.emit,"redline.panel",snapshot())
    local io=tm and tm()
    if saveContact then
        saveContact=false
        local value=contact and "1" or "0"
        local stored=pcall(function()assert(db.set(fireKey,value)~=false and db.get(fireKey)==value)end)
        vise.log("[Redline] Show flame contact "..value..(stored and " saved" or " session only"))
    end
    if styleSave then
        styleSave=false
        local success=pcall(function()
            local core,h=style:sub(1,12),style:sub(13)
            assert(db.set(styleKey,core)~=false and db.get(styleKey)==core)
            assert(db.set("redline.warmup.v1",h)~=false and db.get("redline.warmup.v1")==h)
        end)
        vise.log("[Redline] "..styleLabel(1).." "..style..(success and " saved" or " session only"))
    end
    local stored=true
    if saveLevel then
        saveLevel=false
        stored=pcall(function() assert(db.set(levelKey,level)~=false and db.get(levelKey)==level) end)
        vise.log("[Redline] "..levelLabel()..(stored and " saved" or " session only"))
    end
    if saveMix then
        saveMix=false
        local written=pcall(function() assert(db.set(mixKey,mix)~=false and db.get(mixKey)==mix) end)
        stored=stored and written
        vise.log("[Redline] Mixer "..mix..(written and " saved" or " session only"))
    end
    if resetId then
        local id=resetId
        resetId=nil
        local k="redline.lastVolumeReset"
        if stored and pcall(function() assert(db.set(k,id)~=false and db.get(k)==id) end) then
            pcall(bus.emit,"redline.boost","K"..id)
        else
            vise.log("[Redline] Audio reset could not be saved. Manager request remains pending.")
        end
    end
    if io then writeMS=(tm()-io)*1000 end
    local bits=master and flags or off
    if sharing() then bits="0000"..bits:sub(5,9).."00"..bits:sub(12,12).."00000"..bits:sub(18,18) end
    if not pcall(publish,bits) then
        vise.log("[Redline] Settings event failed")
        return
    end
    io=tm and tm()
    if dirtyMode then
        dirtyMode=false
        local selected=tostring(compat)
        local written=pcall(function() db.set(compatKey,selected) assert(db.get(compatKey)==selected) end)
        vise.log("[Redline] "..compatLabel()..(written and " saved" or " session only"))
    end
    if saveAir then
        saveAir=false
        local v=flags:sub(18,18)
        local written=pcall(function() db.set(airKey,v) assert(db.get(airKey)==v) end)
        vise.log("[Redline] EV intake "..(v=="1" and "ON" or "OFF")..(written and " saved" or " session only"))
    end
    if save then
        save=false
        local value=snapshot():sub(1,19)
        local written=pcall(function() db.set(key,value) assert(db.get(key)==value) end)
        vise.log(written and "[Redline] Saved "..value or "[Redline] Applied for this session only")
    end
    if io then writeMS+=(tm()-io)*1000 end
    reportTick()
end)
vise.on_unload(function(reason)
    pcall(bus.emit,"redline.scroll.state","U")
    if phoneUnload then pcall(phoneUnload) end
    pcall(bus.emit,"redline.panel","U")
    suspended=false
    announce()
    pcall(publish,defaults,true)
end)
vise.log("[Redline] Suite 1.1.4 ready (VISE menu r12 + handset 5)")
