// Redline Automotive Overhaul 1.0.6 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
namespace inventory {
#include "banks.inc"
// No audio file contents opened, no traversal outside Redline's configured paths.
std::atomic<unsigned> code{0};
std::atomic<bool> request{false};
template<size_t N> unsigned inspectBank(const std::wstring& dir,const uint64_t (&keys)[N]){
    bool seen[N]{};
    unsigned found=0;
    WIN32_FIND_DATAW row{};
    HANDLE h=FindFirstFileExW((dir+L"\\*.wav").c_str(),FindExInfoBasic,&row,FindExSearchNameMatch,nullptr,0);
    if(h==INVALID_HANDLE_VALUE)return 0;
    do{
        if((row.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY)||(!row.nFileSizeHigh && row.nFileSizeLow<=44))continue;
        uint64_t hash=14695981039346656037ULL;
        for(auto p=row.cFileName;*p;++p){
            wchar_t ch=*p;
            if(ch>=128){hash=0;break;}
            if(ch>=L'A'&&ch<=L'Z')ch+=32;
            hash=(hash^uint64_t(ch))*1099511628211ULL;
        }
        auto it=std::lower_bound(keys,keys+N,hash);
        if(it!=keys+N && *it==hash && !seen[it-keys]){seen[it-keys]=true;++found;}
    }while(FindNextFileW(h,&row));
    FindClose(h);
    return found;
}
void inspect(const wchar_t* ini){
    std::wstring plugins=ini;
    plugins.resize(plugins.find_last_of(L"\\/"));
    const auto scripts=plugins+L"\\..\\scripts\\";
    const auto engine=inspectBank(scripts+L"EngineToneAudio",EngineToneAudio);
    const auto pops=inspectBank(scripts+L"OverrunAudio",OverrunAudio);
    unsigned issues=(engine!=5274?1u:0u)|(pops!=510?2u:0u);
    auto check=[&](const std::wstring& file,const char* name){
        WIN32_FILE_ATTRIBUTE_DATA info{};
        if(!GetFileAttributesExW(file.c_str(),GetFileExInfoStandard,&info) ||
           info.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY || !info.nFileSizeLow){
            issues|=4;
            logf(VISE_LOG_WARN,"Install check: missing or empty %s",name);
        }
    };
    check(scripts+L"Redline.luau","Redline.luau");
    check(scripts+L"EngineTone.luau","EngineTone.luau");
    check(scripts+L"Overrun.luau","Overrun.luau");
    check(plugins+L"\\EngineToneMotion.asi","EngineToneMotion.asi");
    logf(issues?VISE_LOG_WARN:VISE_LOG_INFO,"Install check: EngineTone %u/5274, Overrun %u/510 WAV paths%s",engine,pops,issues?". Check the complete base and update.":"");
    code.store(8u|issues);
}
void report(){
    if(!request.load())return;
    unsigned result=code.load();
    if(!result || !request.exchange(false))return;
    const char msg[]={'"', 'I',char('0'+(result&7u)),'"',0};
    (void)g.host.emit_event("redline.install",msg);
}
}
