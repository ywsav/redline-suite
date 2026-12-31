// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// Combined suite only. VISE owns the list, page focus and Back destination.
// No native calls on render/input threads. The script remains the only settings writer.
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
constexpr unsigned defaults = all & ~((1u<<5)|(1u<<18)); // rev match and EV intake default off
enum Key : unsigned { Up=1, Down=2, Left=4, Right=8, Accept=16, Back=32 };
struct Row { int bit; redline_i18n::Group group; };
constexpr Row rows[] = {
    {0,redline_i18n::Group::Suite},
    {1,redline_i18n::Group::Exhaust}, {2,redline_i18n::Group::Exhaust},
    {15,redline_i18n::Group::Exhaust}, {16,redline_i18n::Group::Exhaust},
    {13,redline_i18n::Group::Exhaust}, {3,redline_i18n::Group::Exhaust},
    {17,redline_i18n::Group::Exhaust}, {4,redline_i18n::Group::Exhaust},
    {5,redline_i18n::Group::Drivetrain}, {6,redline_i18n::Group::Drivetrain},
    {7,redline_i18n::Group::Drivetrain}, {8,redline_i18n::Group::Drivetrain},
    {9,redline_i18n::Group::Drivetrain}, {18,redline_i18n::Group::Drivetrain},
    {10,redline_i18n::Group::ForcedInduction},
    {11,redline_i18n::Group::ForcedInduction}, {14,redline_i18n::Group::ForcedInduction},
    {12,redline_i18n::Group::ForcedInduction},
    {20,redline_i18n::Group::ExhaustHeat}, {21,redline_i18n::Group::ExhaustHeat},
    {29,redline_i18n::Group::Volume}, {22,redline_i18n::Group::Volume},
    {23,redline_i18n::Group::Volume}, {24,redline_i18n::Group::Volume},
    {25,redline_i18n::Group::Volume}, {26,redline_i18n::Group::Volume},
    {27,redline_i18n::Group::Volume},
    {19,redline_i18n::Group::Suite}, {-1,redline_i18n::Group::Suite}
};
constexpr int count = int(sizeof rows/sizeof *rows), visible = 9;
static_assert(count == int(redline_i18n::kPauseRowCount), "Pause row table must match redline_i18n::kPauseRowCount");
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

// Dynamic single-canvas Win32 GDI -> VISE ABI 1.10 RGBA8888 non-ASCII text renderer.
// Pure-ASCII locales (such as default English "en") bypass this completely and stay on
// VISE's native draw_text_px fast path with zero canvas slots or GDI calls.
// Non-ASCII locales use at most 1 canvas from VISE's 16-canvas pool while open,
// re-rasterizing only on state/lang/size/ctx changes, and releasing immediately on close.
struct TextItem {
    float a=0, b=0, px=20, maxW=0, pillCenterY=-1.f;
    const char* str="";
    int weight=VISE_TEXT_WEIGHT_SEMIBOLD;
    bool dark=false, right=false, dim=false;
};

bool itemsHaveNonAscii(const TextItem* items, int itemCount) noexcept {
    for (int i = 0; i < itemCount; ++i) {
        if (items[i].str && redline_i18n::has_non_ascii(items[i].str)) return true;
    }
    return false;
}

struct PanelTextCanvas {
    static constexpr uint32_t kMaxDim = 1024u;
    static constexpr uint8_t kMaxFailures = 4u;
    static constexpr uint64_t kCooldownMs = 2000u;

    void* ctx = nullptr;
    uint32_t id = 0, w = 0, h = 0;
    std::atomic<bool> live{false};

    // Cached render state key (including drawnLang) so idle frames perform zero GDI calls or uploads.
    uint8_t drawnLang = 0xFFu;
    int drawnCursor = -1, drawnFirst = -1;
    unsigned drawnValues = ~0u;
    bool drawnConfirm = false, drawnDetected = false;
    char drawnMasterLevel = 0;
    char drawnMixState[8]{};

    // Circuit breaker for hosts where create_canvas / draw_canvas returns 0.
    void* breakerCtx = nullptr;
    uint8_t failures = 0;
    uint64_t cooldownUntil = 0;
    bool loggedFallback = false;

    uint8_t* rgba = nullptr;
    size_t rgbaCap = 0;

    ~PanelTextCanvas() { freeBuffer(); }
    void freeBuffer() { delete[] rgba; rgba = nullptr; rgbaCap = 0; }
    bool ensureBuffer(size_t needed) {
        if (needed <= rgbaCap) return true;
        delete[] rgba;
        rgba = new (std::nothrow) uint8_t[needed];
        rgbaCap = rgba ? needed : 0;
        return rgba != nullptr;
    }
    void invalidateState() {
        drawnLang = 0xFFu;
        drawnCursor = -1;
        drawnFirst = -1;
    }
    void resetHandles() {
        ctx = nullptr;
        id = 0;
        w = h = 0;
        live.store(false, std::memory_order_release);
        invalidateState();
        freeBuffer();
    }
    void destroy(const vise_draw_api_v1* d) {
        if (id != 0 && d && d->ctx == ctx &&
            d->size >= offsetof(vise_draw_api_v1, destroy_canvas) + sizeof(void*) &&
            d->destroy_canvas) {
            d->destroy_canvas(d->ctx, id);
        }
        id = 0;
        ctx = nullptr;
        w = h = 0;
        live.store(false, std::memory_order_release);
        invalidateState();
    }
    void noteFailure(const vise_draw_api_v1* d, uint64_t now, bool immediate, const char* why) {
        if (breakerCtx != (d ? d->ctx : nullptr)) {
            breakerCtx = d ? d->ctx : nullptr;
            failures = 0;
            cooldownUntil = 0;
        }
        if (failures < 255) ++failures;
        if (!loggedFallback) {
            loggedFallback = true;
            logf(VISE_LOG_INFO, "Redline pause CJK canvas unavailable (%s); falling back to host text", why);
        }
        if (immediate || failures >= kMaxFailures) {
            cooldownUntil = now + kCooldownMs;
            destroy(d);
        }
    }

    static HFONT makeCjkFont(int heightPx, int viseWeight, const wchar_t* face) {
        const int fw = viseWeight >= VISE_TEXT_WEIGHT_BOLD ? FW_BOLD
                     : viseWeight >= VISE_TEXT_WEIGHT_SEMIBOLD ? FW_SEMIBOLD : FW_NORMAL;
        return CreateFontW(-std::max(8, heightPx), 0, 0, 0, fw, FALSE, FALSE, FALSE,
                           DEFAULT_CHARSET, OUT_TT_PRECIS, CLIP_DEFAULT_PRECIS,
                           ANTIALIASED_QUALITY, DEFAULT_PITCH | FF_DONTCARE, face);
    }

    static const wchar_t* selectFontFace(HDC hdc, redline_i18n::Lang lang) {
        size_t faceCount = 0;
        const wchar_t* const* faces = redline_i18n::font_candidates(lang, faceCount);
        const wchar_t probe = redline_i18n::font_probe_glyph(lang);
        for (size_t i = 0; i < faceCount; ++i) {
            HFONT f = makeCjkFont(20, VISE_TEXT_WEIGHT_REGULAR, faces[i]);
            if (!f) continue;
            HGDIOBJ prev = SelectObject(hdc, f);
            WORD gi = 0xFFFFu;
            const bool hasGlyph =
                GetGlyphIndicesW(hdc, &probe, 1, &gi, GGI_MARK_NONEXISTING_GLYPHS) == 1u &&
                gi != 0xFFFFu;
            SelectObject(hdc, prev);
            DeleteObject(f);
            if (hasGlyph) return faces[i];
        }
        return faceCount > 0 ? faces[0] : L"Microsoft YaHei UI";
    }

    bool rasterize(uint32_t cw, uint32_t ch, float cs, redline_i18n::Lang lang,
                   const TextItem* items, int itemCount) {
        const size_t totalBytes = static_cast<size_t>(cw) * static_cast<size_t>(ch) * 4u;
        if (!ensureBuffer(totalBytes)) return false;
        std::memset(rgba, 0, totalBytes);

        HDC hdc = CreateCompatibleDC(nullptr);
        if (!hdc) return false;

        BITMAPINFO bmi{};
        bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
        bmi.bmiHeader.biWidth = static_cast<LONG>(cw);
        bmi.bmiHeader.biHeight = -static_cast<LONG>(ch); // top-down DIB
        bmi.bmiHeader.biPlanes = 1;
        bmi.bmiHeader.biBitCount = 32;
        bmi.bmiHeader.biCompression = BI_RGB;

        void* rawBits = nullptr;
        HBITMAP bmp = CreateDIBSection(hdc, &bmi, DIB_RGB_COLORS, &rawBits, nullptr, 0);
        if (!bmp || !rawBits) {
            if (bmp) DeleteObject(bmp);
            DeleteDC(hdc);
            return false;
        }

        auto* dib = static_cast<uint8_t*>(rawBits);
        std::memset(dib, 0, totalBytes);
        HGDIOBJ prevBmp = SelectObject(hdc, bmp);
        SetBkMode(hdc, TRANSPARENT);
        SetTextColor(hdc, RGB(255, 255, 255));

        const wchar_t* face = selectFontFace(hdc, lang);
        static constexpr int kMaxFontSlots = 64;
        struct FontSlot { int px; int weight; HFONT handle; };
        FontSlot fontCache[kMaxFontSlots]{};
        int fontCount = 0;
        auto getFont = [&](int px, int weight) -> HFONT {
            px = std::clamp(px, 8, 128);
            for (int i = 0; i < fontCount; ++i) {
                if (fontCache[i].px == px && fontCache[i].weight == weight)
                    return fontCache[i].handle;
            }
            if (fontCount >= kMaxFontSlots) return nullptr;
            HFONT created = makeCjkFont(px, weight, face);
            if (created) {
                fontCache[fontCount++] = {px, weight, created};
            }
            return created;
        };

        HGDIOBJ origFont = nullptr;
        bool selectedAnyFont = false;
        wchar_t wbuf[256]{};

        for (int idx = 0; idx < itemCount; ++idx) {
            const TextItem& it = items[idx];
            if (!it.str || !*it.str) continue;
            const int wlen = MultiByteToWideChar(CP_UTF8, 0, it.str, -1, wbuf, 255);
            if (wlen <= 1) continue;
            const int charCount = wlen - 1;

            int px = std::max(8, static_cast<int>(std::lround(it.px * cs)));
            HFONT f = getFont(px, it.weight);
            if (!f) continue;
            HGDIOBJ prevF = SelectObject(hdc, f);
            if (!selectedAnyFont) { origFont = prevF; selectedAnyFont = true; }

            SIZE sz{};
            if (!GetTextExtentPoint32W(hdc, wbuf, charCount, &sz) || sz.cx <= 0 || sz.cy <= 0)
                continue;

            const int maxPxW = it.maxW > 0.f ? static_cast<int>(std::lround(it.maxW * cs)) : 0;
            if (maxPxW > 8 && sz.cx > maxPxW && px > 8) {
                const int shrunk = std::clamp(
                    static_cast<int>(std::floor(static_cast<float>(px) * (static_cast<float>(maxPxW) / static_cast<float>(sz.cx)))),
                    8, px - 1);
                if (HFONT sf = getFont(shrunk, it.weight)) {
                    SelectObject(hdc, sf);
                    GetTextExtentPoint32W(hdc, wbuf, charCount, &sz);
                }
            }

            const int dx = static_cast<int>(std::lround(it.a * cs)) - (it.right ? sz.cx : 0);
            const int dy = it.pillCenterY >= 0.f
                ? static_cast<int>(std::lround(it.pillCenterY * cs - static_cast<float>(sz.cy) * 0.5f))
                : static_cast<int>(std::lround(it.b * cs));

            const int x0 = std::max(0, dx - 2);
            const int y0 = std::max(0, dy - 2);
            const int x1 = std::min(static_cast<int>(cw), dx + static_cast<int>(sz.cx) + 2);
            const int y1 = std::min(static_cast<int>(ch), dy + static_cast<int>(sz.cy) + 2);
            if (x0 >= x1 || y0 >= y1) continue;

            for (int rowY = y0; rowY < y1; ++rowY) {
                std::memset(dib + (static_cast<size_t>(rowY) * cw + static_cast<size_t>(x0)) * 4u,
                            0, static_cast<size_t>(x1 - x0) * 4u);
            }

            TextOutW(hdc, dx, dy, wbuf, charCount);

            const float c = it.dark ? .12f : it.dim ? .73f : .97f;
            const float cb = std::min(1.f, c + (it.dark ? .03f : .02f));
            const uint8_t cR = static_cast<uint8_t>(std::lround(c * 255.f));
            const uint8_t cG = cR;
            const uint8_t cB = static_cast<uint8_t>(std::lround(cb * 255.f));

            for (int rowY = y0; rowY < y1; ++rowY) {
                const size_t rowBase = static_cast<size_t>(rowY) * cw;
                for (int colX = x0; colX < x1; ++colX) {
                    const size_t p = (rowBase + static_cast<size_t>(colX)) * 4u;
                    const uint8_t cov = std::max(dib[p], std::max(dib[p + 1], dib[p + 2]));
                    const uint8_t dstA = rgba[p + 3];
                    if (dstA == 0u) {
                        // Store target RGB even on 0-alpha margin pixels to eliminate bilinear fringes.
                        rgba[p + 0] = cR;
                        rgba[p + 1] = cG;
                        rgba[p + 2] = cB;
                        rgba[p + 3] = cov;
                    } else if (cov > 0u) {
                        const uint32_t invA = 255u - cov;
                        const uint32_t outA = cov + (dstA * invA + 127u) / 255u;
                        if (outA > 0u) {
                            rgba[p + 0] = static_cast<uint8_t>((cR * cov * 255u + rgba[p + 0] * dstA * invA) / (outA * 255u));
                            rgba[p + 1] = static_cast<uint8_t>((cG * cov * 255u + rgba[p + 1] * dstA * invA) / (outA * 255u));
                            rgba[p + 2] = static_cast<uint8_t>((cB * cov * 255u + rgba[p + 2] * dstA * invA) / (outA * 255u));
                            rgba[p + 3] = static_cast<uint8_t>(std::min(255u, outA));
                        }
                    }
                }
            }
        }

        if (selectedAnyFont && origFont) SelectObject(hdc, origFont);
        for (int i = 0; i < fontCount; ++i) {
            if (fontCache[i].handle) DeleteObject(fontCache[i].handle);
        }
        SelectObject(hdc, prevBmp);
        DeleteObject(bmp);
        DeleteDC(hdc);
        return true;
    }

    bool draw(const vise_draw_api_v1* d, uint64_t now, float panelX, float panelY, float s,
              bool confirmActive, redline_i18n::Lang lang, const TextItem* items, int itemCount) {
        if (!d || d->size < offsetof(vise_draw_api_v1, destroy_canvas) + sizeof(void*) ||
            !d->create_canvas || !d->update_canvas || !d->draw_canvas || !d->destroy_canvas) {
            return false;
        }
        if (breakerCtx == d->ctx && now < cooldownUntil) return false;
        if (breakerCtx != d->ctx) {
            breakerCtx = d->ctx;
            failures = 0;
            cooldownUntil = 0;
        }

        const float cs = std::max(0.25f, std::min(s, static_cast<float>(kMaxDim) / 960.f));
        const uint32_t cw = std::clamp<uint32_t>(static_cast<uint32_t>(std::lround(960.f * cs)), 64u, kMaxDim);
        const uint32_t ch = std::clamp<uint32_t>(static_cast<uint32_t>(std::lround(930.f * cs)), 64u, 992u);

        bool freshlyCreated = false;
        if (id == 0u || ctx != d->ctx || w != cw || h != ch) {
            if (id != 0u && ctx == d->ctx) d->destroy_canvas(d->ctx, id);
            id = d->create_canvas(d->ctx, cw, ch);
            if (id == 0u) {
                ctx = nullptr; w = h = 0;
                live.store(false, std::memory_order_release);
                noteFailure(d, now, false, "create_canvas returned 0");
                return false;
            }
            ctx = d->ctx;
            w = cw;
            h = ch;
            live.store(true, std::memory_order_release);
            invalidateState();
            freshlyCreated = true;
        }

        const uint8_t langByte = static_cast<uint8_t>(lang);
        const bool stateChanged =
            drawnLang != langByte ||
            drawnCursor != nav.cursor || drawnFirst != nav.first ||
            drawnValues != values || drawnConfirm != confirmActive ||
            drawnDetected != detected || drawnMasterLevel != masterLevel ||
            std::memcmp(drawnMixState, mixState, 8) != 0;

        if (stateChanged) {
            if (!rasterize(cw, ch, cs, lang, items, itemCount)) {
                noteFailure(d, now, false, "GDI rasterize failed");
                return false;
            }
            const size_t totalBytes = static_cast<size_t>(cw) * static_cast<size_t>(ch) * 4u;
            if (!d->update_canvas(d->ctx, id, rgba, totalBytes, cw * 4u)) {
                d->destroy_canvas(d->ctx, id);
                id = 0; ctx = nullptr; w = h = 0;
                live.store(false, std::memory_order_release);
                noteFailure(d, now, false, "update_canvas returned 0");
                return false;
            }
            drawnLang = langByte;
            drawnCursor = nav.cursor;
            drawnFirst = nav.first;
            drawnValues = values;
            drawnConfirm = confirmActive;
            drawnDetected = detected;
            drawnMasterLevel = masterLevel;
            std::memcpy(drawnMixState, mixState, 8);
        }

        const float dstX = std::round(panelX);
        const float dstY = std::round(panelY);
        const float dstW = std::max(1.f, std::round(960.f * s));
        const float dstH = std::max(1.f, std::round(930.f * s));
        if (!d->draw_canvas(d->ctx, id, dstX, dstY, dstW, dstH, 1.f, 1.f, 1.f, 1.f)) {
            d->destroy_canvas(d->ctx, id);
            id = 0; ctx = nullptr; w = h = 0;
            live.store(false, std::memory_order_release);
            invalidateState();
            noteFailure(d, now, freshlyCreated, "draw_canvas returned 0");
            return false;
        }
        failures = 0;
        return true;
    }
};
PanelTextCanvas textCanvas;

bool sameRow(vise_handle_t h){return row.id && h.id==row.id && h.generation==row.generation;}
void closePage(bool back, const vise_draw_api_v1* d=nullptr){
    if(d)textCanvas.destroy(d);
    if(!active.exchange(false))return;
    if(dirty)pending.store(true);
    if(!back || api->return_to_pause_entry(api->ctx,row)!=VISE_OK)
        (void)api->set_pause_page_active(api->ctx,row,0);
}
int32_t VISE_CALL selectPage(void*,vise_handle_t h){
    Guard guard;
    if(!attached || !sameRow(h) || active.load())return 0;
    if(api->set_pause_page_active(api->ctx,h,1)!=VISE_OK)return 0;
    nav={};lastTime=0;advances=0;opened=GetTickCount64();
    textCanvas.invalidateState();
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
    auto rect=[&](float a,float b,float width,float height,float r,float green,float blue,float alpha=1.f){
        d->draw_rect(d->ctx,x+a*s,y+b*s,width*s,height*s,r,green,blue,alpha,0);
    };

    rect(0,0,960,930,.075f,.075f,.103f,.99f);
    rect(0,0,6,930,.95f,.28f,.44f);

    const redline_i18n::Lang curLang=redline_i18n::active_lang();
    const redline_i18n::Strings& tr=redline_i18n::strings(curLang);

    TextItem items[28]{};
    int itemCount=0;
    auto pushText=[&](float a,float b,const char* str,float px,float maxW,
                      bool dark=false,bool right=false,bool dim=false,float pillCenterY=-1.f){
        if(itemCount>=28)return;
        items[itemCount++]={a,b,px,maxW,pillCenterY,str,
                            px>=30.f?VISE_TEXT_WEIGHT_BOLD:VISE_TEXT_WEIGHT_SEMIBOLD,
                            dark,right,dim};
    };

    pushText(42,32,tr.panel_title,38,680.f);
    pushText(915,43,tr.panel_subtitle,20,200.f,false,true,true);
    char pos[32];snprintf(pos,sizeof pos,"%d / %d",nav.cursor+1,count);
    pushText(42,103,tr.group(rows[nav.cursor].group),21,680.f,false,false,true);
    pushText(915,103,pos,21,180.f,false,true,true);

    const unsigned mode=(values>>switchCount)%3u;
    const bool share=mode==1 || (!mode && detected);
    const bool confirmActive=nav.confirm>now;
    char percents[visible][10]{};
    for(int i=0;i<visible;i++){
        const int at=nav.first+i, bit=rows[at].bit;
        bool selected=nav.cursor==at;
        float y0=146+i*66.f;
        if(selected)rect(36,y0,888,60,.95f,.95f,.97f);
        else rect(36,y0,888,60,.16f,.16f,.2f);
        pushText(54,y0+14,tr.row_labels[at],26,bit>=22?500.f:690.f,selected,false,false,y0+30.f);
        if(bit>=20){
            const int idx=bit-20;
            if(idx<2){
                const char* heatStatus=mixState[idx]=='1'?((share || !(values&8u))?tr.status_held:tr.status_on):tr.status_off;
                pushText(902,y0+15,heatStatus,24,150.f,selected,true,false,y0+30.f);
            }else{
                const int v=suite_volume::digit(bit==29?masterLevel:mixState[idx]);
                snprintf(percents[i],sizeof percents[i],"%d%%",v*10);
                rect(570,y0+26,215,7,.4f,.4f,.43f);
                if(v)rect(570,y0+26,21.5f*v,7,.95f,.28f,.44f);
                pushText(902,y0+15,percents[i],24,110.f,selected,true,false,y0+30.f);
            }
            continue;
        }
        const char* status=bit<0?(confirmActive?tr.status_confirm:tr.status_reset):bit==19?tr.modes[mode]:((values>>bit)&1?(share && (sharedMask&(1u<<bit))?tr.status_held:tr.status_on):tr.status_off);
        pushText(902,y0+15,status,24,150.f,selected,true,false,y0+30.f);
    }
    const char* hint=confirmActive?tr.hint_confirm_reset:!(values&1)?tr.hint_redline_off:
        rows[nav.cursor].bit==29 ? tr.hint_master_volume :
        rows[nav.cursor].bit>=22 ? tr.hint_track_volume :
        rows[nav.cursor].bit>=20 ? tr.hint_requires_flames :
        rows[nav.cursor].bit==18 ? ((values&(1u<<9))?tr.hint_ev_intake_ready:tr.hint_ev_intake_need_motor) :
        rows[nav.cursor].bit==19 ? (mode==1?tr.hint_mode_share:mode==2?tr.hint_mode_full:tr.hint_mode_auto):
        share?(detected?tr.hint_sharing_detected:tr.hint_sharing_manual):tr.hint_resume_apply;
    pushText(42,772,hint,23,876.f);
    rect(40,833,880,1,.32f,.32f,.38f);
    pushText(42,862,tr.footer_gamepad,23,876.f,false,false,true);

    // Dynamic fast-path gate: pure-ASCII English draws directly via VISE draw_text_px
    // with zero GDI calls and zero canvas slot usage; CJK / non-ASCII engages PanelTextCanvas.
    if(!itemsHaveNonAscii(items,itemCount)){
        if(textCanvas.live.load(std::memory_order_relaxed))textCanvas.destroy(d);
    }else if(textCanvas.draw(d,now,x,y,s,confirmActive,curLang,items,itemCount)){
        return;
    }

    for(int i=0;i<itemCount;++i){
        const TextItem& it=items[i];
        const float c=it.dark?.12f:it.dim?.73f:.97f;
        const float cb=c+(it.dark?.03f:.02f);
        vise_str_view_t t{it.str,strlen(it.str)};
        int align=it.right?VISE_TEXT_ALIGN_RIGHT:VISE_TEXT_ALIGN_LEFT;
        if(d->size>=offsetof(vise_draw_api_v1,measure_text_px)+sizeof(void*) && d->draw_text_px)
            d->draw_text_px(d->ctx,x+it.a*s,y+it.b*s,t,it.px*s,it.weight,c,c,cb,1,align);
        else d->draw_text(d->ctx,x+it.a*s,y+it.b*s,t,it.px*s/18.f,c,c,c,1,align);
    }
}
void VISE_CALL render(void*,const vise_draw_api_v1* d){
    if(!active.load()){
        if(textCanvas.live.load(std::memory_order_acquire)){
            Guard guard;
            if(!active.load())textCanvas.destroy(d);
        }
        return;
    }
    Guard guard;
    if(!active.load()){
        textCanvas.destroy(d);
        return;
    }
    DWORD pid=0;
    GetWindowThreadProcessId(GetForegroundWindow(),&pid);
    if(pid!=GetCurrentProcessId() || !d || d->size<offsetof(vise_draw_api_v1,measure_text_px) ||
       !d->draw_rect || !d->draw_text || d->viewport_width<1 || d->viewport_height<1){
        closePage(true,d);return;
    }
    auto now=GetTickCount64();
    if(nav.step(readKeys(),now,values,dirty)){closePage(true,d);return;}
    paint(d,now);
}

void unmount(){
    {
        Guard guard;
        attached=false;
        closePage(false);
        textCanvas.resetHandles();
        redline_i18n::clear_panel_lang();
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
    if(msg.size()>=2 && msg[0]=='L'){
        Guard guard;
        redline_i18n::set_panel_lang(msg.substr(1));
        textCanvas.invalidateState();
        return;
    }
    if(msg.size()==2 && msg[0]=='G' && suite_volume::digit(msg[1])>=0){
        Guard guard;
        if(!(dirty&levelMask))masterLevel=msg[1];
        return;
    }
    if(msg=="U"){unmount();return;}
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
    entry.label=vise::view("Redline Suite");
    entry.on_select=selectPage;
    entry.on_command=command;
    auto result=api->register_pause_entry(api->ctx,&entry,&row);
    if(result!=VISE_OK){
        api->unregister_hud(api->ctx,hud);hud={};row={};
        logf(VISE_LOG_WARN,"Redline pause registration refused (%d); keeping Extensions",int(result));
        return;
    }
    { Guard guard; attached=true; }
    redline_i18n::request_host_broadcast();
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
