// Asynchronous libpulse, called only on the worker. No autospawn or device overrides.
struct Spec {int format=5;uint32_t rate=48000;uint8_t channels=2;};
struct Attr {uint32_t limit=~0u,target=1920*8,pre=960*8,minimum=480*8,frag=~0u;};
struct Pulse {
 void *lib=nullptr,*loop=nullptr,*ctx=nullptr,*stream=nullptr;
 #define PULSE(X) \
 X(void*,mainloop_new) X(void*,mainloop_get_api,void*) X(int,mainloop_iterate,void*,int,int*) X(void,mainloop_free,void*) \
 X(void*,context_new,void*,const char*) X(int,context_connect,void*,const char*,int,void*) X(int,context_get_state,void*) \
 X(void,context_disconnect,void*) X(void,context_unref,void*) \
 X(void*,stream_new,void*,const char*,const Spec*,const void*) X(int,stream_connect_playback,void*,const char*,const Attr*,int,const void*,void*) \
 X(int,stream_get_state,void*) X(size_t,stream_writable_size,void*) X(int,stream_write,void*,const void*,size_t,void(*)(void*),int64_t,int) \
 X(int,stream_disconnect,void*) X(void,stream_unref,void*)
 #define DECL(ret,name,...) ret (*name)(__VA_ARGS__)=nullptr;
 PULSE(DECL)
 #undef DECL
 bool bind(){
  lib=dlopen("libpulse.so.0",RTLD_LOCAL|RTLD_NOW);
  if(!lib)return false;
  #define BIND(ret,name,...) name=reinterpret_cast<decltype(name)>(dlsym(lib,"pa_" #name));if(!name)return false;
  PULSE(BIND)
  #undef BIND
  #undef PULSE
  return true;
 }
 void close(){
  if(stream){stream_disconnect(stream);stream_unref(stream);stream=nullptr;}
  if(ctx){context_disconnect(ctx);context_unref(ctx);ctx=nullptr;}
  if(loop){mainloop_free(loop);loop=nullptr;}
 }
 ~Pulse(){close();if(lib)dlclose(lib);}
 bool pump(){
  for(int i=0;i<4;i++){int n=mainloop_iterate(loop,0,nullptr);if(n<0)return false;if(!n)break;}
  return true;
 }
 bool wait(bool playback){
  auto until=now()+4000;
  while(!quit.load()&&now()<until){
   if(!pump())break;
   int n=playback?stream_get_state(stream):context_get_state(ctx);
   int wanted=playback?2:4;
   if(n==wanted)return true;
   if(n>wanted)break;
   usleep(3000);
  }
  return false;
 }
 int session(bool probe){
  loop=mainloop_new();
  if(!loop||!(ctx=context_new(mainloop_get_api(loop),"Redline Linux Pilot"))||
     context_connect(ctx,nullptr,1,nullptr)<0||!wait(false))return 2;
  Spec fmt{};Attr a{};
  stream=stream_new(ctx,"Annis Elegy",&fmt,nullptr);
  if(!stream||stream_connect_playback(stream,nullptr,&a,0,nullptr,nullptr)<0||!wait(true))return 3;
  race::Voice voice{};
  float samples[512]{};
  auto last=now(),written=last;
  unsigned sent=0;
  while(!quit.load()){
   if(!pump()||context_get_state(ctx)!=4||stream_get_state(stream)!=2)return 4;
   auto t=now(),msg=packet.load();
   bool live=msg && uint32_t(t-(msg>>32))<190;
   if(live)last=t;
   if(probe&&sent>=4800)return 0;
   if(!probe&&!live&&t-last>=600)return 0;
   auto bytes=stream_writable_size(stream);
   if(bytes==size_t(-1)||t-written>2000)return 4;
   size_t frames=min<size_t>(bytes/8,2048);
   while(frames&&!quit.load()){
    int n=int(min<size_t>(frames,256));
    if(!probe)voice.render(bank,samples,n,msg,uint32_t(t));
    if(stream_write(stream,samples,n*8,nullptr,0,0)<0)return 4;
    if(!probe&&!played.load()){
     for(int i=0;i<n*2;i++)if(fabsf(samples[i])>.0001f){played=true;break;}
    }
    written=t;frames-=n;sent+=n;
   }
   usleep(3000);
  }
  return 0;
 }
};
pthread_t threadId;
void* worker(void*){
 Pulse pulse;
 if(!pulse.bind()){fault=1;return nullptr;}
 bool probe=true;
 while(!quit.load()){
  uint64_t msg=packet.load();
  if(!probe&&(!msg||uint32_t(now()-(msg>>32))>=190)){usleep(30000);continue;}
  int result=pulse.session(probe);
  pulse.close();
  if(quit.load())break;
  if(result){fault=result;break;}
  if(probe){probeOK=true;probe=false;}
 }
 return nullptr;
}
bool start(){return pthread_create(&threadId,nullptr,worker,nullptr)==0;}
void finish(){pthread_join(threadId,nullptr);}
