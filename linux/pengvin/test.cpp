#define REDLINE_TEST
#include "pilot.cpp"
#include <cstdio>
#include <cstdlib>
#define CHECK(x) do{if(!(x)){printf("failure line %d %s\n",__LINE__,#x);exit(1);}}while(0)
static uint64_t key=elegy;
static bool exited=false, axisOk=true, exists=true;
static float dist=4;
static bool away=false,off=false,isPause=false,dark=false,cabin=false,frozen=false,bad=false;
static float tach=850,throttle=0;
static int reg=0,errors=0;
static vise_status_t VISE_CALL native(void*,uint64_t id,vise_native_ctx_v1* c){
 c->return_count=1;
 switch(id){
 case timer:c->returns[0]=frozen?500:fakeTime;break;
 case pauseFlags:c->returns[0]=isPause;break;
 case faded:c->returns[0]=dark;break;
 case 0xD1F0E9882BD42914ULL:c->returns[0]=exists;break;
 case 0x5ACC207E04945AEFULL:c->returns[0]=std::bit_cast<uint32_t>(exited?0.f:15.f);break;
 case 0x2FB102F52A8CC950ULL:CHECK(c->arg_count==4&&c->args[2]==0xEA0151DC);memcpy((void*)c->args[3],&throttle,4);c->returns[0]=axisOk;break;
 case 0x6C660BB25792A0F9ULL:case 0xF467A691A6ACDFDFULL:case 0xA7D6A859FDAD2D4AULL:
 c->return_count=2;c->returns[0]=std::bit_cast<uint32_t>(id==0x6C660BB25792A0F9ULL?dist:0.f);c->returns[1]=0;break;
 case ped:case vehicle:case seat:
  if(exited&&(id==vehicle||id==seat)){c->return_count=2;c->returns[0]=c->returns[1]=0;break;}
  if(id==seat)CHECK(c->arg_count==3&&uint32_t(c->args[2])==0xffffffffu);
  c->return_count=2;c->returns[0]=id==vehicle?7:1;c->returns[1]=id==seat&&away?2:1;break;
 case model:c->returns[0]=key;break;
 case engine:c->returns[0]=!off;break;
 case revs:if(bad)return VISE_ERR_UNAVAILABLE;c->returns[0]=std::bit_cast<uint32_t>(tach);break;
 case gas:CHECK(false);break;
 case inside:c->returns[0]=cabin;break;
 default:CHECK(false);
 }
 return VISE_OK;
}
int main(){
 FILE* f=fopen("rb26_kcm.bin","rb");CHECK(f&&fread(kcm_pcm,1,sizeof kcm_pcm,f)==sizeof kcm_pcm);fclose(f);
 vise_host_api_v1 a{};vise_plugin_info_v1 i{};
 a.size=sizeof a;a.abi_major=1;a.abi_minor=1;
 a.log=[](void*,vise_log_level_t lvl,vise_str_view_t){if(lvl==VISE_LOG_WARN)errors++;};
 a.register_tick=[](void*,vise_tick_fn cb,void*,vise_handle_t* token){CHECK(cb==tick);token->id=1;reg++;return VISE_OK;};
 a.unregister_tick=[](void*,vise_handle_t t){CHECK(t.id==1);reg--;return VISE_OK;};
 a.target_image=[](void*,vise_target_image_info_v1* img){img->build={"1.0.2.1",7};return VISE_OK;};
 a.invoke_native=native;
 CHECK(vise_plugin_init(&a,&i)==VISE_ERR_ABI_MISMATCH);a.abi_minor=10;
 auto target=a.target_image;
 a.target_image=[](void*,vise_target_image_info_v1* img){img->build={"1.0.2.2",7};return VISE_OK;};
 CHECK(vise_plugin_init(&a,&i)==VISE_ERR_NOT_SUPPORTED&&reg==0);a.target_image=target;
 for(int cycle=0;cycle<2;cycle++){
 CHECK(vise_plugin_init(&a,&i)==VISE_OK&&reg==1);CHECK(vise_plugin_init(&a,&i)==VISE_ERR_ALREADY_REGISTERED);
 auto step=[](){fakeTime+=220;tick(nullptr,.016);return packet.load();};
 CHECK(!step());probeOK=true;CHECK(step());key=0;CHECK(!step());key=elegy;
 away=true;CHECK(step());away=false;
 exited=true;CHECK(step()&&race::pan.load()>0);dist=50;CHECK(!step());dist=4;CHECK(step());
 exists=false;CHECK(!step());exists=true;CHECK(!step());exited=false;CHECK(step());
 axisOk=false;CHECK(step());axisOk=true;
 for(bool *b:{&off,&isPause,&dark,&bad}){*b=true;CHECK(!step());*b=false;CHECK(step());}
 frozen=true;CHECK(step());CHECK(!step());frozen=false;
 tach=NAN;CHECK(!step());tach=800;CHECK(step());
 race::Voice voice{};float buf[960]{};double peak=0,energy=0;
 for(int j=0;j<1000;j++){
  throttle=j<500?.95f:0; tach=800+14*(j<500?j:999-j);cabin=j>=250&&j<750;
  fakeTime+=20;tick(nullptr,.020);auto cmd=packet.load();CHECK(cmd&&bool(uint32_t(cmd)>>31)==cabin);
  voice.render(bank,buf,480,cmd,uint32_t(fakeTime));
  for(float x:buf){CHECK(isfinite(x)&&fabs(x)<1);peak=max(peak,double(fabs(x)));energy+=x*x;}
 }
 CHECK(energy>1);
 for(int j=0;j<10;j++)voice.render(bank,buf,480,packet.load(),uint32_t(fakeTime+500));
 for(float x:buf)CHECK(x==0);
 printf("PASS driver, filters, pause, stale fade, 480000 stereo frames. Peak %.4f\n",peak);
 vise_plugin_shutdown(&a);CHECK(!reg&&!packet);vise_plugin_shutdown(&a);CHECK(!reg);
 }
 CHECK(errors==3);
}
