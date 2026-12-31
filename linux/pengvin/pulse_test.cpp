#include "test.hpp"
#include <cstdio>
#include <cstdlib>
#include <string_view>
using namespace std;
#define CHECK(x) do{if(!(x)){fprintf(stderr,"failed %d %s\n",__LINE__,#x);exit(2);}}while(0)
static int releases=0,writes=0;
static bool stall=false,broken=false,hasSound=false;
static void* dummy=reinterpret_cast<void*>(1);
using pthread_t=unsigned long;
static int pthread_create(pthread_t*,void*,void*(*)(void*),void*){return -1;}
static int pthread_join(pthread_t,void*){return 0;}
static void* dlopen(const char*,int){return nullptr;}
static void* dlsym(void*,const char*){return nullptr;}
static int dlclose(void*){return 0;}
static void usleep(unsigned n){fakeTime+=n/1000;}
constexpr int RTLD_LOCAL=0,RTLD_NOW=2;
#include "pulse.inc"
int main(){
 FILE* f=fopen("rb26_kcm.bin","rb");CHECK(f&&fread(kcm_pcm,1,sizeof kcm_pcm,f)==sizeof kcm_pcm);fclose(f);
 Pulse a; CHECK(!a.bind());
 a.mainloop_new=[](){return dummy;}; a.mainloop_get_api=[](void* p){return p;};
 a.mainloop_iterate=[](void*,int block,int*){CHECK(!block);return 0;};
 a.mainloop_free=[](void*){releases++;};
 a.context_new=[](void* p,const char*){return p;};
 a.context_connect=[](void*,const char* host,int flags,void*){CHECK(!host&&flags==1);return 0;};
 a.context_get_state=[](void*){return broken?5:4;};
 a.context_disconnect=[](void*){}; a.context_unref=[](void*){releases++;};
 a.stream_new=[](void* p,const char*,const Spec* fmt,const void*){CHECK(fmt->format==5&&fmt->rate==48000&&fmt->channels==2);return p;};
 a.stream_connect_playback=[](void*,const char* dev,const Attr* q,int,const void*,void*){CHECK(!dev&&q->target==15360);return 0;};
 a.stream_get_state=[](void*){return 2;};
 a.stream_writable_size=[](void*){return size_t(stall?0:1152);};
 a.stream_write=[](void*,const void* d,size_t len,void(*)(void*),int64_t,int){
  CHECK(len==1152);writes++;
  auto s=static_cast<const float*>(d);
  for(size_t i=0;i<len/4;++i){CHECK(isfinite(s[i])&&fabsf(s[i])<1);if(s[i]!=0)hasSound=true;}
  return 0;
 };
 a.stream_disconnect=[](void*){return 0;};a.stream_unref=[](void*){releases++;};
 CHECK(a.session(true)==0&&!hasSound&&writes>30);a.close();CHECK(releases==3);
 packet=(fakeTime<<32)|(480u<<21)|2600;
 CHECK(a.session(false)==0&&hasSound&&played);a.close();CHECK(releases==6);
 stall=true;CHECK(a.session(true)==4);a.close();CHECK(releases==9);
 broken=true;CHECK(a.session(true)==2);a.close();CHECK(releases==11);
 quit=true;broken=false;CHECK(a.session(true)==2);a.close();CHECK(releases==13);
 puts("PASS simulated Pulse silent startup, default sink, KCMIR0 audio, stale idle, stall, disconnect and cleanup");
}
