// Redline native Linux preview. RB26 cabin and exterior banks at 48 kHz.
namespace race {
using DWORD=uint32_t;
inline float unit(float x){return std::clamp(x,0.f,1.f);}
struct Region {int offset,frames,cycles;float rpm;};
namespace rb26 {
constexpr unsigned runBytes=15463328,runCrc=0xf93f2039u;
constexpr int split=28,stride=52;
constexpr Region regions[]={
{0,72758,12,949.99862558f},
{72758,72758,12,949.99862558f},
{145516,73728,16,1250.00000000f},
{219244,72960,19,1500.00000000f},
{292204,72411,22,1750.01035754f},
{364615,72000,25,2000.00000000f},
{436615,71680,28,2250.00000000f},
{508295,73728,32,2500.00000000f},
{582023,73309,35,2750.00341022f},
{655332,72960,38,3000.00000000f},
{728292,72665,41,3249.98279777f},
{800957,72411,44,3500.02071508f},
{873368,73728,48,3750.00000000f},
{947096,73440,51,4000.00000000f},
{1020536,73186,54,4249.99316809f},
{1093722,72960,57,4500.00000000f},
{1166682,72758,60,4749.99312790f},
{1239440,72576,63,5000.00000000f},
{1312016,72411,66,5250.03107263f},
{1384427,73309,70,5500.00682044f},
{1457736,73127,73,5749.99658129f},
{1530863,72960,76,6000.00000000f},
{1603823,72806,79,6250.03433783f},
{1676629,72665,82,6499.96559554f},
{1749294,73387,86,6749.96934062f},
{1822681,73234,89,7000.02730972f},
{1895915,73092,92,7250.04104416f},
{1969007,73046,96,7570.02436821f},
{2042053,73728,16,1250.00000000f},
{2115781,72960,19,1500.00000000f},
{2188741,72411,22,1750.01035754f},
{2261152,72000,25,2000.00000000f},
{2333152,71680,28,2250.00000000f},
{2404832,73728,32,2500.00000000f},
{2478560,73309,35,2750.00341022f},
{2551869,72960,38,3000.00000000f},
{2624829,72665,41,3249.98279777f},
{2697494,72411,44,3500.02071508f},
{2769905,73728,48,3750.00000000f},
{2843633,73440,51,4000.00000000f},
{2917073,73186,54,4249.99316809f},
{2990259,72960,57,4500.00000000f},
{3063219,72758,60,4749.99312790f},
{3135977,72576,63,5000.00000000f},
{3208553,72411,66,5250.03107263f},
{3280964,73309,70,5500.00682044f},
{3354273,73127,73,5749.99658129f},
{3427400,72960,76,6000.00000000f},
{3500360,72806,79,6250.03433783f},
{3573166,72665,82,6499.96559554f},
{3645831,73387,86,6749.96934062f},
{3719218,73234,89,7000.02730972f},
{3792452,73092,92,7250.04104416f},
{3865544,73046,96,7570.02436821f},
{3938590,73728,16,1250.00000000f},
{4012318,72960,19,1500.00000000f},
{4085278,72411,22,1750.01035754f},
{4157689,72000,25,2000.00000000f},
{4229689,71680,28,2250.00000000f},
{4301369,73728,32,2500.00000000f},
{4375097,73309,35,2750.00341022f},
{4448406,72960,38,3000.00000000f},
{4521366,72665,41,3249.98279777f},
{4594031,72411,44,3500.02071508f},
{4666442,73728,48,3750.00000000f},
{4740170,73440,51,4000.00000000f},
{4813610,73186,54,4249.99316809f},
{4886796,72960,57,4500.00000000f},
{4959756,72758,60,4749.99312790f},
{5032514,72576,63,5000.00000000f},
{5105090,72411,66,5250.03107263f},
{5177501,73309,70,5500.00682044f},
{5250810,73127,73,5749.99658129f},
{5323937,72960,76,6000.00000000f},
{5396897,72806,79,6250.03433783f},
{5469703,72665,82,6499.96559554f},
{5542368,73387,86,6749.96934062f},
{5615755,73234,89,7000.02730972f},
{5688989,73092,92,7250.04104416f},
{5762081,73046,96,7570.02436821f},
{5835127,73728,16,1250.00000000f},
{5908855,72960,19,1500.00000000f},
{5981815,72411,22,1750.01035754f},
{6054226,72000,25,2000.00000000f},
{6126226,71680,28,2250.00000000f},
{6197906,73728,32,2500.00000000f},
{6271634,73309,35,2750.00341022f},
{6344943,72960,38,3000.00000000f},
{6417903,72665,41,3249.98279777f},
{6490568,72411,44,3500.02071508f},
{6562979,73728,48,3750.00000000f},
{6636707,73440,51,4000.00000000f},
{6710147,73186,54,4249.99316809f},
{6783333,72960,57,4500.00000000f},
{6856293,72758,60,4749.99312790f},
{6929051,72576,63,5000.00000000f},
{7001627,72411,66,5250.03107263f},
{7074038,73309,70,5500.00682044f},
{7147347,73127,73,5749.99658129f},
{7220474,72960,76,6000.00000000f},
{7293434,72806,79,6250.03433783f},
{7366240,72665,82,6499.96559554f},
{7438905,73387,86,6749.96934062f},
{7512292,73234,89,7000.02730972f},
{7585526,73092,92,7250.04104416f},
{7658618,73046,96,7570.02436821f},
};
}
struct Bank {
 const int16_t* pcm;
 const Region* bands=rb26::regions;
 int split=rb26::split,last=1+rb26::stride,middle=0,cabinStride=rb26::stride;
 bool hemi=false;
 float idleExit=950.f,range=545.f;
};
namespace fleet {constexpr const Region *zl1=nullptr,*ctsv=nullptr,*urus=nullptr,*gst=nullptr,*viper=nullptr;}
namespace aventador {constexpr const Region *regions=nullptr;}
std::atomic<unsigned> roomRoute{0},ready{0};
std::atomic<int> pan{0};
std::atomic<bool> camIdle{false},glassGap{false};
struct Voice {
 // One dry tap buffer per active vehicle. Never feed a reflection back into it.
 float roomHistory[2048]{},roomGain=0,roomFilter=0;
 unsigned head=0,validRoom=0;
 double phase=0;
 float rpm=0,load=0,cabin=0,gain=0,lp=0,left=1,right=1;
 int a=2,d=18,mid=0;
 static float blend(float x,float y,float u){
  // Partial coherence from phase-aligned combustion orders.
  return (x+(y-x)*u)*(1.f+.67f*u*(1.f-u));
 }
 float read(const Bank& b,int j)const{
  auto &r=b.bands[j];
  double base=phase-int64_t(phase/r.cycles)*r.cycles;
  double pos=base*(double(r.frames)/r.cycles);
  int i=std::clamp(int(pos),0,r.frames-1);
  auto v=b.pcm+r.offset;
  return (v[i]+(v[i+1==r.frames?0:i+1]-v[i])*float(pos-i))*(1.f/32768.f);
 }
 float runningView(const Bank& b,int i)const{
  if(!b.cabinStride || cabin<=.001f)return read(b,i);
  if(cabin>=.999f)return read(b,i+b.cabinStride);
  return blend(read(b,i),read(b,i+b.cabinStride),cabin);
 }
 float sample(const Bank& b,int &i,int first,int last){
  const auto* regions=b.bands;
  while(i>first && rpm<regions[i].rpm)--i;
  while(i<last && rpm>=regions[i+1].rpm)++i;
  float x=runningView(b,i);
  if(i==last||rpm<=regions[i].rpm)return x;
  float u=(rpm-regions[i].rpm)/(regions[i+1].rpm-regions[i].rpm);
  return blend(x,runningView(b,i+1),u);
 }
 void render(const Bank& b,float* dst,int n,uint64_t msg,DWORD time){
  unsigned p=unsigned(msg);
  bool alive=(p&16383)>=150 && DWORD(time-DWORD(msg>>32))<190;
  if(!alive&&gain<.00001f){*this=Voice{};memset(dst,0,n*2*sizeof(float));return;}
  const unsigned source=roomRoute.load(std::memory_order_relaxed);
  const bool enclosed=alive && source && source==ready.load(std::memory_order_relaxed);
  if(!alive){validRoom=0;roomGain=roomFilter=0;}
  const bool reflect=enclosed || roomGain>.0001f;
  if(!reflect) {validRoom=0;roomGain=roomFilter=0;}
  float target=alive?std::clamp(float(p&16383),950.f,8250.f):rpm;

  float gas=alive?unit(float((p>>14)&127)*.01f):load;
  float inside=alive?float(p>>31):cabin;
  // Blend the open-window perspective gradually without adding a voice.
  if(alive && inside && glassGap.load(std::memory_order_relaxed))inside=.52f;
  // Keep a real shift fast. Smooth only small updates on a held, high-load
  // plateau so the repeated controller steps do not harden into a buzz.
  const bool crest=(b.bands==rb26::regions)
       && gas>.82f && target>5400.f && rpm>5400.f && fabsf(target-rpm)<310.f;
  const float follow=crest?.00046f:.00086f;
  const bool cts=b.bands==fleet::ctsv;
  const float release=b.hemi?.000268f:b.bands==rb26::regions?.00030f:b.bands==aventador::regions?.00032f:.00036f;
  float level=alive?((p>>21)&1023)*.001f:0;
  float side=inside?0.f:.01f*pan.load();
  const float l=sqrtf(1.f-side),r=sqrtf(1.f+side);
  const int alt=(b.bands==fleet::zl1 && camIdle.load(std::memory_order_relaxed))?b.last+1:0;
  if(!rpm){rpm=target;load=gas;cabin=inside;d=b.split;mid=b.middle;}
  // Track successive controller packets continuously. Never restart on a gear change.
  for(int i=0;i<n;i++){
   rpm+=(target-rpm)*follow;
   load+=(gas-load)*(gas>load?(cts?.00043f:.00059f):release);
   cabin+=(inside-cabin)*.00032f;
   gain+=(level-gain)*(alive?.00088f:.0045f);
   float u=unit((rpm-b.idleExit)/b.range);u=u*u*(3-2*u);
   // Only close the last part of the window less aggressively. Preserve
   // open glass, outside pan, and the dedicated Porsche cabin recordings.
   const float closed=std::max(0.f,cabin-.52f);
   const float shade=.72f*cabin-(b.bands==fleet::urus?0.f:.39583333f*closed);
   float idle=0,y=0;
   if(u<1){
    idle=read(b,alt);
    const float idleView=(b.bands==fleet::ctsv || b.bands==fleet::zl1 ||
       b.bands==fleet::gst || b.bands==fleet::viper )
       ?cabin-.38f*closed:cabin;
    idle+=(read(b,alt+1)-idle)*idleView;
    idle*=.73f+.27f*load;
   }
   if(u>0){
    float x;
    if(b.middle){
     // Crossfade neighboring load layers only, with a dedicated partial-load recording.
     bool high=load>.50f;
     float t=high?unit((load-.50f)/.45f):unit((load-.02f)/.48f);
     t=t*t*(3-2*t);
     float lo=t<1?(high?sample(b,mid,b.middle,b.last):sample(b,d,b.split,b.middle-1)):0;
     float hi=t>0?(high?sample(b,a,2,b.split-1):sample(b,mid,b.middle,b.last)):0;
     x=blend(lo,hi,t)*(.80f+.20f*load);
    }else{
     float t=unit((load-.015f)*1.25f); t=t*t*(3.f-2.f*t);
     float pull=t>0?sample(b,a,2,b.split-1):0;
     float coast=t<1?sample(b,d,b.split,b.last):0;
     x=blend(coast,pull,t)*(.80f+.20f*load);
    }
    lp+=.163f*(x-lp);
    y=b.cabinStride?x:x+shade*(lp-x);
   }else lp=idle;
   float result=gain*blend(idle,y,u);
   if(reflect){
    roomGain+=((enclosed?1.f:0.f)-roomGain)*.00029f;
    roomFilter+=(result-roomFilter)*.32f;
    roomHistory[head]=roomFilter;
    if(validRoom>=1961){
     float early=.065f*roomHistory[(head-817u)&2047]+.043f*roomHistory[(head-1483u)&2047]
                 +.024f*roomHistory[(head-1961u)&2047];
     result+=roomGain*(1.f-.57f*cabin)*early;
    }else ++validRoom;
    head=(head+1)&2047;
   }
   left+=(l-left)*.00048f;right+=(r-right)*.00048f;
   dst[2*i]=result*left;dst[2*i+1]=result*right;
   phase+=rpm/5760000.;
  }
 }
};
}
