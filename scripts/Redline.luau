-- Redline Automotive Overhaul 1.1.2 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline Suite 1.1.2. Settings revision 9. Handset 5. Redline Audio and both VISE routes share settings. No global shortcuts.
local bus,db=vise.events,vise.storage
if not (bus and bus.on and bus.emit) then
    vise.log("[Redline] Event bus unavailable. Component defaults active.")
    return
end
local okI18n,i18n=pcall(require,"redline_i18n")
if not (okI18n and type(i18n)=="table" and type(i18n.t)=="function") then
    local fallback={
        menu_title="Redline Suite",menu_desc="Engine, exhaust, rev matching and boost",toast_title="Redline",
        master_label="Enable Redline",master_desc="Keep individual choices when off.",
        row_1="Launch control pops",row_2="Lift-off pops and anti-lag",row_3="Exhaust flames",row_4="Traffic pops",
        row_5="Downshift rev-match blips",row_6="Engine running sound",row_7="Engine starts",row_8="Lift and shift accents",row_9="Electric motors",
        row_10="Turbo whistle and spool",row_11="Blow-off valve",row_12="Supercharger whine",row_13="Exhaust burble",
        row_14="Turbo flutter",row_15="Shift pops",row_16="Rev limiter pops",row_17="Big flames",row_18="EV intake sound",
        row_1_desc="Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs.",
        row_18_desc="Optional air sound under load. Requires Electric motors.",
        level_fmt="Redline volume - {1}%",level_desc="Redline audio only. Lower by 10%, then wrap to 100%. Use VISE Plugins for left and right.",
        mix_1="Exhaust heat glow",mix_2="Hot exhaust smoke",mix_3="Engine and starts",mix_4="Player pops",
        mix_5="Turbo spool",mix_6="Supercharger",mix_7="Blow-off and flutter",mix_8="Downshift blips",
        mix_heat_desc="Requires Exhaust flames. Pops stay independent.",mix_vol_fmt="{1} volume - {2}%",
        mix_vol_desc="Select to lower by 10%. Wraps to 100% after mute. Use VISE Plugins for sliders.",
        style_fmt="{1} - {2}",opt_off="Off",opt_on="On",
        style_1="Drive mode",style_1_opt_1="Street",style_1_opt_2="Quiet",style_1_opt_3="Race",style_1_opt_4="Show",
        style_1_desc="Street keeps your mix. Quiet holds pops. Show unlocks optional events.",
        style_2="Flame color",style_2_opt_1="Fitted",style_2_opt_2="Amber",style_2_opt_3="Blue",style_2_opt_4="Violet",style_2_opt_5="Red",style_2_opt_6="Green",style_2_opt_7="White",
        style_2_desc="Player flames only. Nitrous keeps its blue tint.",
        style_3="Flame size",style_3_opt_1="Normal",style_3_opt_2="Small",style_3_opt_3="Medium",style_3_opt_4="Large",
        style_3_desc="Player only. Heat, traffic and frame protection stay independent.",
        style_4="Engine character",style_4_opt_1="Auto",style_4_opt_2="Touring",style_4_opt_3="Sport",
        style_4_desc="Changes the engine load blend. No changes to power or gear ratios.",
        style_5="Crowd reactions",style_5_desc="Bystanders may watch, film, approach, cheer or disapprove.",
        style_6="Noise warnings",style_6_desc="Nearby officers can warn you after repeated loud events.",
        style_7="One star after warning",style_7_desc="Show only. Requires a visible warning and repeated noise.",
        style_8="Rev replies",style_8_desc="Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio.",
        style_9="Parked alarms",style_9_desc="Show mode. Loud revs or pops near empty parked cars can set off several alarms.",
        style_10="Nitrous effects",style_10_desc="Requires fitted NOS. Follows burble and flame switches.",
        style_11="Room reflections",style_11_desc="Engine reflections in covered spaces. Changes apply on resume.",
        style_12="Add-on matching",style_12_desc="Only exact known aliases. Unknown vehicles keep original audio.",
        flamecontact_label="Ignite pedestrians on repeated hits",
        flamecontact_desc="Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police.",
        group_1="Audio levels",group_2="Engine and shifts",group_3="Pops and exhaust",group_4="Flames and heat",
        group_5="Turbo and supercharger",group_6="Street reactions",group_7="Compatibility and reset",
        section_fmt="{1}  >",section_desc="Open Redline settings.",
        home_root="<  Redline Suite",home_fmt="<  Redline Suite  /  {1}",home_desc="Return to all sections.",
        next_label="Next setting",next_fmt="Next setting  ({1}/{2})",next_desc="Cycle through settings when VISE is nearly full.",
        compat_mode_1="Auto",compat_mode_2="Share",compat_mode_3="Full",compat_sharing=" (sharing)",
        compat_fmt="Exhaust compatibility - {1}{2}",
        compat_desc="Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices.",
        lang_auto_fmt="Language - Auto ({1})",lang_explicit_fmt="Language - {1}",
        lang_desc="Auto follows VISE or game language (defaults to English). Select to switch.",
        reset_label="Restore defaults",reset_desc="Reset settings. Downshift blips and EV intake default to off.",
        phone_app_title="Redline Audio",phone_brand_left="REDLINE",phone_brand_right="AUDIO",
        phone_home_title="Sound controls",phone_confirm_title="Reset settings?",
        phone_confirm_line1="Restore all sound and effect settings",
        phone_confirm_line2="to their original Redline values?",
        phone_cancel="Cancel",
        phone_heading_1="Audio mixer",phone_heading_2="Engine & shifts",phone_heading_3="Pops & exhaust",
        phone_heading_4="Flames & heat",phone_heading_5="Forced induction",phone_heading_6="Street reactions",
        phone_heading_7="Preferences",
        phone_name_master="Enable Redline",phone_name_level="Master volume",phone_name_compat="Exhaust sharing",
        phone_name_lang="Language",phone_lang_auto_fmt="Auto ({1})",phone_name_flamecontact="Flame contact",
        phone_name_reset="Restore defaults",phone_name_option2="Lift-off & anti-lag",phone_name_option5="Downshift blips",
        phone_name_option8="Lift & shift accents",phone_name_option10="Turbo spool",phone_name_option11="Blow-off valve",
        phone_name_style7="One-star escalation",phone_name_style11="Room reflections",phone_name_mix1="Heat glow",
        phone_name_mix2="Hot smoke",phone_name_mix3="Engine & startup",phone_name_mix4="Exhaust pops",
        phone_name_mix7="Blow-off & flutter",
        phone_hint_master="Your settings stay saved when off.",phone_hint_style1="Show unlocks street events.",
        phone_hint_option1="Hold brake, gas and handbrake.",phone_hint_option18="Requires an electric motor.",
        phone_hint_mix1="Requires exhaust flames.",phone_hint_mix2="Requires exhaust flames.",
        phone_hint_style7="Show only. Requires noise warnings.",phone_hint_style8="Show only. Rev near slow traffic.",
        phone_hint_style9="Show only. Rev near parked cars.",phone_hint_style10="Requires fitted nitrous.",
        phone_hint_flamecontact="Show only. Big flames can ignite NPCs.",
        phone_hint_compat="Share yields exhaust and turbo effects.",
        phone_hint_lang="Auto follows VISE or game language.",
        phone_hint_reset="Resets all Redline settings and levels.",
        phone_hint_off="Redline is off. Edits are still saved.",
        phone_hint_sharing="Sharing exhaust and turbo effects.",
        phone_hint_sections="L1 / R1    Previous / next section",
        phone_hint_home="Choose a section to adjust settings.",
        phone_bar_kb="Arrows   Adjust     Enter   Select     Backspace   Back",
        phone_bar_pad="D-pad   Adjust      X / A   Select      O / B   Back",
        notice_backfire_held="Backfire.asi detected. Redline exhaust effects held.",
        notice_backfire_full="Backfire.asi detected. Full mode allows overlapping exhaust.",
        notice_kziox_held="KZIOX detected. Redline exhaust and turbo effects held.",
        notice_kziox_full="KZIOX detected. Full mode allows overlapping effects.",
        install_suite_files="suite files",install_sep=", ",
        notice_install_fmt="Check {1}. Install the latest full Redline download.",
    }
    i18n={
        ORDER={"en"},LOCALE_NAMES={en="English"},LOCALES={en=fallback},
        normalize=function(tag) return tag=="auto" and "auto" or tag=="en" and "en" or nil end,
        detect_game_locale=function() return nil end,
        resolve=function() return "en" end,
        set_locale=function() return "en" end,
        get_locale=function() return "en" end,
        t=function(k,...)
            local s=fallback[k] or tostring(k)
            if select("#",...)==0 then return s end
            local a={...}
            return (s:gsub("{([1-9])}",function(idx) return tostring(a[tonumber(idx)] or "") end))
        end,
    }
end
local t=i18n.t
local langKey="redline.lang.v1"
local readLang,savedLang=pcall(function() return db.get(langKey) end)
local langSetting="auto"
if readLang and type(savedLang)=="string" and savedLang~="" then
    local norm=i18n.normalize(savedLang)
    if norm=="auto" or (norm and i18n.resolve(norm,nil,nil)==norm) then langSetting=norm end
end
local hostLang,gameLang=nil,i18n.detect_game_locale()
local activeLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
local loggedAutoLang=activeLocale
local saveLang,localeDirty=false,false
local nativeReadySeen=gameLang~=nil
local langPollTimer=0
local function langValueText()
    local display=i18n.LOCALE_NAMES[activeLocale] or activeLocale
    if langSetting=="auto" then return t("phone_lang_auto_fmt",display) end
    return i18n.LOCALE_NAMES[langSetting] or display
end
local function langLabel()
    local display=i18n.LOCALE_NAMES[activeLocale] or activeLocale
    if langSetting=="auto" then return t("lang_auto_fmt",display) end
    local explicitName=i18n.LOCALE_NAMES[langSetting] or display
    return t("lang_explicit_fmt",explicitName)
end

local rowCount=18
local key="redline.suite.v1"
local order={1,2,15,16,13,3,17,4,5,6,7,8,9,18,10,11,14,12}
local function rowLabel(i) return t("row_"..i) end
local function rowDesc(i) return i==1 and t("row_1_desc") or i==18 and t("row_18_desc") or "" end
-- Preserve the original 17 settings and event layout, including on rollback.
local airKey="redline.evair.v1"
local defaults,off="11110"..string.rep("1",12).."0",string.rep("0",rowCount)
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
local function syncResolvedLocale()
    local nextLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
    if nextLocale~=activeLocale then
        activeLocale=nextLocale
        localeDirty,changed,send=true,true,true
        if langSetting=="auto" and activeLocale~=loggedAutoLang then
            loggedAutoLang=activeLocale
            vise.log("[Redline] Language auto -> "..activeLocale)
        end
    end
end
local function setLangSetting(value)
    local norm=i18n.normalize(value)
    if not norm then return end
    if norm~="auto" and i18n.resolve(norm,nil,nil)~=norm then return end
    if norm==langSetting then return end
    langSetting=norm
    local nextLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
    if nextLocale~=activeLocale then
        activeLocale=nextLocale
        localeDirty=true
    end
    loggedAutoLang=activeLocale
    saveLang,changed,send=true,true,true
end
local function cycleLang(step)
    local choices={"auto"}
    for _,code in i18n.ORDER do table.insert(choices,code) end
    local idx=1
    for i,code in choices do
        if code==langSetting then idx=i break end
    end
    local delta=step==-1 and -1 or 1
    setLangSetting(choices[(idx-1+delta)%#choices+1])
end
bus.on("redline.lang.host",function(raw)
    if raw~=nil and type(raw)~="string" then return end
    local nextHost=(type(raw)=="string" and raw~="") and i18n.normalize(raw) or nil
    if nextHost=="auto" then nextHost=nil end
    if nextHost==hostLang then return end
    hostLang=nextHost
    syncResolvedLocale()
end)
bus.on("redline.editlang",function(raw)
    if type(raw)~="string" or raw=="" then return end
    if raw=="next" or raw=="+" then cycleLang(1)
    elseif raw=="prev" or raw=="-" then cycleLang(-1)
    else setLangSetting(raw) end
end)

local compatKey="redline.compat.v1"
local read,value=pcall(function() return db.get(compatKey) end)
local compat=(read and (value=="1" or value=="2")) and tonumber(value) or 0
local dirtyMode,detected,external=false,false,false
local function sharing() return compat==1 or (compat==0 and (detected or external)) end
local function compatLabel()
    local modeText=t("compat_mode_"..(compat+1))
    return t("compat_fmt",modeText,sharing() and t("compat_sharing") or "")
end
local function setMode(n)
    if n==compat then return end
    compat,dirtyMode,send,changed=n,true,true,true
end
local function notice(msg)
    vise.log("[Redline] "..msg)
    local ui=vise.gameui
    if ui and type(ui.notice)=="function" and type(ui.available)=="function" then
        local okUi,ready=pcall(ui.available)
        if okUi and ready then pcall(ui.notice,"toast",t("toast_title"),msg,nil,5) end
    end
end
bus.on("redline.backfire",function(found)
    if type(found)~="boolean" or external==found then return end
    external,send,changed=found,true,true
    if found then notice(sharing() and t("notice_backfire_held") or t("notice_backfire_full")) end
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
    if bit32.band(n,4)~=0 then table.insert(missing,t("install_suite_files")) end
    notice(t("notice_install_fmt",table.concat(missing,t("install_sep"))))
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
            notice(sharing() and t("notice_kziox_held") or t("notice_kziox_full"))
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
local function mixTitle(i) return t("mix_"..i) end
local function valid(v) return type(v)=="string" and #v==8 and v:match("^[01][01][0-9A]+$") end
local loaded,preset=pcall(function() return db.get(mixKey) end)
local mix,saveMix=loaded and valid(preset) and preset or normal,false
-- Volume is independent of Enable Redline, top speed, heat and the component mix.
local levelKey="redline.level.v1"
local readLevel,savedLevel=pcall(function() return db.get(levelKey) end)
local level=readLevel and type(savedLevel)=="string" and savedLevel:match("^[0-9A]$") or "A"
local saveLevel,resetId=false,nil
local function levelLabel() return t("level_fmt",10*tonumber(level,16)) end
local function setLevel(v)
    if type(v)~="string" or not v:match("^[0-9A]$") or level==v then return end
    level,saveLevel,send,changed=v,true,true,true
end
bus.on("redline.editlevel",setLevel)
bus.on("redline.resetvolume",function(id)
    if type(id)~="string" or #id~=16 or not id:match("^[0-9A-F]+$") then return end
    local okPrior,prior=pcall(function() return db.get("redline.lastVolumeReset") end)
    if okPrior and prior==id then pcall(bus.emit,"redline.boost","K"..id) return end
    level,saveLevel,resetId="A",true,id
    mix,saveMix,changed,send=mix:sub(1,2).."AAAAAA",true,true,true
end)
local function setMix(i,v)
    if mix:sub(i,i)==v then return end
    mix=mix:sub(1,i-1)..v..mix:sub(i+1)
    changed,send,saveMix=true,true,true
end
local function mixLabel(i)
    return t("mix_vol_fmt",mixTitle(i),tostring(tonumber(mix:sub(i,i),16)*10))
end
bus.on("redline.editmix",function(v)
    if type(v)~="string" or #v~=8 or not v:match("^[01.][01.][0-9A.]+$") then return end
    for i=1,8 do
        local code=v:sub(i,i)
        if code~="." then setMix(i,code) end
    end
end)
-- Versioned separately so older builds never misread style values as switches.
local styleOptionCounts={4,7,4,3,2,2,2,2,2,2,2,2}
local styleCount=#styleOptionCounts
local styleKey,standard="redline.style.v1","000011000111"
local style,styleSave=standard,false
local function setStyle(edit,opening)
    if type(edit)~="string" or #edit~=styleCount then return end
    local result=style
    for i,count in styleOptionCounts do
        local c=edit:sub(i,i)
        if c~="." or opening then
            local n=c:match("^%d$") and tonumber(c) or nil
            if not n or n>=count then return end
            result=result:sub(1,i-1)..c..result:sub(i+1)
        end
    end
    if result==style then return end
    style=result
    if not opening then styleSave,send,changed=true,true,true end
end
local loadedStyle,priorStyle=pcall(function()return db.get(styleKey)end)
if loadedStyle then setStyle(priorStyle,true) end
local function styleOptionLabel(i,optIndex)
    if i<=4 then return t("style_"..i.."_opt_"..optIndex) end
    return optIndex==1 and t("opt_off") or t("opt_on")
end
local function styleLabel(i)
    local idx=tonumber(style:sub(i,i))+1
    return t("style_fmt",t("style_"..i),styleOptionLabel(i,idx))
end
local function styleDesc(i) return t("style_"..i.."_desc") end
bus.on("redline.editstyle",function(edit)setStyle(edit,false)end)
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
    bus.emit("redline.style",effective)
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


local menuLib,bridge,page
local failures,retry=0,0
local function snapshot()
    return "R"..(master and "1" or "0")..flags
end

-- Only edited fields cross from the native Pause page. Keep other mods' events
-- and any unrelated edits made through Extensions while paused intact.
bus.on("redline.edit",function(mask)
    if type(mask)~="string" then return end
    local mode=nil
    if (#mask==rowCount+3 or #mask==rowCount+2) and mask:match("^C[012]") then
        mode=tonumber(mask:sub(2,2))
        mask=mask:sub(3)
    end
    if #mask==18 then mask=mask.."." end -- previous panel, no EV field
    if #mask~=rowCount+1 or not mask:match("^[01.]+$") then return end
    if mode then setMode(mode) end
    for i=0,rowCount do
        local v=mask:sub(i+1,i+1)
        if v~="." then change(i,v=="1") end
    end
    changed,send=true,true
end)

-- The VISE library aggregates other add-ons and routes by unique menu id.
-- Only publish the visible Redline rows. VISE combines all scripts into
-- one bounded document. Keep all 43 original callbacks and setting IDs.
local compact,showRows,activeSection=false,nil,0
local groupItems={
    {"level","mix3","mix4","mix5","mix6","mix7","mix8"},
    {"option6","option7","option8","option5","style4","style11","option9","option18"},
    {"option1","option2","option15","option16","option13","option4"},
    {"option3","option17","mix1","mix2","style2","style3","flamecontact","style10"},
    {"option10","option11","option14","option12"},
    {"style5","style8","style9","style6","style7"},
    {"style12","compat","lang","reset"},
}
local function organize(p)
    if type(p._items)~="table" or type(p._items_by_id)~="table" then return end
    local all=p._items_by_id
    local home={"master","style1"}
    local flat=table.clone(home)
    local pos=1
    for i,items in groupItems do
        local sectionId="section"..i
        table.insert(home,sectionId)
        for _,itemId in items do table.insert(flat,itemId) end
        p:add_action(sectionId,t("section_fmt",t("group_"..i)),t("section_desc"),function() showRows(i) end)
    end
    p:add_action("home",t("home_root"),t("home_desc"),function() showRows(0) end)
    p:add_action("next",t("next_label"),t("next_desc"),function()
        pos=pos%#flat+1
        showRows(0)
    end)
    showRows=function(i)
        activeSection=i
        local visible={}
        if compact then
            visible[1]=all.next
            visible[2]=all[flat[pos]]
            p:set_label("next",t("next_fmt",pos,#flat))
        elseif i==0 then
            for _,id in home do table.insert(visible,(assert(all[id]))) end
        else
            local items=groupItems[i]
            p:set_label("home",t("home_fmt",t("group_"..i)))
            visible[1]=all.home
            for _,itemId in items do table.insert(visible,(assert(all[itemId]))) end
        end
        -- The dispatch index stays intact, including hidden rows for edits
        -- from Pause and the quick menu. Never mutate the shared page list.
        p._items=visible
    end
    showRows(0)
end
local function sanitizeText(raw,cap)
    if menuLib and type(menuLib.sanitize_text)=="function" then
        return menuLib.sanitize_text(raw,cap)
    end
    return raw
end
local function setItemText(p,id,labelText,desc)
    local item=p._items_by_id and p._items_by_id[id]
    if not item or item.label~=labelText then p:set_label(id,labelText) end
    if item and desc~=nil then
        local cleanDesc=sanitizeText(desc,240)
        if item.description~=cleanDesc then
            item.description=cleanDesc
            bridge._dirty=true
        end
    end
end
local function refreshPageLocale()
    if not (bridge and page) then return end
    page.title=sanitizeText(t("menu_title"),80)
    page.description=sanitizeText(t("menu_desc"),240)
    setItemText(page,"master",t("master_label"),t("master_desc"))
    for _,i in order do
        setItemText(page,"option"..i,rowLabel(i),rowDesc(i))
    end
    setItemText(page,"level",levelLabel(),t("level_desc"))
    for i=1,8 do
        if i<=2 then
            setItemText(page,"mix"..i,mixTitle(i),t("mix_heat_desc"))
        else
            setItemText(page,"mix"..i,mixLabel(i),t("mix_vol_desc"))
        end
    end
    for i=1,styleCount do
        setItemText(page,"style"..i,styleLabel(i),styleDesc(i))
    end
    setItemText(page,"flamecontact",t("flamecontact_label"),t("flamecontact_desc"))
    setItemText(page,"compat",compatLabel(),t("compat_desc"))
    setItemText(page,"lang",langLabel(),t("lang_desc"))
    setItemText(page,"reset",t("reset_label"),t("reset_desc"))
    for i=1,#groupItems do
        setItemText(page,"section"..i,t("section_fmt",t("group_"..i)),t("section_desc"))
    end
    setItemText(page,"home",t("home_root"),t("home_desc"))
    setItemText(page,"next",t("next_label"),t("next_desc"))
    if showRows then showRows(activeSection) end
    bridge._dirty=true
end
local function syncPage()
    if bridge:sync(true) then return true end
    if showRows and not compact then
        compact=true
        showRows(0)
        if bridge:sync(true) then
            vise.log("[Redline] VISE Extensions compact mode (shared capacity)")
            return true
        end
    end
    return false
end
local function extensions()
    if not (vise.menu and vise.menu.sync and vise.menu.poll_cmd) then return false end
    local lib=require("menu_bridge")
    local candidate=lib.new()
    if type(candidate._shared)~="table" then return false end
    local p=candidate:add_menu("ywsav.redline",t("menu_title"),t("menu_desc"))
    p:add_toggle("master",t("master_label"),t("master_desc"),master,function(v) change(0,v) end)
    for _,i in order do
        p:add_toggle("option"..i,rowLabel(i),rowDesc(i),enabled(i),function(v) change(i,v) end)
    end
    p:add_action("level",levelLabel(),t("level_desc"),function()
        setLevel(string.format("%X",(tonumber(level,16)+10)%11))
    end)
    for i=1,8 do
        local id="mix"..i
        if i<=2 then
            p:add_toggle(id,mixTitle(i),t("mix_heat_desc"),mix:sub(i,i)=="1",function(v) setMix(i,v and "1" or "0") end)
        else
            p:add_action(id,mixLabel(i),t("mix_vol_desc"),function()
                setMix(i,string.format("%X",(tonumber(mix:sub(i,i),16)+10)%11))
            end)
        end
    end
    for i,count in styleOptionCounts do
        p:add_action("style"..i,styleLabel(i),styleDesc(i),function()
            local nextValue=(tonumber(style:sub(i,i))+1)%count
            setStyle(style:sub(1,i-1)..nextValue..style:sub(i+1),false)
        end)
    end
    p:add_toggle("flamecontact",t("flamecontact_label"),t("flamecontact_desc"),contact,function(v)
        if type(v)=="boolean" and contact~=v then contact,saveContact,send,changed=v,true,true,true end
    end)
    p:add_action("compat",compatLabel(),t("compat_desc"),function()
        setMode((compat+1)%3)
    end)
    p:add_action("lang",langLabel(),t("lang_desc"),function() cycleLang(1) end)
    p:add_action("reset",t("reset_label"),t("reset_desc"),function()
        restore()
        p:set_toggle("master",true)
        for _,i in order do p:set_toggle("option"..i,enabled(i)) end
    end)
    organize(p)
    menuLib,bridge,page=lib,candidate,p
    localeDirty,changed=false,false
    return syncPage()
end

local function mount()
    initialized=true
    local okExt,result=pcall(extensions)
    if okExt and result then
        vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite")
    elseif bridge then
        failures,retry=1,1
        vise.log("[Redline] VISE Extensions busy. Retrying the existing page.")
    else
        vise.log("[Redline] Extensions unavailable. Keeping the pause link and saved choices.")
    end
end
local menuDelay,interactive=0,1
local function label(id,val)
    local item=page._items_by_id and page._items_by_id[id]
    if not item or item.label~=val then page:set_label(id,val) end
end
local function toggle(id,val)
    local item=page._items_by_id and page._items_by_id[id]
    if not item or item.value~=val then page:set_toggle(id,val) end
end
local function poll(dt,isPaused)
    -- The bridge retains its last command. Read it at most 30 times/sec while
    -- idle and on every tick for two seconds after an interaction.
    local elapsed=math.max(0,tonumber(dt) or 0)
    interactive-=elapsed
    if interactive<=0 and not isPaused and not changed and not localeDirty and failures==0 and not send then
        menuDelay-=elapsed
        if menuDelay>.00001 then return end
        menuDelay=1/30
    else
        menuDelay=0
    end
    local cmd=bridge:poll()
    if cmd or changed or localeDirty then interactive=2 end
    if localeDirty then
        refreshPageLocale()
        localeDirty=false
    end
    if changed then
        for i=1,styleCount do label("style"..i,styleLabel(i)) end
        label("compat",compatLabel())
        label("lang",langLabel())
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
        assert(syncPage(),"extension sync failed")
        if failures>0 then vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite") end
        failures=0
    end
end

-- Read only. Let the game handle Escape and controller Start normally.
local suspended,previous,still,grace=false,nil,0,0
local unsupported={}
local function hit(fn,name)
    if not fn or unsupported[name] then return false end
    local okHit,pressed=pcall(fn,name)
    if not okHit then unsupported[name]=true end
    return okHit and pressed==true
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
        local okPause,pauseVal=pcall(native.call,"MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        if okPause and type(pauseVal)=="number" and bit32.band(pauseVal,3)~=0 then halt=true end
        local validStamp,stamp=pcall(native.call,"0x582C0998B0981713","->i32")
        if validStamp and type(stamp)=="number" and stamp~=0 and stamp==previous then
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

-- Redline Audio | handset 5. No second settings store, audio tick, or key subscription.
local function makeHandset()
    local gui, native, input = vise.gameui, vise.native, vise.input
    local phone = gui and gui.phone
    if not (phone and native and input and gui.picture_rgba and phone.app_add and phone.app_remove
        and phone.app_poll and phone.overlay_set and phone.screen_state and input.pad_just_pressed
        and input.just_pressed and native.handle_valid and native.call) then return end

    local tile, tileLocale, icon, draw, surface
    local visible, armed, dirty, queuedClose = false,false,false,false
    local tries, idle, waiting, age, glyphWait = 0,0,0,0,0
    local pending, retryAfter = 0,1.5
    local section, index, confirm, held, repeatIn, keyboard = 0,1,false,nil,0,false
    local hasGlyphAtlas = type(gui.need_text)=="function" and type(gui.glyph_atlas)=="function"
    local warmedHost, warmedDraw = {}, {}
    local cursors = {}
    local menu = {"master","style1"}
    local pages = {[0]=menu}
    for i,items in groupItems do
        menu[i+2]="go"..i
        pages[i]=table.clone(items)
    end
    local explicitNames = {
        master="phone_name_master", level="phone_name_level", compat="phone_name_compat",
        lang="phone_name_lang", flamecontact="phone_name_flamecontact", reset="phone_name_reset",
        option2="phone_name_option2", option5="phone_name_option5", option8="phone_name_option8",
        option10="phone_name_option10", option11="phone_name_option11", style7="phone_name_style7",
        style11="phone_name_style11", mix1="phone_name_mix1", mix2="phone_name_mix2",
        mix3="phone_name_mix3", mix4="phone_name_mix4", mix7="phone_name_mix7",
    }
    local explicitHints = {
        master="phone_hint_master", style1="phone_hint_style1", option1="phone_hint_option1",
        option18="phone_hint_option18", mix1="phone_hint_mix1", mix2="phone_hint_mix2",
        style7="phone_hint_style7", style8="phone_hint_style8", style9="phone_hint_style9",
        style10="phone_hint_style10", flamecontact="phone_hint_flamecontact",
        compat="phone_hint_compat", lang="phone_hint_lang", reset="phone_hint_reset",
    }
    local function buildGlyphBatch(loc)
        local cat=i18n.LOCALES and i18n.LOCALES[loc]
        if type(cat)~="table" then return "" end
        local parts={}
        for _,str in pairs(cat) do
            if type(str)=="string" and str~="" then table.insert(parts,str) end
        end
        if type(i18n.LOCALE_NAMES)=="table" then
            for _,str in pairs(i18n.LOCALE_NAMES) do
                if type(str)=="string" and str~="" then table.insert(parts,str) end
            end
        end
        return table.concat(parts," ")
    end
    local function warmHandsetGlyphs()
        if not hasGlyphAtlas or activeLocale=="en" then return end
        local loc=activeLocale
        if not warmedHost[loc] then
            local batch=buildGlyphBatch(loc)
            if batch~="" then
                warmedHost[loc]=true
                pcall(gui.need_text,batch)
            end
        end
        if draw and type(draw.need_text)=="function" and not warmedDraw[loc] then
            local batch=buildGlyphBatch(loc)
            if batch~="" then
                warmedDraw[loc]=true
                glyphWait=0
                pcall(draw.need_text,batch)
            end
        end
    end
    bus.on("vise.ui_kit.glyph_atlas",function()
        dirty=true
    end)
    bus.on("redline.lang",function()
        dirty=true
        glyphWait=0
        warmHandsetGlyphs()
    end)

    local function headingText(i)
        return t("phone_heading_"..i)
    end
    local function describe(id)
        local nameKey=explicitNames[id]
        local explicit=nameKey and t(nameKey) or nil
        local i=tonumber(id:match("%d+$"))
        if id=="master" then return explicit,master end
        if id=="level" then return explicit,tonumber(level,16) end
        if id=="compat" then return explicit,t("compat_mode_"..(compat+1)) end
        if id=="lang" then return explicit,langValueText() end
        if id=="flamecontact" then return explicit,contact end
        if id=="reset" then return explicit,nil end
        if id:sub(1,2)=="go" then return headingText(i),nil end
        if id:sub(1,3)=="mix" then
            local v=tonumber(mix:sub(i,i),16)
            if i<=2 then return explicit,v==1 end
            return explicit or mixTitle(i),v
        end
        if id:sub(1,5)=="style" then
            local n=tonumber(style:sub(i,i))
            if styleOptionCounts[i]==2 then return explicit or t("style_"..i),n==1 end
            return explicit or t("style_"..i),styleOptionLabel(i,n+1)
        end
        return explicit or rowLabel(i),enabled(i)
    end
    local function go(n)
        cursors[section]=index
        if n==0 and section>0 then cursors[0]=section+2 end
        section,index,confirm,dirty=n,cursors[n] or 1,false,true
    end
    local function adjust(stepDelta,accept)
        local id=pages[section][index]
        local i=tonumber(id:match("%d+$"))
        local _,v=describe(id)
        local on=if accept then not v else stepDelta>0
        if id:sub(1,2)=="go" then
            if accept or stepDelta>0 then go(i) end
            return
        elseif id=="reset" then
            if accept then confirm=true; dirty=true; index=1; armed=false end
            return
        elseif type(v)=="boolean" and on==v then return
        elseif id=="master" then change(0,on)
        elseif id=="compat" then setMode((compat+stepDelta)%3)
        elseif id=="lang" then cycleLang(accept and 1 or stepDelta)
        elseif id=="flamecontact" then
            if contact~=on then contact,saveContact,changed,send=on,true,true,true end
        elseif type(v)=="number" then
            if accept or v+stepDelta<0 or v+stepDelta>10 then return end
            local hex=string.format("%X",math.clamp(v+stepDelta,0,10))
            if id=="level" then setLevel(hex) else setMix(i,hex) end
        elseif id:sub(1,3)=="mix" then setMix(i,on and "1" or "0")
        elseif id:sub(1,5)=="style" then
            local n=if type(v)=="boolean" then (on and 1 or 0)
                else (tonumber(style:sub(i,i))+stepDelta)%styleOptionCounts[i]
            setStyle(string.rep(".",i-1)..n..string.rep(".",styleCount-i),false)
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
    local function text(str,x,y,size,c,align,width,bold)
        draw.text(str,x,y,{size=size,color=c,align=align or "left",max_width=width,bold=bold})
    end
    local function paint()
        local rect=draw.rect
        rect(0,0,618,1080,bg)
        draw.image({key=icon,name=iconName},36,63,64,64)
        text(t("phone_brand_left"),112,76,32,ink,"left",216,true)
        text(t("phone_brand_right"),579,82,24,muted,"right",164,true)
        local title=confirm and t("phone_confirm_title") or (section>0 and headingText(section)) or t("phone_home_title")
        text(title,36,131,43,ink,"left",460,true)
        local list=pages[section]
        if section>0 and not confirm then
            text(section.." / "..#groupItems,578,151,23,muted,"right",96)
        end
        rect(38,202,542,2,stroke)
        rect(38+(math.max(1,section)-1)*77,200,section==0 and 110 or 77,6,red)
        if confirm then
            text(t("phone_confirm_line1"),40,274,29,ink,"left",541)
            text(t("phone_confirm_line2"),40,318,29,ink,"left",541)
            list={t("phone_cancel"),t("phone_name_reset")}
        end
        local stride=if confirm then 93 elseif section==1 then 95 elseif section==0 then 76 else 84
        for j,id in ipairs(list) do
            local y=(confirm and 437 or 222)+(j-1)*stride
            local focus=j==index
            local fg=focus and bg or ink
            local rowText,v
            if confirm then rowText=id else rowText,v=describe(id) end
            rect(32,y,554,stride-6,focus and silver or mid)
            if focus then rect(32,y,7,stride-6,red) end
            local ty=y+(type(v)=="number" and 9 or math.floor((stride-44)/2))
            text(rowText,56,ty,30,fg,"left",type(v)=="string" and 322 or 399,focus)
            if type(v)=="number" then
                text(tostring(v*10).."%",559,ty,29,fg,"right",108,true)
                rect(57,y+61,498,7,focus and muted or stroke)
                if v>0 then rect(57,y+61,49.8*v,7,red) end
                rect(55+49.8*v,y+55,6,19,fg)
            elseif type(v)=="boolean" then
                text(v and t("opt_on") or t("opt_off"),509,ty+2,26,focus and bg or (v and ink or muted),"right",64)
                rect(520,ty+9,42,18,v and red or (focus and muted or stroke))
                rect(v and 545 or 523,ty+12,14,12,ink)
            elseif type(v)=="string" then
                text(v,559,ty,29,fg,"right",168,true)
            elseif not confirm then
                text(">",559,ty,29,focus and bg or muted,"right",42,true)
            end
        end
        local hintKey=explicitHints[list[index]]
        local hint=hintKey and t(hintKey) or nil
        if not confirm then
            if not master and section~=0 then hint=t("phone_hint_off")
            elseif not hint and sharing() then hint=t("phone_hint_sharing") end
            text(hint or (section>0 and t("phone_hint_sections") or t("phone_hint_home")),309,918,23,muted,"center",546)
        end
        rect(38,964,542,2,stroke)
        text(keyboard and t("phone_bar_kb") or t("phone_bar_pad"),309,981,22,ink,"center",550,true)
    end

    local function call(name,signature,...)
        local okCall,v=pcall(native.call,name,signature,...)
        if okCall then return v end
    end
    local function target(e)
        return call("HUD::_GET_ENTITY_RENDER_TARGET_ID","h,i32->i32",e,0)
    end
    local function bind(e,rt)
        return call("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY","h,i32,i32->i32",e,0,rt)==1 -- vise-validate: ignore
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
                local okSet,result=pcall(phone.overlay_set,tile,false)
                queuedClose=not okSet or result==false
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
        local textPending=hasGlyphAtlas and glyphWait<3 and draw and type(draw.text_ready)=="function" and not draw.text_ready()
        if textPending then glyphWait+=dt end
        if not dirty and not textPending and age~=5 and age~=14 then return true end
        local prior=observed or target(q.entity)
        if prior~=q.id and prior~=q.original then close();return false end
        local default=call("HUD::GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID","->i32") -- vise-validate: ignore
        if type(default)~="number" or default<0 then return false end
        draw.begin_frame(dt)
        if draw.backend()~="game" then draw.end_frame();return false end
        draw.set_screen(690,1206)
        local okSet,err=pcall(native.call,"HUD::SET_TEXT_RENDER_ID","i32->",q.id)
        if okSet then okSet,err=pcall(paint) end
        local restored=pcall(native.call,"HUD::SET_TEXT_RENDER_ID","i32->",default)
        draw.end_frame()
        if not okSet or not restored then error(err or "target restore failed") end
        if draw.count()==0 then return false end
        if (prior~=q.id or age==5) and not bind(q.entity,q.id) then return false end
        if not q.bound then vise.log("[Redline] Audio phone screen active") end
        q.bound,dirty=true,false
        return true
    end

    local function pressed(fn,keyName)
        if not fn then return false end
        local okPress,v=pcall(fn,keyName)
        return okPress and v==true
    end
    local function down(pad,keyName)
        return pressed(input.pad_is_down,pad) or pressed(input.is_down,keyName)
    end
    local function tap(pad,keyName)
        if pressed(input.pad_just_pressed,pad) then keyboard=false;return true end
        if pressed(input.just_pressed,keyName) then keyboard=true;return true end
        return false
    end
    local function axis(name)
        if not input.pad_axis then return 0 end
        local okAxis,n=pcall(input.pad_axis,name)
        return (okAxis and type(n)=="number") and n or 0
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
            if tap("LB","Q") then go(section<=1 and #groupItems or section-1);return end
            if tap("RB","E") then go(section%#groupItems+1);return end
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
                    local iconVal=makeIcon()
                    if type(iconVal)=="number" or type(iconVal)=="string" then icon=iconVal end
                end
                if icon then
                    local id,why=phone.app_add("ywsav_redline_audio",t("phone_app_title"),icon)
                    if type(id)=="number" and id>0 then
                        tile=id
                        tileLocale=activeLocale
                        warmHandsetGlyphs()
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
            if icon and tileLocale~=activeLocale then
                local updatedId=phone.app_add("ywsav_redline_audio",t("phone_app_title"),icon)
                if type(updatedId)=="number" and updatedId>0 then tile=updatedId end
                tileLocale=activeLocale
                warmHandsetGlyphs()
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
            if not draw then draw=require("ui_kit_draw") end
            warmHandsetGlyphs()
            if not phone.overlay_set(tile,true,t("phone_app_title")) then return end
            visible,armed,held,waiting,dirty,age,glyphWait,confirm,section,index=true,false,nil,0,true,0,0,false,0,1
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
        local consumed=backStep()
        if not visible or leaving then return end
        if not consumed and surface and surface.bound then controls(dt) end
        -- The Extensions bridge may be absent and leave its own changed flag set.
        if send or localeDirty then dirty=true end
        if present(dt,observed) then waiting=0 else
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

vise.on_tick(function(dt)
    local stepDt=math.max(0,tonumber(dt) or 0)
    if not nativeReadySeen and vise.native and vise.native.available() then
        nativeReadySeen=true
        langPollTimer=0
        local detectedLang=i18n.detect_game_locale()
        if detectedLang~=gameLang then
            gameLang=detectedLang
            syncResolvedLocale()
        end
    elseif langSetting=="auto" and nativeReadySeen then
        langPollTimer+=stepDt
        if langPollTimer>=5 then
            langPollTimer=0
            local detectedLang=i18n.detect_game_locale()
            if detectedLang~=gameLang then
                gameLang=detectedLang
                syncResolvedLocale()
            end
        end
    end
    if scan<=#times then scanStartup(dt) end
    if master or suspended then pauseStep(dt) end
    if phoneTick then
        local okPhone,why=pcall(phoneTick,dt,suspended)
        if not okPhone then
            phoneTick=nil
            pcall(phoneUnload)
            vise.log("[Redline] Phone stopped. Use VISE Plugins. "..tostring(why))
        end
    end
    if not initialized then mount()
    elseif bridge then
        if retry>0 then
            retry=math.max(0,retry-stepDt)
        elseif not pcall(poll,dt,suspended) then
            failures+=1
            retry=failures
            if failures>=4 then
                bridge=nil
                vise.log("[Redline] Extensions unavailable. Use Pause > VISE Plugins > Redline Suite.")
            end
        end
    end
    if not send then return end
    send=false
    announce()
    pcall(bus.emit,"redline.lang",activeLocale)
    pcall(bus.emit,"redline.panel","L"..activeLocale)
    pcall(bus.emit,"redline.panel","C"..tostring(compat)..((detected or external) and "1" or "0"))
    pcall(bus.emit,"redline.panel","G"..level)
    pcall(bus.emit,"redline.panel","M"..mix)
    pcall(bus.emit,"redline.panel","D"..style)
    pcall(bus.emit,"redline.panel",snapshot())
    if saveLang then
        saveLang=false
        local storedLang=pcall(function()assert(db.set(langKey,langSetting)~=false and db.get(langKey)==langSetting)end)
        vise.log("[Redline] Language "..langSetting.." -> "..activeLocale..(storedLang and " saved" or " session only"))
    end
    if saveContact then
        saveContact=false
        local contactVal=contact and "1" or "0"
        local storedContact=pcall(function()assert(db.set(fireKey,contactVal)~=false and db.get(fireKey)==contactVal)end)
        vise.log("[Redline] Show flame contact "..contactVal..(storedContact and " saved" or " session only"))
    end
    if styleSave then
        styleSave=false
        local success=pcall(function()assert(db.set(styleKey,style)~=false and db.get(styleKey)==style)end)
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
    local bits=master and flags or off
    if sharing() then bits="0000"..bits:sub(5,9).."00"..bits:sub(12,12).."00000"..bits:sub(18,18) end
    if not pcall(publish,bits) then
        vise.log("[Redline] Settings event failed")
        return
    end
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
        local savedValue=snapshot():sub(1,19)
        local written=pcall(function() db.set(key,savedValue) assert(db.get(key)==savedValue) end)
        vise.log(written and "[Redline] Saved "..savedValue or "[Redline] Applied for this session only")
    end
end)
vise.on_unload(function(reason)
    if phoneUnload then pcall(phoneUnload) end
    pcall(bus.emit,"redline.panel","U")
    suspended=false
    announce()
    pcall(publish,defaults,true)
end)
vise.log("[Redline] Suite 1.1.2 ready (VISE + handset 5)")
