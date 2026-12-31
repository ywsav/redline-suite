// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// Combined suite only. VISE owns the list, page focus and Back destination.
// No native calls on render/input threads. The script remains the only settings writer.
#include "redline_native_settings.hpp"
namespace panel {
constexpr unsigned levelMask=1u<<30;
char masterLevel='A';
constexpr unsigned mixMask=255u<<21;
constexpr char initialMix[]="11AAAAAA";
char mixState[]="11AAAAAA";
constexpr unsigned switchCount=19; // Master + 18 independent effects.
constexpr unsigned all = (1u<<switchCount)-1;
constexpr unsigned modeMask=3u<<switchCount;
bool detected=false;
constexpr unsigned sharedMask=(1u<<1)|(1u<<2)|(1u<<3)|(1u<<4)|(1u<<10)|(1u<<11)|(1u<<13)|(1u<<14)|(1u<<15)|(1u<<16)|(1u<<17);
constexpr const char* modes[]={"AUTO","SHARE","FULL"};
constexpr unsigned defaults = all & ~((1u<<5)|(1u<<18)); // rev match and EV intake default off
enum Key : unsigned { Up=1, Down=2, Left=4, Right=8, Accept=16, Back=32 };
struct Row { int bit; const char* label; const char* group; };
constexpr Row rows[] = {
    {0,"Enable Redline","SUITE"},
    {1,"Launch control pops","EXHAUST"}, {2,"Lift-off pops and anti-lag","EXHAUST"},
    {15,"Shift pops","EXHAUST"}, {16,"Rev limiter pops","EXHAUST"},
    {13,"Exhaust burble","EXHAUST"}, {3,"Exhaust flames","EXHAUST"},
    {17,"Big flames","EXHAUST"}, {4,"Traffic pops","EXHAUST"},
    {5,"Downshift rev-match blips","DRIVETRAIN"}, {6,"Engine running sound","DRIVETRAIN"},
    {7,"Engine starts","DRIVETRAIN"}, {8,"Lift and shift accents","DRIVETRAIN"},
    {9,"Electric motors","DRIVETRAIN"}, {18,"EV intake sound","DRIVETRAIN"}, {10,"Turbo whistle and spool","FORCED INDUCTION"},
    {11,"Blow-off valve","FORCED INDUCTION"}, {14,"Turbo flutter","FORCED INDUCTION"},
    {12,"Supercharger whine","FORCED INDUCTION"}, {20,"Exhaust heat glow","EXHAUST HEAT"}, {21,"Hot exhaust smoke","EXHAUST HEAT"},
    {29,"Redline volume","VOLUME"}, {22,"Engine and starts","VOLUME"}, {23,"Player pops","VOLUME"}, {24,"Turbo spool","VOLUME"},
    {25,"Supercharger","VOLUME"}, {26,"Blow-off and flutter","VOLUME"}, {27,"Downshift blips","VOLUME"},
    {19,"Exhaust compatibility","SUITE"}, {-1,"Restore defaults","SUITE"}
};
constexpr int count = int(sizeof rows/sizeof *rows), visible = 9;
struct Navigation {
    int cursor=0, first=0;
    unsigned previous=0, held=0, opening=0;
    uint64_t repeat=0, last=0, confirm=0, action=0;
    bool fresh=true;
    bool step(unsigned input, uint64_t now, unsigned& bits, unsigned& changed) {
        if(fresh){fresh=false; opening=input; last=now; return (input&Back)!=0;}
        opening&=input;
        input&=~opening;
        const auto edge=input & ~previous;
        previous=input;
        if(edge)last=now;
        if((edge&Back) || now-last>120000) return true;
        unsigned dir=input&(Up|Down);
        if(dir==(Up|Down))dir=0;
        if(dir!=held){held=dir; repeat=now+380;}
        else if(dir && now>=repeat){repeat=now+115; last=now;}
        else dir=0;
        if(dir){
            cursor=(cursor+(dir==Down?1:count-1))%count;
            if(cursor<first)first=cursor;
            if(cursor>=first+visible)first=cursor-visible+1;
            confirm=0;
        } else if(!held && (edge&(Accept|Left|Right)) && now>=action){
            action=now+135; // XInput and SDL can report the same press a frame apart.
            int bit=rows[cursor].bit;
            if(bit<0){
                if(edge&Accept){
                    if(confirm && now<=confirm){bits=defaults; std::copy_n(initialMix,8,mixState); masterLevel='A'; changed=all|modeMask|mixMask|levelMask; confirm=0;}
                    else confirm=now+3000;
                }
            }else if(bit>=20){
                int i=bit-20;
                char &value=bit==29?masterLevel:mixState[i];
                if(i<2)value=(edge&Accept)?(value=='1'?'0':'1'):(edge&Left?'0':'1');
                else{
                    int v=value=='A'?10:value-'0';
                    v=(edge&Accept)?10:std::clamp(v+(edge&Left?-1:1),0,10);
                    value=v==10?'A':char('0'+v);
                }
                changed|=bit==29?levelMask:1u<<(21+i);
            }else if(bit==19){
                const unsigned mode=((bits>>switchCount)+((edge&Left)?2:1))%3;
                bits=(bits&all)|(mode<<switchCount);
                changed|=modeMask;
            }else{
                unsigned mask=1u<<bit;
                if(edge&Accept)bits^=mask;
                else if(edge&Left)bits&=~mask;
                else bits|=mask;
                changed|=mask;
            }
        }
        return false;
    }
};
const vise_host_api_v1* api=nullptr;
vise_handle_t row{},hud{},subscription{};
std::atomic<bool> active{false};
// Device enumeration can stall for tens of milliseconds. Do it on the existing
// maintenance worker, never in the game's frame, render or audio callback.
std::atomic<unsigned> sonySlots{0},sonySeen{0};
std::atomic<bool> probeSony{true};
void discoverSony(){
    if(!probeSony.exchange(false) && (!active.load() || sonySlots.load()))return;
    unsigned found=0;
    const auto n=joyGetNumDevs();
    for(unsigned i=0;i<n && i<16;++i){
        JOYCAPSW cap{};
        if(joyGetDevCapsW(i,&cap,sizeof cap)!=JOYERR_NOERROR || cap.wMid!=0x054c)continue;
        switch(cap.wPid){
            case 0x0df2: case 0x0ce6: // DualSense Edge, DualSense
            case 0x05c4: case 0x09cc: case 0x0ba0: // DualShock 4
                if(cap.wNumButtons>=3 && (cap.wCaps&JOYCAPS_HASPOV))found|=1u<<i;
        }
    }
    sonySlots.store(found);
}
unsigned sonyKeys(){
    unsigned held=0;
    auto slots=sonySlots.load();
    for(unsigned i=0;slots;++i,slots>>=1){
        if(!(slots&1))continue;
        JOYINFOEX pad{};
        pad.dwSize=sizeof pad;
        // The Edge reports JOYCAPS_POV4DIR without JOYCAPS_POVCTS.
        pad.dwFlags=JOY_RETURNX|JOY_RETURNY|JOY_RETURNBUTTONS|JOY_RETURNPOV;
        if(joyGetPosEx(i,&pad)!=JOYERR_NOERROR){
            sonySlots.fetch_and(~(1u<<i));
            probeSony.store(true);
            continue;
        }
        unsigned angle=pad.dwPOV;
        if(angle<36000){
            if(angle<=4500 || angle>=31500)held|=Up;
            if(angle>=4500 && angle<=13500)held|=Right;
            if(angle>=13500 && angle<=22500)held|=Down;
            if(angle>=22500 && angle<=31500)held|=Left;
        }
        if(pad.dwYpos<16768)held|=Up;
        if(pad.dwYpos>48768)held|=Down;
        if(pad.dwXpos<16768)held|=Left;
        if(pad.dwXpos>48768)held|=Right;
        if(pad.dwButtons&JOY_BUTTON2)held|=Accept; // Cross
        if(pad.dwButtons&(JOY_BUTTON3|JOY_BUTTON10))held|=Back; // Circle or Options
    }
    return held;
}
std::atomic<bool> pending{false};
SRWLOCK mutex=SRWLOCK_INIT;
struct Guard { Guard(){AcquireSRWLockExclusive(&mutex);} ~Guard(){ReleaseSRWLockExclusive(&mutex);} };
Navigation nav;
unsigned values=defaults,dirty=0;
bool attached=false;
int32_t lastTime=0;
unsigned advances=0;
uint64_t opened=0;
bool sameRow(vise_handle_t h){return row.id && h.id==row.id && h.generation==row.generation;}
void closePage(bool back){
    if(!active.exchange(false))return;
    if(dirty)pending.store(true);
    if(!back || api->return_to_pause_entry(api->ctx,row)!=VISE_OK)
        (void)api->set_pause_page_active(api->ctx,row,0);
}
int32_t VISE_CALL selectPage(void*,vise_handle_t h){
    {
        Guard guard;
        if(!attached || !sameRow(h) || active.load())return 0;
    }
    if(native_settings::open())return 1;
    Guard guard;
    if(!attached || !sameRow(h) || active.load())return 0;
    if(api->set_pause_page_active(api->ctx,h,1)!=VISE_OK)return 0;
    nav={};lastTime=0;advances=0;opened=GetTickCount64();
    probeSony.store(true);
    active.store(true);
    return 1;
}
int32_t VISE_CALL command(void*,vise_handle_t h,const vise_pause_command_v1*){
    // VISE routes only the owning page's commands here. Navigation uses held state
    // because the public ABI only assigns a distinct command code to Accept.
    return active.load() && sameRow(h);
}
unsigned readKeys(){
    unsigned k=sonyKeys();
    if(k && !nav.fresh)sonySeen.fetch_or(k & ~nav.previous & ~nav.opening);
    auto key=[](int v){return (GetAsyncKeyState(v)&0x8000)!=0;};
    if(key(VK_ESCAPE)||key(VK_BACK)||key(VK_RBUTTON))k|=Back;
    if(key(VK_RETURN)||key(VK_SPACE))k|=Accept;
    if(key(VK_UP)||key('W'))k|=Up;
    if(key(VK_DOWN)||key('S'))k|=Down;
    if(key(VK_LEFT)||key('A'))k|=Left;
    if(key(VK_RIGHT)||key('D'))k|=Right;
    // Read the game's existing SDL3 controllers without changing mappings or polling events.
    static auto s=GetModuleHandleW(L"SDL3.dll");
    if(s){
        static auto ids=(uint32_t*(*)(int*))GetProcAddress(s,"SDL_GetGamepads");
        static auto lookup=(void*(*)(uint32_t))GetProcAddress(s,"SDL_GetGamepadFromID");
        static auto button=(bool(*)(void*,int))GetProcAddress(s,"SDL_GetGamepadButton");
        static auto axis=(int16_t(*)(void*,int))GetProcAddress(s,"SDL_GetGamepadAxis");
        static auto freeIds=(void(*)(void*))GetProcAddress(s,"SDL_free");
        static auto openPad=(void*(*)(uint32_t))GetProcAddress(s,"SDL_OpenGamepad");
        static auto closePad=(void(*)(void*))GetProcAddress(s,"SDL_CloseGamepad");
        if(ids && lookup && button && axis && freeIds){
            int n=0;
            auto list=ids(&n);
            for(int i=0;list && i<n;i++){
                auto p=lookup(list[i]);
                const bool borrowed=p!=nullptr;
                if(!p && openPad && closePad)p=openPad(list[i]);
                if(!p)continue;
                auto x=axis(p,0),y=axis(p,1);
                if(button(p,11)||y<-16000)k|=Up;
                if(button(p,12)||y>16000)k|=Down;
                if(button(p,13)||x<-16000)k|=Left;
                if(button(p,14)||x>16000)k|=Right;
                if(button(p,0))k|=Accept;
                if(button(p,1)||button(p,6))k|=Back;
                if(!borrowed)closePad(p);
            }
            if(list)freeIds(list);
        }
    }
    static auto xlib=GetModuleHandleW(L"xinput1_4.dll");
    static auto get=xlib?(decltype(&XInputGetState))GetProcAddress(xlib,"XInputGetState"):nullptr;
    static uint64_t retry[4]{};
    uint64_t now=GetTickCount64();
    if(get)for(unsigned i=0;i<4;i++){
        if(!nav.fresh && now<retry[i])continue;
        XINPUT_STATE state{};
        if(get(i,&state)!=ERROR_SUCCESS){retry[i]=now+2000;continue;}
        auto p=state.Gamepad;
        auto b=p.wButtons;
        if((b&XINPUT_GAMEPAD_DPAD_UP)||p.sThumbLY>16000)k|=Up;
        if((b&XINPUT_GAMEPAD_DPAD_DOWN)||p.sThumbLY<-16000)k|=Down;
        if((b&XINPUT_GAMEPAD_DPAD_LEFT)||p.sThumbLX<-16000)k|=Left;
        if((b&XINPUT_GAMEPAD_DPAD_RIGHT)||p.sThumbLX>16000)k|=Right;
        if(b&XINPUT_GAMEPAD_A)k|=Accept;
        if(b&(XINPUT_GAMEPAD_B|XINPUT_GAMEPAD_START))k|=Back;
    }
    return k;
}
void paint(const vise_draw_api_v1* d,uint64_t now){
    const float w=d->viewport_width,h=d->viewport_height;
    float s=h/1080.f;
    if(w<1080*s)s=w/1080.f;
    const float x=(w-960*s)*.5f,y=(h-930*s)*.5f;
    auto rect=[&](float a,float b,float width,float height,float r,float g,float blue,float alpha=1.f){
        d->draw_rect(d->ctx,x+a*s,y+b*s,width*s,height*s,r,g,blue,alpha,0);
    };
    auto label=[&](float a,float b,const char* str,float px,bool dark=false,bool right=false,bool dim=false){
        float c=dark?.12f:dim?.73f:.97f;
        vise_str_view_t t{str,strlen(str)};
        int align=right?VISE_TEXT_ALIGN_RIGHT:VISE_TEXT_ALIGN_LEFT;
        if(d->size>=offsetof(vise_draw_api_v1,measure_text_px)+sizeof(void*) && d->draw_text_px)
            d->draw_text_px(d->ctx,x+a*s,y+b*s,t,px*s,px>=30?2:1,c,c,c+(dark?.03f:.02f),1,align);
        else d->draw_text(d->ctx,x+a*s,y+b*s,t,px*s/18.f,c,c,c,1,align);
    };
    rect(0,0,960,930,.075f,.075f,.103f,.99f);
    rect(0,0,6,930,.95f,.28f,.44f);
    label(42,32,"REDLINE SUITE",38);
    label(915,43,"VISE PLUGINS",20,false,true,true);
    char pos[32];snprintf(pos,sizeof pos,"%d / %d",nav.cursor+1,count);
    label(42,103,rows[nav.cursor].group,21,false,false,true);
    label(915,103,pos,21,false,true,true);
    const unsigned mode=values>>switchCount;
    const bool share=mode==1 || (!mode && detected);
    for(int i=0;i<visible;i++){
        const int at=nav.first+i, bit=rows[at].bit;
        bool selected=nav.cursor==at;
        float y0=146+i*66.f;
        if(selected)rect(36,y0,888,60,.95f,.95f,.97f);
        else rect(36,y0,888,60,.16f,.16f,.2f);
        label(54,y0+14,rows[at].label,26,selected);
        if(bit>=20){
            const int i=bit-20;
            if(i<2)label(902,y0+15,mixState[i]=='1'?((share || !(values&8u))?"HELD":"ON"):"OFF",24,selected,true);
            else{
                const int v=suite_volume::digit(bit==29?masterLevel:mixState[i]);
                char percent[10];snprintf(percent,sizeof percent,"%d%%",v*10);
                rect(570,y0+26,215,7,.4f,.4f,.43f);
                if(v)rect(570,y0+26,21.5f*v,7,.95f,.28f,.44f);
                label(902,y0+15,percent,24,selected,true);
            }
            continue;
        }
        const char* status=bit<0?(nav.confirm>now?"CONFIRM":"RESET"):bit==19?modes[mode]:((values>>bit)&1?(share && (sharedMask&(1u<<bit))?"HELD":"ON"):"OFF");
        label(902,y0+15,status,24,selected,true);
    }
    const char* hint=nav.confirm>now?"Select again to reset all settings.":!(values&1)?"Redline is off. Your choices are kept.":
        rows[nav.cursor].bit==29 ? "All Redline audio. Left / right adjusts. Select restores 100%." :
        rows[nav.cursor].bit>=22 ? "Left / right adjusts volume. Select restores 100%." :
        rows[nav.cursor].bit>=20 ? "Requires Exhaust flames. Pops stay independent." :
        rows[nav.cursor].bit==18 ? ((values&(1u<<9))?"Optional air sound under load. Motor tones stay independent.":"Enable Electric motors to hear the optional intake.") :
        rows[nav.cursor].bit==19 ? (mode==1?"Share: hold Redline exhaust and turbo effects for another mod.":mode==2?"Full: use your Redline choices even if another mod is active.":"Auto: share exhaust and turbo when KZIOX is detected."):
        share?(detected?"KZIOX detected. HELD effects stay saved.":"Sharing exhaust and turbo. HELD effects stay saved."):"Changes apply when you resume.";
    label(42,772,hint,23);
    rect(40,833,880,1,.32f,.32f,.38f);
    label(42,862,"D-pad / stick   Move       X / A   Select       Circle / B   Back",23,false,false,true);
}
void VISE_CALL render(void*,const vise_draw_api_v1* d){
    if(api)native_settings::poll(api);
    if(!active.load())return;
    Guard guard;
    if(!active.load())return;
    DWORD pid=0;
    GetWindowThreadProcessId(GetForegroundWindow(),&pid);
    if(pid!=GetCurrentProcessId() || !d || d->size<offsetof(vise_draw_api_v1,measure_text_px) ||
       !d->draw_rect || !d->draw_text || d->viewport_width<1 || d->viewport_height<1){
        closePage(true);return;
    }
    auto now=GetTickCount64();
    if(nav.step(readKeys(),now,values,dirty)){closePage(true);return;}
    paint(d,now);
}

void unmount(){
    native_settings::unmount();
    {
        Guard guard;
        attached=false;
        closePage(false);
        dirty=0; masterLevel='A';
        pending.store(false);
    }
    if(vise_handle_valid(row))api->unregister_pause_entry(api->ctx,row);
    if(vise_handle_valid(hud))api->unregister_hud(api->ctx,hud);
    row={};hud={};
}
void VISE_CALL state(void*,vise_str_view_t,vise_str_view_t payload){
    if(!api || !payload.data)return;
    std::string_view msg(payload.data,payload.len);
    if(msg.size()>=2 && msg.front()=='"' && msg.back()=='"')msg=msg.substr(1,msg.size()-2);
    if(msg=="U"){unmount();return;}
    native_settings::on_panel(msg);
    if(msg.size()==2 && msg[0]=='G' && suite_volume::digit(msg[1])>=0){
        Guard guard;
        if(!(dirty&levelMask))masterLevel=msg[1];
        return;
    }
    if(msg.size()==9 && msg[0]=='M'){
        for(int i=0;i<8;i++){
            char c=msg[i+1];
            if(i<2 ? (c!='0' && c!='1') : ((c<'0'||c>'9') && c!='A'))return;
        }
        Guard guard;
        for(int i=0;i<8;i++)if(!(dirty&(1u<<(21+i))))mixState[i]=msg[i+1];
        return;
    }
    if(msg.size()==3 && msg[0]=='C' && msg[1]>='0' && msg[1]<='2' && (msg[2]=='0'||msg[2]=='1')){
        Guard guard;
        detected=msg[2]=='1';
        if(!(dirty&modeMask))values=(values&all)|(unsigned(msg[1]-'0')<<switchCount);
        return;
    }
    if((msg.size()!=switchCount+1 && msg.size()!=switchCount) || msg[0]!='R')return;
    unsigned bits=0;
    for(unsigned i=0;i+1<msg.size();i++){
        if(msg[i+1]=='1')bits|=1u<<i;
        else if(msg[i+1]!='0')return;
    }
    {
        Guard guard;
        values=(values&(dirty|modeMask))|(bits&~dirty);
        if(attached)return;
    }
    if(api->register_hud(api->ctx,render,nullptr,&hud)!=VISE_OK){
        logf(VISE_LOG_WARN,"Redline pause drawing unavailable; keeping Extensions");
        return;
    }
    vise_pause_entry_desc_v1 entry{};
    entry.size=VISE_PAUSE_ENTRY_DESC_V15_SIZE; // zero flags: VISE's shared list
    entry.label={"Redline Suite",13};
    entry.on_select=selectPage;
    entry.on_command=command;
    auto result=api->register_pause_entry(api->ctx,&entry,&row);
    if(result!=VISE_OK){
        api->unregister_hud(api->ctx,hud);hud={};row={};
        logf(VISE_LOG_WARN,"Redline pause registration refused (%d); keeping Extensions",int(result));
        return;
    }
    { Guard guard; attached=true; }
    logf(VISE_LOG_INFO,"VISE Plugins > Redline Suite registered");
}
void init(const vise_host_api_v1* h){
    if(h->size<offsetof(vise_host_api_v1,return_to_pause_entry)+sizeof(void*) ||
       !h->register_pause_entry || !h->unregister_pause_entry || !h->set_pause_page_active ||
       !h->return_to_pause_entry || !h->register_hud || !h->unregister_hud ||
       !h->emit_event || !h->subscribe_event || !h->unsubscribe_event)return;
    api=h;
    if(g.host.subscribe_event("redline.panel",state,nullptr,&subscription)!=VISE_OK)
        logf(VISE_LOG_WARN,"Redline pause link unavailable; keeping Extensions");
}
void shutdown(){
    if(vise_handle_valid(subscription))g.host.unsubscribe_event(subscription);
    subscription={};
    unmount();
    api=nullptr;
}
void tick(){
    if(!attached)return;
    if(!active.load() && sonySeen.load()){
        const unsigned used=sonySeen.exchange(0);
        logf(VISE_LOG_INFO,"Redline PlayStation menu input: move=%d select=%d back=%d",
             int((used&15)!=0),int((used&Accept)!=0),int((used&Back)!=0));
    }
    if(active.load()){
        vise::NativeCall flags,clock;
        const bool paused=ok(kPauseFlags,flags) && (flags.return_i32()&3);
        int32_t stamp=!paused && ok(kTimer,clock)?clock.return_i32():0;
        Guard guard;
        if(!active.load())return;
        if(!stamp)advances=0;
        else if(lastTime && stamp!=lastTime)advances++;
        lastTime=stamp;
        // An external unpause can bypass Back. Never keep a page in gameplay.
        if(advances>=2 && GetTickCount64()-opened>=220)closePage(false);
        else return;
    }
    if(!pending.load() || !TryAcquireSRWLockExclusive(&mutex))return;
    unsigned mask=active.load()?0:dirty, snapshot=values;
    char volume[]={'"',masterLevel,'"',0};
    char levels[]="\"........\"";
    const unsigned edited=mask&mixMask;
    for(int i=0;i<8;i++)if(edited&(1u<<(21+i)))levels[i+1]=mixState[i];
    dirty&=~mask;
    pending.store(dirty!=0);
    ReleaseSRWLockExclusive(&mutex);
    if(mask&levelMask){
        if(g.host.emit_event("redline.editlevel",volume)!=VISE_OK){
            Guard guard;dirty|=levelMask;pending.store(true);
        }
        mask&=~levelMask;
    }
    if(edited && g.host.emit_event("redline.editmix",levels)!=VISE_OK){
        Guard guard;dirty|=edited;pending.store(true);
    }
    mask&=~mixMask;
    if(!mask)return;
    char storage[]="\"C0...................\"";
    static_assert(sizeof(storage)==switchCount+5);
    char* msg=storage;
    if(mask&modeMask){storage[2]=char('0'+(snapshot>>switchCount));}
    else {msg+=2;msg[0]='"';}
    const int offset=(mask&modeMask)?3:1;
    for(unsigned i=0;i<switchCount;i++)if(mask&(1u<<i))msg[i+offset]=(snapshot&(1u<<i))?'1':'0';
    if(g.host.emit_event("redline.edit",msg)!=VISE_OK){
        Guard guard;dirty|=mask;pending.store(true);
    }
}
} // namespace panel
