#define REDLINE_TEST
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
}
