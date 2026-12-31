// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// Spool - turbo and supercharger sound for GTA VI 1.0.2.1 (offline story mode). Native audio renderer for Overrun downshifts.
// Copyright (C) 2026 ywsav.
//
// The game thread only reads a few values each tick. The sound is made on the audio thread, and the audio device is
// opened on a thread of its own, so nothing here can hold up a frame. No game code or file is changed.
#include <vise.hpp>

#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <xinput.h>
#include <mmsystem.h>
#include <objbase.h>
#include <xaudio2.h>

#include <atomic>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>

#include "suite_volume.hpp"
#include "cars.hpp"
#include "redline_i18n.hpp"

#define SPOOL_VERSION "0.35-blend.2"

namespace {
namespace panel { void discoverSony(); }
using namespace spool;
constexpr uint16_t kMinHostMinor = 5;
// Natives of 1.0.2.1
constexpr uint64_t kPlayerPed = 0x6471F11FF69D8A77, kPedVehicle = 0xE5D157829F6B52FE, kSeatPed = 0x8F49AC9944BF22DD, kRpm = 0xC69FD0AC27EBDCDC,
                   kSpeed = 0x5ACC207E04945AEF, kModel = 0x6DEF2C9A2589560C, kCoords = 0x6C660BB25792A0F9, kModItem = 0x5F92584040AFFA8B,
                   kControl = 0xACD84A9C13C36472, kCamPos = 0xF467A691A6ACDFDF, kCamRot = 0xA7D6A859FDAD2D4A, kFirstPerson = 0x6BA55EF6A2A154F5,
                   kTimer = 0x582C0998B0981713, kFaded = 0x20D007B80AB8D37F;
// MISC::_GET_PAUSE_STATE_FLAGS () -> i32, matching EngineTone 0.5.
constexpr uint64_t kPauseFlags = 0x720E1FEEB8C2F549;
constexpr uint64_t kDoorAngle = 0x098A5D55219FEBD4;
constexpr uint64_t kAllWindowsIntact = 0x5BC35F59B5296BF2;
constexpr uint32_t kGas = 0x5B9FD4E2, kBrake = 0x6E1F639B, kHandbrake = 0x65D24C98;
constexpr uint32_t kSlotEngine = 0x1324C9DA, kSlotInduction = 0xDA2AA669, kSlotIntake = 0xBA5DEDEE;

struct Settings {
    Levels lv;
    bool on = true, factory = true;
    std::string lang;
    std::map<uint64_t, int> cars;  // -1: never
};

struct State {
    vise::Host host{nullptr};
    vise_handle_t tick{}, modeSub{}, redSub{};
    std::atomic<unsigned> suite{31}, trims{0xAAAA};
    std::atomic<uint64_t> nitrousUntil{0};
    std::atomic<uint32_t> nitrousCar{0};
    std::atomic<uint64_t> quietUntil{0};
    bool armed=false, hello=true, announce=true;
    uint64_t announced=0;
    std::atomic<uint64_t> lastMatch{0};
    HANDLE once = nullptr, worker = nullptr, stop = nullptr;
    SRWLOCK lock = SRWLOCK_INIT;  // guards the next three
    Input shared;
    Settings set;
    uint64_t shared_at = 0;
    std::atomic<int> blowoffs{0}, flutters{0}, late{0}, set_no{0};
    std::atomic<float> shaft{0}, peak{0};
    std::atomic<bool> sounding{false};
    wchar_t ini[MAX_PATH]{};
    // game thread only
    vise::NativeHandle veh{};
    uint64_t model = 0, look_at = 0, report_at = 0, timer_at = 0, glass_at = 0;
    uint32_t items[4]{};
    uint64_t followUntil=0;
    int outlets[2]{}, outletCount=0;
    int motorBone=-1;
    int kind = 0, seen_set = 0;
    int32_t timer = 0;
    bool told = false, inside_said = false;
    float tick_worst = 0, tick_sum = 0;
    int ticks = 0, fails = 0;
    std::map<uint64_t, float> redline;
};
State g;

void logf(vise_log_level_t level, const char* f, ...) {
    char b[500];
    va_list v;
    va_start(v, f);
    vsnprintf(b, sizeof(b), f, v);
    va_end(v);
    g.host.log(level, std::string("[Spool] ") + b);
}

// ---- settings: read on the worker thread, again whenever the file changes ----
Settings read_settings() {
    Settings s;
    s.lv.volume = 0.8f;
    HANDLE h = CreateFileW(g.ini, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr, OPEN_EXISTING, 0, nullptr);
    if (h == INVALID_HANDLE_VALUE) return s;
    std::string t(65536, '\0');
    DWORD got = 0;
    if (!ReadFile(h, t.data(), static_cast<DWORD>(t.size()), &got, nullptr)) got = 0;
    CloseHandle(h);
    t.resize(got);
    std::string section;
    size_t at = 0;
    while (at < t.size()) {
        size_t end = t.find('\n', at);
        if (end == std::string::npos) end = t.size();
        std::string l = t.substr(at, end - at);
        at = end + 1;
        l = l.substr(0, l.find(';'));
        std::string c;
        for (char ch : l) if (ch > ' ') c += (ch >= 'A' && ch <= 'Z') ? static_cast<char>(ch + 32) : ch;
        if (c.empty()) continue;
        if (c[0] == '[') { section = c; continue; }
        const size_t eq = c.find('=');
        if (eq == std::string::npos) continue;
        const std::string k = c.substr(0, eq), v = c.substr(eq + 1);
        if (section == "[cars]") {
            const int kind = v == "turbo" ? 1 : v == "twinturbo" ? 2 : v == "diesel" ? 3 : v == "supercharger" ? 4 : v == "roots" ? 5 : v == "centrifugal" ? 6 : v == "off" ? -1 : 0;
            if (kind) s.cars[model_key(k)] = kind;
            continue;
        }
        if ((section.empty() || section == "[sound]" || section == "[language]") && (k == "language" || k == "lang")) {
            s.lang = redline_i18n::parse_ini_language(v);
            continue;
        }
        const float x = std::clamp(static_cast<float>(atof(v.c_str())), 0.f, 4.f);
        if (!std::isfinite(x)) continue;
        if (k == "enabled") s.on = x > 0;
        else if (k == "factorycars") s.factory = x > 0;
        else if (k == "volume") s.lv.volume = 0.8f * x;
        else if (k == "superchargerwhine") s.lv.whine = x;
        else if (k == "turbowhistle") s.lv.whistle = x;
        else if (k == "airrush") s.lv.whoosh = x;
        else if (k == "blowoff") s.lv.blowoff = x;
        else if (k == "flutter") s.lv.flutter = x;
        else if (k == "flutterpitch") s.lv.flutterPitch = std::clamp(x, 0.65f, 1.45f);
        else if (k == "flutterair") s.lv.flutterAir = std::min(2.f, x);
        else if (k == "flutterrate") s.lv.flutterRate = std::clamp(x, 0.75f, 1.5f);
        else if (k == "insidevolume") s.lv.inside = x;
        else if (k == "insidemuffle") s.lv.inside_hz = 4000.f * std::pow(0.325f, std::min(2.f, x));  // 1 = 1300 Hz
        else if (k == "spooltime") s.lv.lag = std::max(0.3f, x);
        else if (k == "echo") s.lv.echo = x;
    }
    return s;
}

// ---- sound ----
constexpr int kFrames = 480, kBuffers = 3;
struct Player final : IXAudio2VoiceCallback, IXAudio2EngineCallback {
    const RevSource* bank = nullptr;
    Mixer mix;
    float buf[kBuffers][kFrames * 2]{};
    suite_volume::Glide glide;
    int next = 0;
    IXAudio2SourceVoice* voice = nullptr;
    std::atomic<bool> lost{false};
    uint64_t lastUpdate = 0;

    void fill() {
        if (TryAcquireSRWLockShared(&g.lock)) {
            mix.in = g.shared;
            mix.lv = g.set.lv;
            mix.suite = g.suite.load(std::memory_order_relaxed);
            mix.trims = g.trims.load(std::memory_order_relaxed);
            lastUpdate = g.shared_at;
            ReleaseSRWLockShared(&g.lock);
        } else g.late++;
        float* b = buf[next];
        const int slot = mix.in.shiftSlot;
        const auto* nextSource = slot >= 0 && slot < loopCount && bank[slot].frames ? &bank[slot] : nullptr;
        if (mix.rev.source != nextSource) {
            mix.direct.active=false;
            mix.room.reset();
            mix.rev = RevMatch{};
            mix.rev.source = nextSource;
        }
        const int before = mix.rev.events;
        // Keep checking age even if the shared lock was busy. The watchdog
        // covers menus which suspend all game ticks before we see the flags.
        const auto now=GetTickCount64();
        const bool mute = !mix.in.running || lastUpdate<g.quietUntil.load(std::memory_order_acquire) || now-lastUpdate >= 180;
        mix.nosRequest=!mute && now<g.nitrousUntil.load(std::memory_order_acquire)
          && mix.in.car==g.nitrousCar.load(std::memory_order_relaxed);
        mix.renderDevice(b, kFrames, mute);
        glide.apply(b,kFrames);
        if (!mute && mix.rev.events > before && nextSource) {
            // Publish one compact timestamp. Host events stay on the script thread.
            const auto& cfg=*nextSource->profile;
            const float peak=(nextSource->paired || cfg.car==huracanShift.car) ? mix.rev.v10.crest :
                             cfg.peak+(cfg.coastPeak-cfg.peak)*mix.rev.coast;
            const uint64_t due=GetTickCount64()+(kBuffers-1)*10+uint64_t(peak)-std::min(10,mix.rev.age);
            const unsigned event=1+slot+(mix.in.handbrake?2*loopCount:mix.in.brake<.04f?loopCount:0);
            g.lastMatch.store((due<<16)|event);
        }
        float top = 0;
        for (int i = 0; i < kFrames * 2; i++) {
            if (!std::isfinite(b[i])) {  // never send rubbish to the speakers: start clean instead
                std::memset(b, 0, sizeof(buf[0]));
                mix = Mixer{};
                break;
            }
            top = std::max(top, std::fabs(b[i]));
        }
        if (top > g.peak.load(std::memory_order_relaxed)) g.peak = top;
        g.blowoffs = mix.car.blowoffs;
        g.flutters = mix.car.flutters;
        g.shaft = mix.car.shaft;
        XAUDIO2_BUFFER x{};
        x.AudioBytes = sizeof(buf[0]);
        x.pAudioData = reinterpret_cast<const BYTE*>(b);
        next = (next + 1) % kBuffers;
        if (FAILED(voice->SubmitSourceBuffer(&x))) lost = true;
    }
    void STDMETHODCALLTYPE OnBufferEnd(void*) noexcept override { if (!lost) fill(); }
    void STDMETHODCALLTYPE OnVoiceProcessingPassStart(UINT32) noexcept override {}
    void STDMETHODCALLTYPE OnVoiceProcessingPassEnd() noexcept override {}
    void STDMETHODCALLTYPE OnStreamEnd() noexcept override {}
    void STDMETHODCALLTYPE OnBufferStart(void*) noexcept override {}
    void STDMETHODCALLTYPE OnLoopEnd(void*) noexcept override {}
    void STDMETHODCALLTYPE OnVoiceError(void*, HRESULT) noexcept override { lost = true; }
    void STDMETHODCALLTYPE OnProcessingPassStart() noexcept override {}
    void STDMETHODCALLTYPE OnProcessingPassEnd() noexcept override {}
    void STDMETHODCALLTYPE OnCriticalError(HRESULT) noexcept override { lost = true; }
};

// Plays until the device goes away or the plugin stops. Gives the step that failed, or nullptr.
const char* play(Player& p) {
    using Create = HRESULT(WINAPI*)(IXAudio2**, UINT32, XAUDIO2_PROCESSOR);
    const HMODULE dll = LoadLibraryExW(L"xaudio2_9.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
    const auto create = dll ? reinterpret_cast<Create>(reinterpret_cast<void*>(GetProcAddress(dll, "XAudio2Create"))) : nullptr;
    if (!create) return "xaudio2_9.dll is missing";
    IXAudio2* engine = nullptr;
    IXAudio2MasteringVoice* master = nullptr;
    const char* failed = nullptr;
    WAVEFORMATEX f{};
    f.wFormatTag = WAVE_FORMAT_IEEE_FLOAT;
    f.nChannels = 2;
    f.nSamplesPerSec = 48000;
    f.wBitsPerSample = 32;
    f.nBlockAlign = 8;
    f.nAvgBytesPerSec = 384000;
    if (FAILED(create(&engine, 0, XAUDIO2_DEFAULT_PROCESSOR)) || !engine) return "no audio engine";
    (void)engine->RegisterForCallbacks(&p);
    if (FAILED(engine->CreateMasteringVoice(&master, 2, 48000))) failed = "no audio device";
    else if (FAILED(engine->CreateSourceVoice(&p.voice, &f, 0, 1.0f, &p))) failed = "no voice";
    else {
        for (int i = 0; i < kBuffers; i++) p.fill();
        if (FAILED(p.voice->Start(0))) failed = "the voice did not start";
        else {
            g.sounding = true;
            FILETIME seen{};
            WIN32_FILE_ATTRIBUTE_DATA a{};
            if (GetFileAttributesExW(g.ini, GetFileExInfoStandard, &a)) seen = a.ftLastWriteTime;
            while (!p.lost && WaitForSingleObject(g.stop, 1000) == WAIT_TIMEOUT) {
                panel::discoverSony();
                if (!GetFileAttributesExW(g.ini, GetFileExInfoStandard, &a) || !CompareFileTime(&a.ftLastWriteTime, &seen)) {
                    redline_i18n::poll_vise_menu_only(g.ini);
                    continue;
                }
                seen = a.ftLastWriteTime;
                Settings s = read_settings();
                redline_i18n::poll_host_sources(g.ini, s.lang, false);
                AcquireSRWLockExclusive(&g.lock);
                g.set = std::move(s);
                ReleaseSRWLockExclusive(&g.lock);
                g.set_no++;
            }
            g.sounding = false;
        }
    }
    // Destroying a voice waits for its callback, so nothing runs in this module afterwards.
    if (p.voice) (void)p.voice->Stop(0), p.voice->DestroyVoice();
    p.voice = nullptr;
    if (master) master->DestroyVoice();
    engine->UnregisterForCallbacks(&p);
    engine->StopEngine();
    engine->Release();
    return failed;
}
// Read the installed engine layer once, before opening the audio endpoint.
// Ignore missing files and unknown WAV layouts rather than playing a fallback.
bool readLoop(RevSource& source, const ShiftLoop& loop, bool running=false) {
    std::wstring path(g.ini);
    path.resize(path.find_last_of(L"\\/"));
    path += L"\\..\\scripts\\EngineToneAudio\\";
    path += loop.file;
    FILE* file = _wfopen(path.c_str(), L"rb");
    if (!file) return false;
    unsigned char header[44]{};
    int16_t samples[RevSource::count];
    auto number = [&](int at) {
        uint32_t result;
        std::memcpy(&result,header+at,sizeof result);
        return result;
    };
    const bool ok = fread(header,1,44,file)==44 && !memcmp(header,"RIFF",4)
        && !memcmp(header+8,"WAVEfmt ",8) && number(16)==16 && number(20)==0x00010001
        && number(24)==48000 && number(32)==0x00100002 && !memcmp(header+36,"data",4)
        && number(40)>=64000 && number(40)<=sizeof samples && !(number(40)&1)
        && fread(samples,1,number(40),file)==number(40);
    fclose(file);
    return ok && source.prepare(samples,int(number(40)/2),loop.profile,running);
}
#include "inventory.hpp"
DWORD WINAPI worker(void*) {
    const HRESULT com = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
    constexpr int pilotSlots=6;
    auto* bank = new RevSource[loopCount+pilotSlots+5];
    int pilot=0,found=0;
    int ready = 0;
    for (int i=0;i<loopCount;++i) {
        if (readLoop(bank[i],shiftLoops[i])) ++ready;
        else logf(VISE_LOG_WARN,"%s rev-match: loop %d unavailable",shiftLoops[i].profile->label,i);
    }
    // Read once at startup, never on the game thread. One voice per shift.
    for(int i=0;i<loopCount;++i){
        if(shiftLoops[i].profile!=&huracanShift || !bank[i].frames)continue;
        std::wstring mid(shiftLoops[i].file);
        auto pos=mid.rfind(L"out_mid.wav");
        if(pos==std::wstring::npos)continue;
        for(int c=0;c<2 && pilot<pilotSlots;++c){
            std::wstring file=mid.substr(0,pos)+(c?L"in_load.wav":L"out_load.wav");
            RevSource& tone=bank[loopCount+pilot++];
            if(readLoop(tone,{&huracanShift,file.c_str()},true)){
                bank[i].running[c]=&tone;++found;
            }
        }
    }
    logf(found==pilotSlots?VISE_LOG_INFO:VISE_LOG_WARN,"Tempesta: %d/%d matched engine sources, missing views use prior mid",found,pilotSlots);
    // Load one shared Tempesta transition set for every trim.
    // Preserve the original setup if any imported transition is unavailable.
    const int race=shiftSlot(0xC5DFEB180225A12AULL,0x148AAC1Eu,4);
    auto* rst=bank+loopCount+pilotSlots;
    int readyRst=0;
    for(int k=0;k<5;++k){
        auto file=L"huracan_rst_"+std::to_wstring(TempestaShift::rpmBank[k])+L".wav";
        if(readLoop(rst[k],{&huracanShift,file.c_str()},true) && rst[k].frames==42240)++readyRst;
    }
    if(readyRst==5 && race>=0 && race<loopCount && bank[race].profile==&huracanShift)bank[race].recorded=rst;
    logf(readyRst==5?VISE_LOG_INFO:VISE_LOG_WARN,"Tempesta RST race exhaust: %d/5 transitions loaded",readyRst);
    pairshift::Bank pairs[5+std::size(pairshift::fleet::defs)];
    for(int i=0;i<5;++i){
        // The Elegy uses the same RB26 pull and coast as Motion.
        const auto* cfg=i>=3?&demonShift:i==2?&carreraShift:i?&rb26Shift:&aventadorShift;
        int slot=i==4?shiftSlot(0x1E4C5B339626C217ULL,0xE6345A8E,4):i==3?shiftSlot(0x1E4C5B339626C217ULL,0x24C64F26,4):i==2?shiftSlot(0xF061C09618DF81F2ULL,0x4B78B8B3,4):i?shiftSlot(0xD3A19CECE719C563ULL,0x11B61978,2):shiftSlot(0xB6D4DCD1E5ACCBE0ULL,0x18AE793F,4);
        std::wstring path(g.ini);
        path.resize(path.find_last_of(L"\\/"));
        path+=L"\\..\\scripts\\EngineToneAudio\\";
        path+=i==4?L"demonb_rst_run4.bin":i==3?L"demon_rst_run4.bin":i==2?L"carrera_rst_run4.bin":i?L"rb26_oflu9.bin":L"aventador_rst_run4.bin";
        const bool ok=slot>=0 && slot<loopCount && bank[slot].frames && bank[slot].profile==cfg &&
                      pairs[i].load(_wfopen(path.c_str(),L"rb"),i);
        if(ok)bank[slot].paired=&pairs[i];
        logf(ok?VISE_LOG_INFO:VISE_LOG_WARN,"%s slot %d: %s",cfg->label,slot,
               ok?(i==4?"Sash Demon pull and coast ready":i==3?"HEMI pull and coast ready":i==2?"992 GT3 RS pull and coast ready":i?"OFLU pull and coast ready":"SVJ 63 pull and coast ready"):"bank missing or invalid, using original shift");
    }
    static_assert(loopCount==247+std::size(pairshift::fleet::defs));
    for(int i=0;i<int(std::size(pairshift::fleet::defs));++i){
        if(!(i==0 || i==1 || i==3 || i==4 || i==8 || i==9 || i==13))continue;
        int slot=247+i;
        std::wstring path(g.ini);
        path.resize(path.find_last_of(L"\\/"));
        path+=L"\\..\\scripts\\EngineToneAudio\\";
        path+=pairshift::fleet::defs[i].file;
        const bool ok=bank[slot].frames && pairs[5+i].load(_wfopen(path.c_str(),L"rb"),5+i);
        if(ok)bank[slot].paired=&pairs[5+i];
        logf(ok?VISE_LOG_INFO:VISE_LOG_WARN,"%s slot %d: %s",shiftLoops[slot].profile->label,slot,ok?"pull and coast ready":"bank missing or invalid, using original shift");
    }
    logf(VISE_LOG_INFO,"rev-match: %d/%d EngineTone loops ready",ready,loopCount);
    inventory::inspect(g.ini);
    bool told = false;
    do {
        panel::discoverSony();
        auto* p = new Player;
        p->bank = bank;
        const char* failed = play(*p);
        delete p;
        if (failed && !told) logf(VISE_LOG_WARN, "no sound yet: %s. Trying again every 3 seconds", failed);
        told = failed != nullptr;
    } while (WaitForSingleObject(g.stop, 3000) == WAIT_TIMEOUT);
    delete[] bank;
    if (SUCCEEDED(com)) CoUninitialize();
    return 0;
}

// ---- game thread ----
bool ok(uint64_t n, vise::NativeCall& c) { return g.host.invoke_native(n, c) == VISE_OK; }
bool valid(vise::NativeHandle h) { return h.lo || h.hi; }
bool same(vise::NativeHandle a, vise::NativeHandle b) { return a.lo == b.lo && a.hi == b.hi; }
float control(uint32_t which) {
    vise::NativeCall c;
    c.push_i32(0);
    c.push_u32(which);
    const float v = ok(kControl, c) ? c.return_f32() : 0;
    return std::isfinite(v) ? clamp01(v) : 0;
}
uint32_t item(uint32_t slot) {
    vise::NativeCall c;
    c.push_handle(g.veh);
    c.push_u32(slot);
    return ok(kModItem, c) ? c.return_u32() : 0;
}
int engine_stage(uint32_t i) {
    // Filled from the game's own part list: engine upgrades of level 1 to 4.
    static constexpr struct { uint32_t item; int stage; } kStages[] = {
#include "stages.inc"
    };
    for (const auto& s : kStages) if (s.item == i) return s.stage;
    return 0;
}
constexpr const char* kNames[] = {"none", "turbo", "twin turbo", "diesel turbo", "supercharger", "blower", "centrifugal supercharger"};

// Fitted generic induction parts must not add combustion audio to electric vehicles.
// The Vivanite retains real hybrid combustion and explicit user INI overrides still win.
bool electricOnly(uint64_t model) {
    static const uint64_t ids[]={model_key("raiden"),model_key("neon"),model_key("caddy"),
        model_key("caddy2"),model_key("mobilityscooter"),model_key("eboost"),model_key("erode")};
    for(auto id:ids) if(id==model)return true;
    return false;
}
// Twice a second: which car this is and what is bolted to it.
void look(const Settings& set, Input& in) {
    vise::NativeCall c;
    c.push_handle(g.veh);
    const uint64_t model = ok(kModel, c) ? c.return_u64() : 0;
    const uint32_t eng = item(kSlotEngine), ind = item(kSlotInduction), air = item(kSlotIntake);
    const uint32_t tip = shiftSlot(model,0,0,true)>=0 ? item(0x80116E55) : 0;
    if (model == g.model && eng == g.items[0] && ind == g.items[1] && air == g.items[2] && tip == g.items[3] && g.seen_set == g.set_no) return;
    g.seen_set = g.set_no;
    g.model = model;
    g.items[0] = eng, g.items[1] = ind, g.items[2] = air;
    g.items[3] = tip;
    Kind k = part_kind(ind);
    const char* why = "part";
    if (k == Kind::None) k = part_kind(air);
    // The two matching upgraded Gauntlet intake covers share one Demon voice.
    // Leave stock, unknown induction parts and explicit boost selections alone.
    if (model == 0x1E4C5B339626C217ULL && ind == 0 && k == Kind::None &&
        (air == 0x3247E299 || air == 0x24164636)) {
        k = Kind::Screw;
        why = "Demon intake";
    }
    // No automatic Carrera twin-turbo overlay on the GT3 RS running profile.
    // Fitted induction and explicit per-car overrides keep priority.
    const bool gt3rs = model==0xF061C09618DF81F2ULL;
    if (k == Kind::None && set.factory && !gt3rs)
        for (const Factory& f : kFactory)
            if (model_key(f.name) == model) k = f.kind, why = "factory";
    if(k!=Kind::None && electricOnly(model)) k=Kind::None;
    const auto overrideIt = set.cars.find(model);
    const bool disabled = overrideIt != set.cars.end() && overrideIt->second < 0;
    if (overrideIt != set.cars.end()) k = disabled ? Kind::None : static_cast<Kind>(overrideIt->second), why = "Spool.ini";
    g.kind = set.on ? static_cast<int>(k) : 0;
    in.kind = g.kind;
    in.stage = engine_stage(eng);
    in.car = carKey(model);
    in.demonRace = model==0x1E4C5B339626C217ULL;
    in.shiftSlot = set.on && !disabled ? shiftSlot(model,tip,in.stage) : -1;
    // Cache the same two distinct outlets used by Overrun, including side exits.
    g.outletCount=0;
    g.motorBone=-1;
    if(in.kind>=int(Kind::Turbo) && in.kind<=int(Kind::Centrifugal)){
        // Prefer an explicitly modeled blower, then the actual engine.
        const uint32_t part=is_turbo(k)?0x63CB9F3Eu:0x6285318Fu;
        for(uint32_t h:{part,0x1324C9DAu,0x79625EC4u,0x116664B1u}){
            c.reset();c.push_handle(g.veh);c.push_u32(h);
            if(ok(0x3893EDB145357016ULL,c) && c.return_i32()>0){g.motorBone=c.return_i32();break;}
        }
        logf(VISE_LOG_INFO,"induction position anchor %d",g.motorBone);
    }
    if (in.shiftSlot>=0 && tip) {
        for (uint32_t h : {0x80116E55u,0xA3779B7Du,0xB5A13FD0u,0xFEE4D256u,0x111776BBu}) {
            c.reset(); c.push_handle(g.veh); c.push_u32(h);
            if (!ok(0x3893EDB145357016ULL,c)) continue;
            const int idx=c.return_i32();
            if (idx<0 || (g.outletCount && idx==g.outlets[0])) continue;
            g.outlets[g.outletCount++]=idx;
            if (g.outletCount==2) break;
        }
        logf(VISE_LOG_INFO,"rev-match: %d exhaust anchors",g.outletCount);
    }
    if (in.shiftSlot >= 0)
        logf(VISE_LOG_INFO,"%s rev-match: selected loop %d",shiftLoops[in.shiftSlot].profile->label,in.shiftSlot);
    logf(VISE_LOG_INFO, "car %016llX: %s%s%s%s, engine level %d (parts: engine %08X, induction %08X, intake %08X)", static_cast<unsigned long long>(model),
         set.on ? kNames[g.kind] : "switched off", g.kind ? " (" : "", g.kind ? why : "", g.kind ? ")" : "", in.stage, eng, ind, air);
}

void silence() {
    g.nitrousUntil.store(0);
    AcquireSRWLockExclusive(&g.lock);
    g.shared.running = false;
    g.shared.gas = 0;
    g.shared_at = GetTickCount64();
    ReleaseSRWLockExclusive(&g.lock);
}

void read_game() {
    vise::NativeCall c;
    if (!ok(kPlayerPed, c)) return void(g.fails++);
    const vise::NativeHandle me = c.return_handle();
    vise::NativeHandle car{};
    if (valid(me)) {
        c.reset();
        c.push_handle(me);
        c.push_bool(false);
        if (ok(kPedVehicle, c)) car = c.return_handle();
    }
    if (valid(car)) {
        c.reset();
        c.push_handle(car);
        c.push_i32(-1);
        if (!ok(kSeatPed, c) || !same(c.return_handle(), me)) car = {};
    }
    if (!valid(car)) {
        if (valid(g.veh)) g.veh = {}, g.model = 0, silence();
        return;
    }
    const uint64_t now = GetTickCount64();
    c.reset();
    if (ok(kPauseFlags, c) && (c.return_i32() & 3)) return silence();
    static bool seenGlass=false, doorOpen=false, openAir=false;
    static Input in;
    if (!same(car, g.veh)) {
        g.nitrousUntil.store(0);
        g.veh = car;
        g.look_at = g.glass_at = g.model = 0;
        in.hasOutlet=false;
        seenGlass=doorOpen=in.gap=openAir=false;
        in.windowsIntact = false;
    }
    if (now >= g.look_at) {
        g.look_at = now + 500;
        Settings set;
        AcquireSRWLockShared(&g.lock);
        set = g.set;
        ReleaseSRWLockShared(&g.lock);
        look(set, in);
        static const uint64_t air[] = {model_key("bandito"),model_key("fcr"),model_key("alvinov1"),model_key("carbonrs"),model_key("sovereign107"),model_key("sanchez"),model_key("blazer4"),model_key("manchez")};
        openAir=false;
        for(auto key:air) if(key==g.model) {openAir=true; break;}
    }
    if (!g.kind && in.shiftSlot < 0) return silence();

    c.reset();
    c.push_handle(car);
    in.rpm = ok(kRpm, c) ? c.return_f32() : 0;
    if (!std::isfinite(in.rpm) || in.rpm < 0 || in.rpm > 20000) in.rpm = 0;
    c.reset();
    c.push_handle(car);
    in.speed = ok(kSpeed, c) ? c.return_f32() : 0;
    if (!std::isfinite(in.speed)) in.speed = 0;
    in.gas = control(kGas);
    const bool blower = blowerFor(static_cast<Kind>(in.kind), in.car) != Blower::Other;
    const bool launchPossible = in.speed < 4 && in.gas > 0.5f;
    const bool monitorBrake = blower || in.shiftSlot >= 0;
    in.handbrake = (monitorBrake || launchPossible) && control(kHandbrake) > 0.5f;
    in.brake = monitorBrake ? control(kBrake) : 0.f;
    in.launch = launchPossible && in.handbrake;
    float& red = g.redline[g.model];
    if (red < 1) red = in.kind == static_cast<int>(Kind::Diesel) ? 3500.f : 6300.f;
    red = std::max(red, std::min(in.rpm, 10500.f));
    in.redline = red;

    // Stopped game clock: the pause menu. Faded out: loading.
    c.reset();
    const int32_t timer = ok(kTimer, c) ? c.return_i32() : 0;
    if (timer != g.timer || !timer) g.timer = timer, g.timer_at = now;
    c.reset();
    const bool faded = ok(kFaded, c) && (c.return_u32() & 0xFF);
    in.running = in.rpm > 150 && now - g.timer_at < 100 && !faded;
    if (!in.running) in.gas = 0;

    c.reset();
    in.inside = ok(kFirstPerson, c) && (c.return_u32() & 0xFF);
    in.cruiseWhine=lightCruise(in,[car](uint64_t axis) {
        vise::NativeCall q;
        uint64_t slot=0;
        q.push_handle(car); q.push_u64(axis); q.push_u64(reinterpret_cast<uintptr_t>(&slot));
        if (!ok(0x2FB102F52A8CC950ULL,q) || !(q.return_u32()&0xff)) return -1.f;
        float value;
        std::memcpy(&value,&slot,sizeof(value));
        return value;
    });
    if (!in.inside || !in.kind || (openAir && !is_turbo(static_cast<Kind>(in.kind)))) {
        doorOpen = in.gap = in.windowsIntact = false;
        g.glass_at = 0;
    } else if (now >= g.glass_at) {
        c.reset(); c.push_handle(car);
        const bool validGlass = ok(kAllWindowsIntact,c);
        in.windowsIntact = validGlass && (c.return_u32() & 0xFF);
        if (in.windowsIntact) seenGlass=true;
        if (!openAir) {
            float angle=0.f;
            bool validDoors=true;
            for(int side=0;side<2;++side) {
                c.reset(); c.push_handle(car); c.push_i32(side);
                const float a=ok(kDoorAngle,c) ? c.return_f32() : -1.f;
                if (!(a>=0.f && a<=1.01f)) validDoors=false;
                else angle=std::max(angle,a);
            }
            doorOpen=validDoors && (angle>=.28f || (doorOpen && angle>.08f));
        }
        const bool gap=!openAir && (doorOpen || (validGlass && seenGlass && !in.windowsIntact));
        if(!g.glass_at || gap!=in.gap)
            logf(VISE_LOG_INFO,"cabin opening: %s",gap ? (doorOpen ? "door" : "glass") : "baseline");
        in.gap=gap;
        g.glass_at=now+250;
    }
    // Keep the last exterior position during the cabin crossfade. Inside, the mix is centered.
    in.motorL=in.motorR=0;
    if (!in.inside) {
        in.hasOutlet=false;
        vise::Vec3 at{}, cam{}, rot{};
        c.reset();
        c.push_handle(car);
        c.push_bool(true);
        bool placed = ok(kCoords, c);
        if (placed) at = c.return_vec3();
        c.reset();
        placed = placed && ok(kCamPos, c);
        if (placed) cam = c.return_vec3();
        c.reset();
        c.push_i32(2);
        placed = placed && ok(kCamRot, c);
        if (placed) rot = c.return_vec3();
        const float dx = at.x - cam.x, dy = at.y - cam.y, dz = at.z - cam.z, d = std::sqrt(dx * dx + dy * dy + dz * dz);
        if (placed && std::isfinite(d) && std::isfinite(rot.z)) {
            // GTA VI 1.0.2.1 reports radians, as used by VISE audio.listener.
            const float yaw = rot.z, side = d > 0.5f ? (dx * std::cos(yaw) + dy * std::sin(yaw)) / d : 0;
            const float loud = 6.f / std::max(6.f, d), pan = std::clamp(side * 0.6f, -0.6f, 0.6f);
            in.gain_l = loud * std::cos((pan + 1) * kPi / 4);
            in.gain_r = loud * std::sin((pan + 1) * kPi / 4);
            if(in.running&&g.motorBone>0){
                c.reset();c.push_handle(car);c.push_i32(g.motorBone);
                if(ok(0xCB97E35A7D305AF1ULL,c)){
                    auto p=c.return_vec3();
                    if(p.x||p.y||p.z)
                        positionInduction(in,dx,dy,dz,p.x-at.x,p.y-at.y,p.z-at.z,yaw);
                }
            }
            // Calculate a single acoustic center, never two copies of the PCM.
            // Reject invalid transforms and keep the original camera fallback.
            if (in.running && g.outletCount && ((g.armed && (in.gas<.35f || in.brake>.05f || now<g.followUntil)) || now<g.nitrousUntil.load())) {
                float sx=0,sy=0,sz=0; int count=0;
                for (int j=0;j<g.outletCount;j++) {
                    c.reset(); c.push_handle(car); c.push_i32(g.outlets[j]);
                    if (!ok(0xCB97E35A7D305AF1ULL,c)) continue;
                    auto pos=c.return_vec3();
                    float x=pos.x-at.x,y=pos.y-at.y,z=pos.z-at.z;
                    if (!(x*x+y*y+z*z<100.f) || (!pos.x && !pos.y && !pos.z)) continue;
                    sx+=x; sy+=y; sz+=z; ++count;
                }
                if (count) {
                    const float x=dx+sx/count,y=dy+sy/count,z=dz+sz/count;
                    const float dist=std::sqrt(x*x+y*y+z*z);
                    const float sideTip=(x*std::cos(yaw)+y*std::sin(yaw))/std::max(.5f,dist);
                    const float angle=(1.f+std::clamp(sideTip*.6f,-.6f,.6f))*kPi/4;
                    const float amp=6.f/std::max(6.f,dist);
                    in.outL=amp*std::cos(angle); in.outR=amp*std::sin(angle);
                    in.hasOutlet=true;
                }
            }
            in.air = std::max(1500.f, 18000.f * std::exp(-d / 90));
        }
    }
    AcquireSRWLockExclusive(&g.lock);
    in.aggressive=g.armed;
    g.shared = in;
    g.shared_at = now;
    ReleaseSRWLockExclusive(&g.lock);
    if (in.inside != g.inside_said && in.running) g.inside_said = in.inside, logf(VISE_LOG_INFO, "camera: %s", in.inside ? "first person, muffled" : "outside, open");
}

// Overrun owns enablement and pop eligibility. Announce the active car on
// change, including after either component reloads. No events per audio sample.
#include "redline_pause.hpp"
#include "volume_request.hpp"
void VISE_CALL redline(void*,vise_str_view_t,vise_str_view_t data) {
    if(!data.data)return;
    std::string_view msg(data.data,data.len);
    if((msg.size()==2 || msg.size()==4) && suite_volume::accept(msg,false)){
        volume_request::offer();
        return;
    }
    if(msg.size()==17 || msg.size()==19)volume_request::ack(msg);
    if(msg.size()==8 && msg.front()=='"' && msg.back()=='"')msg=msg.substr(1,6);
    if(msg.size()>=3 && msg.front()=='"' && msg.back()=='"' && msg[1]=='N') msg=msg.substr(1,msg.size()-2);
    if(msg.size()==7 && msg.front()=='"' && msg.back()=='"')msg=msg.substr(1,5);
    if(msg.size()==5 && msg[0]=='V'){
        unsigned trim=0;
        for(char c:msg.substr(1)){
            if((c<'0'||c>'9') && c!='A')return;
            trim=trim*16+unsigned(c=='A'?10:c-'0');
        }
        g.trims.store(trim,std::memory_order_relaxed);
        return;
    }
    if(msg=="N0"){g.nitrousUntil.store(0);return;}
    if(msg.size()==17 && msg[0]=='N'){
        uint64_t key=0;
        for(char c:msg.substr(1)){
            if(!((c>='0'&&c<='9')||(c>='A'&&c<='F')))return;
            key=16*key+uint64_t(c<='9'?c-'0':c-'A'+10);
        }
        if(!key || g.quietUntil.load()==UINT64_MAX || electricOnly(key))return;
        g.nitrousCar.store(carKey(key),std::memory_order_relaxed);
        g.nitrousUntil.store(GetTickCount64()+240,std::memory_order_release);
        return;
    }
    // H stays silent until Redline explicitly resumes. P is the legacy pulse.
    if(msg=="H" || msg=="\"H\""){
        g.nitrousUntil.store(0);
        g.quietUntil.store(UINT64_MAX,std::memory_order_release);
        g.lastMatch.store(0);
        return;
    }
    if(msg=="R" || msg=="\"R\""){
        // Never replay a pre-map snapshot, even between two script ticks.
        uint64_t paused=UINT64_MAX;
        g.quietUntil.compare_exchange_strong(paused,GetTickCount64()+1);
        return;
    }
    if(msg=="P" || msg=="\"P\""){
        if(g.quietUntil.load()==UINT64_MAX)return;
        g.quietUntil.store(GetTickCount64()+135,std::memory_order_release);
        g.lastMatch.store(0);
        return;
    }
    if(msg.size()!=6 || msg[0]!='B')return;
    unsigned bits=0;
    for(unsigned i=0;i<5;i++){
        const char value=msg[i+1];
        if(value=='1')bits|=1u<<i;
        else if(value!='0')return;
    }
    if(!(bits&8u))g.nitrousUntil.store(0);
    g.suite.store(bits,std::memory_order_relaxed);
    inventory::request.store(true);
}
void VISE_CALL arm_shifts(void*,vise_str_view_t,vise_str_view_t payload) {
    if (!payload.data) return;
    const std::string_view mode(payload.data,payload.len);
    if (mode!="true" && mode!="false") return;
    g.armed=mode=="true";
    g.announce=true;
    if (!g.armed) g.lastMatch.store(0);
    logf(VISE_LOG_INFO,"Overrun aggressive downshifts %s",g.armed?"armed":"off");
}
void VISE_CALL on_tick(void*, double) {
    char hostLang[32];
    if (redline_i18n::take_host_broadcast_json(hostLang, sizeof hostLang)) {
        (void)g.host.emit_event("redline.lang.host", hostLang);
    }
    panel::tick();
    inventory::report();
    // Read-only presence check. Never load, patch or unload another mod.
    static uint64_t inspectAt=0;
    static bool wasThere=false;
    if(GetTickCount64()>=inspectAt || g.hello){
        inspectAt=GetTickCount64()+5000;
        bool there=GetModuleHandleW(L"Backfire.asi")!=nullptr;
        if(there||wasThere) (void)g.host.emit_event("redline.backfire",there?"true":"false");
        wasThere=there;
    }
    if (g.hello) {
        g.hello=false;
        (void)g.host.emit_event("overrun.renderer","1");
    }
    LARGE_INTEGER a, b, f;
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&a);
    if(GetTickCount64()<g.quietUntil.load(std::memory_order_acquire)){
        silence();
        g.lastMatch.store(0);
    } else read_game();
    QueryPerformanceCounter(&b);
    const float ms = static_cast<float>(static_cast<double>(b.QuadPart - a.QuadPart) * 1000.0 / static_cast<double>(f.QuadPart));
    g.tick_worst = std::max(g.tick_worst, ms);
    g.tick_sum += ms;
    g.ticks++;
    const uint64_t now = GetTickCount64();
    if (!g.told && g.sounding) g.told = true, logf(VISE_LOG_INFO, "sound is running");
    const uint64_t model=g.armed && g.shared.running && g.shared.shiftSlot>=0 ? g.model : 0;
    static uint64_t turboKey=0;
    const uint64_t air=g.shared.running && (g.kind==int(Kind::Turbo) || g.kind==int(Kind::TwinTurbo)) ? g.model : 0;
    if(g.announce || air!=turboKey) {
        turboKey=air;
        char t[32]; snprintf(t,sizeof t,"\"0X%016llX\"",(unsigned long long)air);
        (void)g.host.emit_event("redline.turboCar",t);
    }
    if (g.announce || model!=g.announced) {
        g.announce=false;
        g.announced=model;
        char key[32];
        snprintf(key,sizeof key,"\"0X%016llX\"",(unsigned long long)model);
        (void)g.host.emit_event("overrun.profile",key);
    }
    if (g.lastMatch.load()) {
        const uint64_t note=g.lastMatch.exchange(0);
        g.followUntil=GetTickCount64()+1050;
        const int event=int(note&65535)-1;
        const int slot=event%loopCount;
        const int64_t remain=int64_t(note>>16)-int64_t(now);
        if (model && slot>=0 && slot==g.shared.shiftSlot && remain>=-45 && remain<=500) {
            char msg[112];
            snprintf(msg,sizeof msg,"{\"model\":\"0X%016llX\",\"ms\":%d,\"coast\":%s}",
                (unsigned long long)model,int(std::max<int64_t>(0,remain)),event/loopCount==1?"true":"false");
            (void)g.host.emit_event("overrun.downshift",msg);
            logf(VISE_LOG_INFO,"%s rev-match: downshift blip (loop %d, %s)",shiftLoops[slot].profile->label,slot,event/loopCount==2?"handbrake":event/loopCount==1?"coast":"braking");
        }
    }
    if (now < g.report_at) return;
    if (g.report_at && g.kind) {
        logf(VISE_LOG_INFO, "%s: %d blow-offs, %d flutters, loudest %.2f, redline %.0f | game thread %.3f ms average, %.2f worst, %d ticks a second", kNames[g.kind],
             g.blowoffs.load(), g.flutters.load(), g.peak.exchange(0), g.redline[g.model], g.tick_sum / static_cast<float>(g.ticks), g.tick_worst, g.ticks / 30);
    }
    g.report_at = now + 30000;
    g.tick_worst = g.tick_sum = 0;
    g.ticks = 0;
}

void find_ini() {
    HMODULE me = nullptr;
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, reinterpret_cast<LPCWSTR>(&find_ini), &me);
    wchar_t p[MAX_PATH]{};
    GetModuleFileNameW(me, p, MAX_PATH - 1);
    std::wstring s(p);
    s = s.substr(0, s.find_last_of(L"\\/"));
    if (const size_t cut = s.find_last_of(L"\\/"); cut != std::wstring::npos && s.substr(cut + 1) == L".vise-hot") s = s.substr(0, cut);
    volume_request::begin(s);
    s += L"\\Spool.ini";
    wcsncpy(g.ini, s.c_str(), MAX_PATH - 1);
}
void release() {
    panel::shutdown();
    if (vise_handle_valid(g.tick)) (void)g.host.unregister_tick(g.tick);
    g.tick = {};
    if (vise_handle_valid(g.modeSub)) (void)g.host.unsubscribe_event(g.modeSub);
    g.modeSub={};
    if(vise_handle_valid(g.redSub)) (void)g.host.unsubscribe_event(g.redSub);
    g.redSub={};
    if (g.worker) {
        SetEvent(g.stop);
        WaitForSingleObject(g.worker, INFINITE);  // its code must be done before the file is unloaded
        CloseHandle(g.worker);
        g.worker = nullptr;
    }
    if (g.stop) CloseHandle(g.stop);
    if (g.once) CloseHandle(g.once);
    g.stop = g.once = nullptr;
}
}  // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info) {
    if (!host || !info) return VISE_ERR_INVALID_ARG;
    vise::fill_info(info, "Spool", SPOOL_VERSION, "ywsav");
    info->abi_minor = kMinHostMinor;
    if (host->abi_major != VISE_ABI_MAJOR || host->abi_minor < kMinHostMinor) return VISE_ERR_ABI_MISMATCH;
    g.host = vise::Host(host);
    char name[64];
    snprintf(name, sizeof(name), "Local\\Spool-%lu", static_cast<unsigned long>(GetCurrentProcessId()));
    g.once = CreateMutexA(nullptr, FALSE, name);
    if (g.once && GetLastError() == ERROR_ALREADY_EXISTS) {
        logf(VISE_LOG_WARN, "another copy is already running: this one stays off");
        CloseHandle(g.once);
        g.once = nullptr;
        return VISE_ERR_ALREADY_REGISTERED;
    }
    inventory::code=0; inventory::request=false;
    find_ini();
    g.set = read_settings();
    redline_i18n::poll_host_sources(g.ini, g.set.lang, true);
    g.stop = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    g.nitrousUntil.store(0); g.quietUntil.store(0); g.suite.store(31); g.trims.store(0xAAAA); suite_volume::goal.store(0xAA);
    if(g.host.subscribe_event("redline.boost",redline,nullptr,&g.redSub)!=VISE_OK)
        logf(VISE_LOG_WARN,"Redline suite control link unavailable");
    else panel::init(host);
    if (g.host.subscribe_event("overrun.mode",arm_shifts,nullptr,&g.modeSub)!=VISE_OK)
        logf(VISE_LOG_WARN,"Overrun event link unavailable; aggressive downshifts off");
    const vise_status_t st = g.host.register_tick(on_tick, nullptr, &g.tick);
    if (st != VISE_OK) return release(), st;
    g.worker = CreateThread(nullptr, 0, worker, nullptr, 0, nullptr);
    if (!g.worker) return release(), VISE_ERR_NOT_SUPPORTED;
    logf(VISE_LOG_INFO, SPOOL_VERSION " loaded, %d cars set in Spool.ini", static_cast<int>(g.set.cars.size()));
    return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*) { release(); }





