// Redline Automotive Overhaul 1.0.7 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <vise.hpp>
#include <windows.h>
#include <objbase.h>
#include <xaudio2.h>
#include <atomic>
#include <cmath>
#include <cstdio>
#include <algorithm>
#include <cstring>
#include <string>
#include <string_view>
#include "assets.hpp"
namespace {
vise::Host host{nullptr};
vise_handle_t sub{};
HANDLE done=nullptr,wake=nullptr,thread=nullptr,once=nullptr;
std::atomic<unsigned long long> signal{0};
std::atomic<int> requested{-1};
std::atomic<bool> evIntake{false}; // controller writes, audio worker reads once per buffer
std::wstring root;
// 48 kHz audio worker only. Reference tones are measured, speed alignment,
// relative gains and cabin attenuation are estimates for the additive mix.
constexpr float unit(float x){return std::clamp(x,0.f,1.f);}
constexpr float roll(float x){return 1.f/(1.f+x*x);}
struct Band {float hz,amp;};
struct Synth {
 static constexpr int count=5;
 float phase[count]{},freq[count]{},amp[count]{};
 float gain=0,air=0,bass=0,pressure=0,coast=0,prior=0,velocity=0,step=0,braking=0;
 float low=0,high=0,soft=0,cabin=0,longGear=1;
 unsigned state=721;int active=0,remaining=0;DWORD stamp=0;
 // One cycle on [-.5,.5). Fold to a quarter cycle for a bounded polynomial.
 static float wave(float x){
  x=std::copysign(std::min(std::abs(x),.5f-std::abs(x)),x)*6.283185307f;
  float z=x*x;
  return x*(1.f+z*(-.166666667f+z*(.008333333f+z*(-.000198413f+z*.000002756f))));
 }
 void render(float* out,int n,unsigned long long bits,DWORD now){
  int id=bits&15;DWORD sent=DWORD(bits>>32);
  if(id>8||DWORD(now-sent)>340)id=0;
  if(id!=active && active && gain>.00001f)id=0;
  if(!id && gain<=.00001f){std::memset(out,0,n*2*sizeof(float));active=0;gain=0;return;}
  float speed=float((bits>>4)&8191)*.02f;
  float throttle=float((bits>>17)&127)*.01f,brake=float((bits>>24)&127)*.01f;
  bool cab=(bits>>31)&1;
  if(id&&id!=active){
   *this=Synth{};active=id;stamp=sent;velocity=prior=speed;cabin=float(cab);
   pressure=throttle;
  }
  // Reconstruct motion between 10 Hz reports without pulsing regen on each packet.
  if(id && stamp!=sent){
   float dt=std::clamp(float(DWORD(sent-stamp)),55.f,210.f);
   float a=(prior-speed)*1000.f/dt;
   braking=unit((a-.18f)/2.65f);
   remaining=std::clamp(int(dt*.1f+.5f),6,17);
   step=(speed-velocity)/float(remaining);
   stamp=sent;prior=speed;
  }
  if(remaining>0){velocity+=step;--remaining;}
  float s=std::max(0.f,velocity);
  cabin+=.19f*(float(cab)-cabin);
  pressure+=(throttle-pressure)*(throttle>pressure?.29f:.105f);
  coast+=.13f*(std::max(brake,braking)*(1-pressure)-coast);
  float p=pressure,r=coast,m=cabin;
  float level=0,noise=0,body=0;
  Band b[count]{};
  switch(active){
  case 1:{
   // Early Model S. Tesla 9.73 final drive, nominal 245/45R19.
   // GjVYZjxOsQs 2.95-4.8 s rising 880-1385 Hz, weak 2090-2110 line.
   // Esw9vyF0MGw 79.5 s: 300/600 Hz, 79.75 s: 310/1870 Hz.
   // 5ASP2YdTtdc 1.75-2.15 s: 1545/3085 through 1710/3420.
   float shaft=std::min(s*(9.73f/(3.14159265f*.7031f)),16000.f/60.f);
   float f=shaft*12,highCut=roll(f/2200);
   float pull=.09f+.91f*p;
   level=.034f*(.12f+.88f*p+.35f*r)*roll(s/54.f)*(1-.19f*m);
   b[0]={shaft*2,.43f*unit(shaft/41)*roll(shaft/199)};
   b[1]={shaft*4,(.29f+.09f*r)*roll(shaft/132)};
   b[2]={f,(.16f+.115f*pull+.08f*r)*highCut*(1-.36f*m)};
   b[3]={f*2,.088f*highCut*roll(f/1570)*(1-.62f*m)*pull};
   b[4]={2095.f+13.f*p,.029f*p*unit(s/10)*roll(s/30)*(1-.59f*m)};
   noise=.49f;body=1.42f;break;
  }
  case 2:{
   // Taycan. The front stays continuous. Crossfade the rear 15:1 to 8:1
   // on a hard launch only. tSpiJRc62Z8: 615/840/2390 Hz at 9.0 s.
   if(s<5.f && p>.65f)longGear=0;
   if(s>22.f || (p<.22f && s<5.f))longGear=1;
   float rev=std::min(257.f,s*8.f/2.25f);
   float cut=roll(s/48.f);
   level=.043f*(.16f+.76f*p+.37f*r)*cut*(1-.18f*m);
   b[0]={rev*3,.40f*unit(s/5)};
   b[1]={rev*6,(.28f+.08f*r)*(1-.2f*m)};
   b[2]={rev*8,.24f*longGear*(1-.31f*m)};
   b[3]={rev*15,.23f*(1-longGear)*(1-.31f*m)};
   b[4]={rev*23,.095f*cut*(1-.57f*m)*(.4f+.6f*p)};
   body=1.64f;noise=.57f;break;
  }
  case 3:{
   // Sienna hybrid qLEaKnbtfd4: paired descending/rising lines,
   // 570/1145 Hz at 2.35 s. Fade this overlay out above low EV speeds.
   float f=std::min(1130.f,106.f*s);
   level=.022f*(.48f+.43f*p+.13f*r)*unit((10.f-s)/3.3f)*(1-.44f*m);
   b[0]={f*.5f,.26f};b[1]={f,.35f};b[2]={f*2,.116f*(1-.46f*m)};
   b[3]={280.f+6*s,.12f};b[4]={315.f+6*s,.072f};
   body=.68f;noise=.63f;break;
  }
  case 4:{
   // Club Car Precedent Xsj3T6NWky0, 115-119 s: 715-920 Hz.
   float v=std::min(1.24f,s/7.15f),f=920*v;
   level=.027f*(.23f+.73f*p+.09f*r)*roll(s/15);
   b[0]={f*.25f,.27f};b[1]={f,.36f};b[2]={f*1.72f,.105f};
   b[3]={f*3.34f,.055f*roll(v)};body=1.18f;noise=.84f;break;
  }
  case 5:{
   // Older DS. wr5ucS1Xqf4 is modified. Retain gear texture, omit its
   // high-speed controller tone. Reference the slower cart for level.
   float f=std::min(960.f,s*112.f);
   level=.029f*(.28f+.69f*p+.075f*r)*roll(s/14);
   b[0]={f*.31f,.34f};b[1]={f,.244f};b[2]={f*2,.132f};
   b[3]={f*2.5f,.072f};body=1.44f;noise=1.06f;break;
  }
  case 6:{
   // Pride transaxle SkD9ahEqruk at 38 s: 140/280/425/565 Hz.
   float f=std::min(188.f,s*76.f);
   level=.018f*(.33f+.67f*p+.05f*r)*roll(s/6);
   b[0]={f,.27f};b[1]={2*f,.285f};b[2]={3*f,.235f};
   b[3]={4*f,.157f};b[4]={7*f,.041f};body=.43f;noise=.62f;break;
  }
  case 7:case 8:{
   // Assist cadence is not exposed. Bound it under load, with freewheel
   // on lift. VEBTRyhdaSk 73 s: 275/415/555 Hz. FTf37LolH2Q 58-59 s:
   // 620/1245 Hz. Different measured reference families, no OEM ID.
   float cadence=unit(s/6.8f)*(.84f+.16f*p);
   if(active==7){
    level=.017f*p*unit((10.2f-s)/2.5f);
    b[0]={277*cadence,.27f};b[1]={415*cadence,.22f};
    b[2]={555*cadence,.113f};b[3]={1765*cadence,.041f};
   }else{
    level=.016f*p*unit((12.1f-s)/3.f);
    b[0]={310*cadence,.18f};b[1]={620*cadence,.26f};
    b[2]={1245*cadence,.114f};b[3]={2520*cadence,.042f};
   }
   body=.41f;noise=.98f;break;
  }
  }
  level*=id?unit((s-.12f)*1.86f):0.f;
  float df[count],da[count];
  for(int j=0;j<count;j++){
   if(!freq[j])freq[j]=b[j].hz;
   df[j]=(b[j].hz-freq[j])*.32f/n;
   da[j]=(b[j].amp*unit((b[j].hz-24.f)/45.f)-amp[j])*.21f/n;
  }
  // Keep motor orders, low mechanical texture, hybrid alert and regen independent.
  const float airTarget=evIntake.load(std::memory_order_relaxed)?noise*(1-.47f*m):0.f;
  if(airTarget==0.f && air<.000001f)air=0.f;
  for(int i=0;i<n;i++){
   gain+=(level-gain)*(!id?.005f:level>gain?.00070f:.00040f);
   air+=(airTarget-air)*.00047f;bass+=(body-bass)*.00047f;
   state=state*1664525u+1013904223u;
   float white=float(state>>8)/8388608.f-1;
   high+=.155f*(white-high);low+=.029f*(white-low);soft+=.008f*(low-soft);
   float y=air*(high-low)+bass*(low-soft);
   for(int j=0;j<count;j++){
    freq[j]+=df[j];amp[j]+=da[j];
    float x=phase[j]+freq[j]*(1.f/48000.f);
    if(x>=.5f)x-=1.f;
    phase[j]=x;
    y+=amp[j]*wave(x);
   }
   out[2*i]=out[2*i+1]=gain*y;
  }
 }
};

void VISE_CALL receive(void*,vise_str_view_t,vise_str_view_t payload){
 if(!payload.data||payload.len>64||!payload.len)return;
 char msg[66]{};memcpy(msg,payload.data,payload.len);
 const char* p=msg+(msg[0]=='"');
 unsigned id=0,v=0,t=0,b=0,c=0;
 if(*p=='A'){
  std::string_view command(msg,payload.len);
  if(command.size()==4 && command.front()=='"' && command.back()=='"')command=command.substr(1,2);
  if(command=="A0"||command=="A1")evIntake.store(command[1]=='1',std::memory_order_relaxed);
  return;
 }
 if(*p=='W' && sscanf(p+1,"%u",&id)==1 && id<std::size(assets)){
  signal.store(0);requested.store(int(id));SetEvent(wake);return;
 }
 if(*p=='S'){signal.store(0);requested.store(-1);SetEvent(wake);return;}
 if(*p!='E'||sscanf(p+1,"%u %u %u %u %u",&id,&v,&t,&b,&c)!=5||
   !id||id>8||v>8191||t>100||b>100||c>1)return;
 requested.store(-1);
 signal.store((uint64_t(GetTickCount())<<32)|(c<<31)|(b<<24)|(t<<17)|(v<<4)|id);SetEvent(wake);
}
void warm(int id){
 // Windows' file cache only. No retained bank, directory scanning or game-thread reads.
 if(id<0||id>=int(std::size(assets)))return;
 char buf[32768];
 for(auto name:assets[id]){
  if(!name||requested.load()!=id||WaitForSingleObject(done,0)==WAIT_OBJECT_0)break;
  auto path=root+name;
  HANDLE f=CreateFileW(path.c_str(),GENERIC_READ,FILE_SHARE_READ|FILE_SHARE_WRITE|FILE_SHARE_DELETE,nullptr,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,nullptr);
  if(f==INVALID_HANDLE_VALUE)continue;
  DWORD got;
  for(int i=0;i<12&&ReadFile(f,buf,sizeof(buf),&got,nullptr)&&got==sizeof(buf);++i){}
  CloseHandle(f);
 }
}

constexpr int kFrames = 480, kBuffers = 3;
struct Player final : IXAudio2VoiceCallback, IXAudio2EngineCallback {
    Synth synth;
    float buf[kBuffers][kFrames*2]{};
    int next=0;
    IXAudio2SourceVoice* voice=nullptr;
    std::atomic<bool> lost{false};
    void fill(){
        float* b=buf[next];synth.render(b,kFrames,signal.load(),GetTickCount());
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
    struct Library {HMODULE ptr=LoadLibraryExW(L"xaudio2_9.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32); ~Library(){if(ptr)FreeLibrary(ptr);} } lib; HMODULE dll=lib.ptr;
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
            DWORD idleAt=GetTickCount();
            while(!p.lost && WaitForSingleObject(done,35)==WAIT_TIMEOUT){
                auto bits=signal.load();
                DWORD now=GetTickCount();
                if((bits&15) && DWORD(now-DWORD(bits>>32))<340)idleAt=now;
                else if(requested.load()>=0 || DWORD(now-idleAt)>1100)break;
            }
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
DWORD WINAPI run(void*){
 HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
 HANDLE handles[]={done,wake};
 while(WaitForMultipleObjects(2,handles,FALSE,INFINITE)==WAIT_OBJECT_0+1){
  int id=requested.load();
  if(id>=0){warm(id);continue;}
  if(!(signal.load()&15))continue;
  Player p;
  auto err=play(p);
  if(err){host.log(VISE_LOG_WARN,"[EngineToneMotion] EV output unavailable");WaitForSingleObject(done,2000);}
 }
 if(SUCCEEDED(com))CoUninitialize();return 0;
}
void release(){
 if(vise_handle_valid(sub)){host.unsubscribe_event(sub);sub={};}
 if(thread){SetEvent(done);WaitForSingleObject(thread,INFINITE);CloseHandle(thread);thread=nullptr;}
 for(auto h:{wake,done,once})if(h)CloseHandle(h);
 wake=done=once=nullptr;requested=-1;signal=0;evIntake=false;
}
} // namespace
VISE_PLUGIN_ENTRY(const vise_host_api_v1* api, vise_plugin_info_v1* info){
 if(!api||!info)return VISE_ERR_INVALID_ARG;
 vise::fill_info(info,"EngineToneMotion","0.24.2","ywsav");info->abi_minor=5;
 if(api->abi_major!=VISE_ABI_MAJOR||api->abi_minor<5||!api->subscribe_event||!api->unsubscribe_event)return VISE_ERR_ABI_MISMATCH;
 host=vise::Host(api);
 char key[70];snprintf(key,sizeof(key),"Local\\EngineToneMotion-%lu",GetCurrentProcessId());
 once=CreateMutexA(nullptr,FALSE,key);
 if(!once||GetLastError()==ERROR_ALREADY_EXISTS){release();return VISE_ERR_ALREADY_REGISTERED;}
 HMODULE me=nullptr;wchar_t file[1024]{};
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,reinterpret_cast<LPCWSTR>(&receive),&me)||!GetModuleFileNameW(me,file,1023)){release();return VISE_ERR_NOT_SUPPORTED;}
 root=file;root.resize(root.find_last_of(L"\\/"));
 if(root.ends_with(L"\\.vise-hot"))root.resize(root.find_last_of(L"\\/"));
 root+=L"\\..\\scripts\\EngineToneAudio\\";
 done=CreateEventW(nullptr,TRUE,FALSE,nullptr);wake=CreateEventW(nullptr,FALSE,FALSE,nullptr);
 if(!done||!wake||host.subscribe_event("enginetone.motion",receive,nullptr,&sub)!=VISE_OK){release();return VISE_ERR_NOT_SUPPORTED;}
 thread=CreateThread(nullptr,0,run,nullptr,0,nullptr);
 if(!thread){release();return VISE_ERR_NOT_SUPPORTED;}
 host.log(VISE_LOG_INFO,"[EngineToneMotion] 0.24.2 ready, 149 warm sets / 8 electric profiles");
 return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*){release();}

