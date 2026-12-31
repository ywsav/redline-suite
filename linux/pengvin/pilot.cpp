#include <vise.hpp>
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <cstdint>
#include "generated.hpp"
static_assert(VISE_ABI_MAJOR==1 && VISE_ABI_MINOR==10);
#ifdef REDLINE_TEST
static int16_t kcm_pcm[7731664];
static uint64_t fakeTime=1000;
static uint64_t now(){return fakeTime;}
#else
#include <pthread.h>
#include <dlfcn.h>
#include <unistd.h>
#include <time.h>
asm(".pushsection .rodata\n.balign 16\n.hidden kcm_pcm\n.global kcm_pcm\nkcm_pcm:\n.incbin \"rb26_kcm.bin\"\n.popsection\n");
extern "C" const int16_t kcm_pcm[7731664];
static uint64_t now(){timespec t{};clock_gettime(CLOCK_MONOTONIC,&t);return uint64_t(t.tv_sec)*1000+t.tv_nsec/1000000;}
#endif
namespace {
using namespace std;
static_assert(atomic<uint64_t>::is_always_lock_free);
constexpr race::Bank bank{kcm_pcm};
atomic<uint64_t> packet{0};
atomic<bool> quit{false},probeOK{false},played{false};
atomic<int> fault{0};
vise::Host host{nullptr};
vise_handle_t token{};
bool loaded=false;
enum : uint64_t {
 ped=0x6471F11FF69D8A77, vehicle=0xE5D157829F6B52FE, seat=0x8F49AC9944BF22DD,
 model=0x6DEF2C9A2589560C, elegy=0xD3A19CECE719C563, pauseFlags=0x720E1FEEB8C2F549,
 timer=0x582C0998B0981713, faded=0x20D007B80AB8D37F, engine=0xD33613CFE552CF8A,
 revs=0xC69FD0AC27EBDCDC, gas=0xACD84A9C13C36472, inside=0x6BA55EF6A2A154F5
};
struct Monitor {
 uint64_t next=0,changed=0;
 uint32_t previous=0;
 bool clockSeen=false,active=false,probeLogged=false,outputLogged=false,failed=false,started=false;
 uint64_t badHash=0, sampleAt=0,placeAt=0;
 vise::NativeHandle last{};
 float rpm=0,speed=0,atten=1;
 bool axis=false,estimated=false;
 unsigned shifts=0;
 float load=0;
} state;

uint64_t read(uint64_t t){
 vise::NativeCall c;
 auto call=[&](uint64_t id){
  if(host.invoke_native(id,c)==VISE_OK && c.ctx.return_count>0)return true;
  if(!state.badHash){
   state.badHash=id;
   char s[]="[RedlineLinux] native unavailable, audio muted. First hash 0x0000000000000000";
   for(int j=0;j<16;j++)s[sizeof(s)-2-j]="0123456789abcdef"[(id>>(4*j))&15];
   host.log(VISE_LOG_WARN,s);
  }
  return false;
 };
 if(!call(timer))return 0;
 auto clock=c.return_u32();
 if(!state.clockSeen||clock!=state.previous){
  state.clockSeen=true;state.previous=clock;state.changed=t;
 }else if(t-state.changed>=100)return 0;
 if(!clock)return 0;
 c.reset();if(!call(pauseFlags)||(c.return_u32()&3))return 0;
 c.reset();if(!call(faded)||(c.return_u32()&255))return 0;
 c.reset();if(!call(ped))return 0;
 auto me=c.return_handle();if(!me.valid())return 0;
 c.reset();c.push_handle(me);c.push_bool(false);if(!call(vehicle))return 0;
 auto car=c.return_handle();
 const bool riding=car.valid();
 if(!riding){
  car=state.last;if(!car.valid())return 0;
  c.reset();c.push_handle(car);
  if(!call(0xD1F0E9882BD42914ULL)||!c.return_u32()){state.last={};return 0;}
 }
 c.reset();c.push_handle(car);if(!call(model)||c.return_u64()!=elegy){state.last={};return 0;}
 if(!(car==state.last)){state.sampleAt=state.placeAt=0;state.load=0;state.last=car;}
 c.reset();c.push_handle(car);if(!call(engine)||!(c.return_u32()&255)){
  state.sampleAt=0;if(!riding)state.last={};return 0;
 }
 c.reset();c.push_handle(car);c.push_i32(-1);if(!call(seat))return 0;
 auto driver=c.return_handle();
 c.reset();c.push_handle(car);if(!call(revs))return 0;
 float rpm=c.return_f32();
 if(!driver.valid() && (!isfinite(rpm)||rpm<150))rpm=950;
 if(!isfinite(rpm)||rpm<150||rpm>12000)return 0;
 c.reset();c.push_handle(car);if(!call(0x5ACC207E04945AEFULL))return 0;
 float speed=c.return_f32();if(!isfinite(speed)||speed<0||speed>300)return 0;
 bool cabin=false;
 if(riding){c.reset();if(!call(inside))return 0;cabin=(c.return_u32()&255)!=0;}
 if(!cabin && t>=state.placeAt){
  state.placeAt=t+60;
  c.reset();c.push_handle(car);c.push_bool(true);if(!call(0x6C660BB25792A0F9ULL))return 0;
  auto pos=c.return_vec3();c.reset();if(!call(0xF467A691A6ACDFDFULL))return 0;
  auto eye=c.return_vec3();c.reset();c.push_i32(2);if(!call(0xA7D6A859FDAD2D4AULL))return 0;
  float yaw=c.return_vec3().z,x=pos.x-eye.x,y=pos.y-eye.y,z=pos.z-eye.z;
  float d=sqrtf(x*x+y*y+z*z);if(!isfinite(d)||!isfinite(yaw)){state.atten=0;return 0;}
  state.atten=race::unit((35-d)/30);
  race::pan.store(int(45*clamp((x*cosf(yaw)+y*sinf(yaw))/max(1.f,d),-1.f,1.f)));
 }else if(cabin){state.placeAt=0;race::pan.store(0);}
 if(!cabin && state.atten<=0){state.sampleAt=0;return 0;}
 float load=0;
 if(driver.valid()){
  alignas(16) float value[4]{-1};
  c.reset();c.push_handle(car);c.push_u64(0xEA0151DCULL);c.push_u64(uintptr_t(value));
  const bool axis=host.invoke_native(0x2FB102F52A8CC950ULL,c)==VISE_OK&&c.ctx.return_count&&
       (c.return_u32()&255)&&isfinite(value[0])&&value[0]>=0&&value[0]<=1.001f;
  if(axis){
   load=race::unit(value[0]);
   if(!state.axis){host.log(VISE_LOG_INFO,"[RedlineLinux] vehicle throttle available");state.axis=true;}
  }else{
   if(!state.estimated){host.log(VISE_LOG_INFO,"[RedlineLinux] estimating load from speed and revs");state.estimated=true;}
   if(state.sampleAt && t-state.sampleAt<150 && t>state.sampleAt){
    float dt=(t-state.sampleAt)*.001f;
    float acc=(speed-state.speed)/dt,rise=(rpm-state.rpm)/dt;
    float intent=race::unit(max(.16f*acc,.00014f*rise));
    if(speed>4 && acc>-.18f && rise>-180)intent=max(intent,.13f);
    if(speed>3 && rpm>state.rpm*1.15f && acc<.08f)intent=0;
    load=state.load+(intent-state.load)*min(1.f,dt*10);
   }
  }
 }
 state.speed=speed;state.rpm=rpm;state.sampleAt=t;state.load=load;
 unsigned level=unsigned((cabin?305.f:441.f*state.atten)+.5f);
 return (t<<32)|(uint64_t(cabin)<<31)|(level<<21)|
        (uint32_t(race::unit(load)*100+.5f)<<14)|uint32_t(rpm);

}
void VISE_CALL tick(void*,double){
 if(quit.load()||state.failed)return;
 uint64_t t=now();if(t<state.next)return;
 if(!state.started){state.started=true;host.log(VISE_LOG_INFO,"[RedlineLinux] tick active");}
 int err=fault.load();
 if(err){
  state.failed=true;packet.store(0);
  const char* messages[]={"","libpulse.so.0 or API missing","Pulse connection unavailable","stream open failed","write or server stalled"};
  host.log(VISE_LOG_WARN,"[RedlineLinux] audio disabled for this session");
  host.log(VISE_LOG_WARN,messages[err]);return;
 }
 if(!probeOK.load()){state.next=t+50;return;}
 if(!state.probeLogged){state.probeLogged=true;host.log(VISE_LOG_INFO,"[RedlineLinux] silent write accepted, 48000 Hz stereo. Waiting for Elegy");}
 if(!state.outputLogged&&played.load()){state.outputLogged=true;host.log(VISE_LOG_INFO,"[RedlineLinux] first nonzero KCMIR0 buffer submitted");}
 auto p=read(t);
 state.next=t+(p?15:180);packet.store(p);
 if(state.active!=bool(p)){
  state.active=bool(p);
  host.log(VISE_LOG_INFO,p?"[RedlineLinux] Elegy KCMIR0 active":"[RedlineLinux] Elegy muted");
 }
}
#ifndef REDLINE_TEST
#include "pulse.inc"
#else
bool start(){return true;}
void finish(){}
#endif
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1* api,vise_plugin_info_v1* info){
 if(!info||!api)return VISE_ERR_INVALID_ARG;
 if(!vise_host_compatible(api))return VISE_ERR_ABI_MISMATCH;
 if(!api->log||!api->register_tick||!api->unregister_tick||!api->invoke_native||!api->target_image)return VISE_ERR_NOT_SUPPORTED;
 if(loaded)return VISE_ERR_ALREADY_REGISTERED;
 vise::fill_info(info,"Redline Linux Pilot","1.1.3-linux.1","ywsav");
 host=vise::Host{api};
 vise_target_image_info_v1 image{};image.size=sizeof(image);
 if(api->target_image(api->ctx,&image)!=VISE_OK||!image.build.data||std::string_view(image.build.data,image.build.len)!="1.0.2.1"){
  host.log(VISE_LOG_WARN,"[RedlineLinux] expected target 1.0.2.1, no audio started");return VISE_ERR_NOT_SUPPORTED;
 }
 state={};packet=0;quit=false;probeOK=false;played=false;fault=0;
 auto status=host.register_tick(tick,nullptr,&token);
 if(status!=VISE_OK)return status;
 if(!start()){quit=true;host.unregister_tick(token);token={};return VISE_ERR_UNAVAILABLE;}
 loaded=true;host.log(VISE_LOG_INFO,"[RedlineLinux] 1.1.3-linux.1 initialized, starting silent probe");return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1* api){
 if(!loaded)return;
 quit=true;packet=0;host.unregister_tick(token);finish();
 token={};loaded=false;host.log(VISE_LOG_INFO,"[RedlineLinux] worker stopped");host=vise::Host{nullptr};
}
