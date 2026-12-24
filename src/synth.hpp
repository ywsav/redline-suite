// Redline Automotive Overhaul 1.0.3 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
// Spool - turbo and supercharger sound, made live. No game or Windows code in here, so it also runs in the offline tests.
// Copyright (C) 2026 ywsav.
//
// Levels, pitches and timings come from measuring real cars:
//  twin-screw  main tone 650-1200 Hz, ten or more overtones, locked to the revs
//  roots       main tone 340-430 Hz at mid revs, strong 2nd
//  centrifugal main tone 1050-1350 Hz, strong 2nd and 3rd
//  hellcat raw 2nd as loud as the main tone, side tones one crank turn apart: that is the grit
//  flutter     14-28 beats, 60-105 ms apart and closing up, 0.8-1.7 s long, timing baseline only. 0.3 uses pitched, venting pulses
//  turbo       whistle 2.5 -> 5.5 kHz in about 1 s, up to 7 kHz; after a lift 6.5 -> 4 kHz in about 1.2 s
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>

namespace spool {
constexpr float kPi = 3.14159265358979f, kRate = 48000.f;
constexpr int kStep = 48;  // the engine model moves on every millisecond

enum class Kind : int { None = 0, Turbo, TwinTurbo, Diesel, Screw, Roots, Centrifugal };
inline bool is_turbo(Kind k) { return k == Kind::Turbo || k == Kind::TwinTurbo || k == Kind::Diesel; }

struct Rng {
    uint32_t s = 0x9E3779B9u;
    uint32_t next() { s ^= s << 13; s ^= s >> 17; s ^= s << 5; return s; }
    float uni() { return (next() >> 8) * (1.f / 16777216.f); }
    float bi() { return uni() * 2.f - 1.f; }
};
inline float clamp01(float x) { return x < 0 ? 0 : x > 1 ? 1 : x; }
inline float ramp(float a, float b, float x) { x = clamp01((x - a) / (b - a)); return x * x * (3 - 2 * x); }
inline float db(float d) { return std::pow(10.f, d / 20.f); }
inline float glide(float ms) { return 1.f - std::exp(-1.f / ms); }  // per 1 ms step

// State variable filter (Zavalishin): stays stable while its frequency moves.
struct Svf {
    float a = 0, b = 0, g = 0, k = 1, h = 0;
    void set(float hz, float q) {
        g = std::tan(kPi * std::clamp(hz, 20.f, 20000.f) / kRate);
        k = 1.f / q;
        h = 1.f / (1.f + g * (g + k));
    }
    float band = 0, low = 0;
    void run(float x) {
        const float v3 = x - b, v1 = h * (a + g * v3), v2 = b + g * v1;
        a = 2 * v1 - a;
        b = 2 * v2 - b;
        band = v1;
        low = v2;
    }
    float high(float x) const { return x - k * band - low; }
};

// What the game says, set by the game thread, read by the sound thread.
struct Input {
    float rpm = 0, gas = 0, speed = 0;
    float redline = 6500;
    int kind = 0;
    bool aggressive = true;  // Overrun arms this independently of passive burble.
    int shiftSlot = -1; // Index into the worker-owned EngineTone loops.
    uint32_t car = 0;     // from the model: gives each model its own voice
    int stage = 0;        // engine upgrade 0-4
    bool running = false, inside = false, launch = false, windowsIntact = false, gap = false;
    float brake = 0;
    bool handbrake = false;
    bool hasOutlet=false;
    float outL=0,outR=0;
    float gain_l = 0.7f, gain_r = 0.7f, air = 18000;  // where the car is from the camera
};
struct Levels {
    float flutterPitch = 1, flutterAir = 1, flutterRate = 1;
    float volume = 1, whine = 1, whistle = 1, whoosh = 1, blowoff = 1, flutter = 1, inside = 1.0f, inside_hz = 1300, echo = 1, lag = 1;
};

// Model keys from the 1.0.2.1 vehicle metadata, folded the same way as Input::car.
constexpr uint32_t carKey(uint64_t key) {
    return static_cast<uint32_t>(key ^ (key >> 32));
}
enum class Blower { Other, Vigero, Hellcat, OpenRoots };
struct BlowerProfile { Blower voice; float order; };
inline BlowerProfile blowerProfile(Kind kind, uint32_t model) {
    if (kind != Kind::Screw && kind != Kind::Roots) return {};
    switch (model) {
        #include "blower_profiles.inc"
        default: return {};
    }
}
inline Blower blowerFor(Kind kind, uint32_t model) {
    return blowerProfile(kind, model).voice;
}

// Relative pull levels, calibrated against the same stage-four sweep.
// Resolve once on a part/model change. A model never enables induction.
inline float blowerLift(Kind kind, uint32_t car, int stage) {
    if (kind!=Kind::Screw && kind!=Kind::Roots && kind!=Kind::Centrifugal) return 0.f;
    float liftDb;
    switch(car) {
    case carKey(0x1E4C5B339626C217ULL): // Gauntlet Hellfire / EngineTone Demon
        liftDb = kind==Kind::Roots ? 3.0f : kind==Kind::Centrifugal ? 2.3f : 2.0f;
        break;
    case carKey(0x30034415462A23E1ULL): liftDb=1.50f; break; // Vigero ZX
    case carKey(0x72D7BF7ED381CA0CULL): liftDb=1.15f; break; // Dominator GT
    case carKey(0xC9B18CF6B7CCF553ULL): liftDb=.95f; break; // Dominator ASP
    case carKey(0x01A1AE9AB2380F78ULL): liftDb=.85f; break; // S197
    case carKey(0x006FB8715D528CAEULL): liftDb=.80f; break; // Charger 392
    case carKey(0x4A107770FE63D53AULL): liftDb=.65f; break; // Charger R/T
    case carKey(0x89A0FB6C8537830EULL):
    case carKey(0x5C47104599AA0B25ULL): liftDb=.60f; break;
    default: liftDb=.50f; break;
    }
    return db(liftDb * (.64f + .09f * std::clamp(stage,0,4))) - 1.f;
}

struct Voice {
    float whineLift = 0.f;
    Blower blower = Blower::Other;
    float roadSpeed = 0, roadAccel = 0, bypassLoad = 0, freeRev = 0, shiftCut = 0;
    float intakeLoad = 0, cabinPath = 0, inletBurst = 0;
    float inletFill = 0, crack = 0, crackTail = 0;
    bool liftArmed = false;
    float pedalHistory = 0, valveDip = 0, ventAir = 0, returnEdge = 0;
    float mainLevel = 0, secondLevel = 0, thirdLevel = 0;
    // what this car sounds like, set once per car
    Kind kind = Kind::None;
    uint32_t car = 0;
    int stage = -1;
    float ratio = 0, whistle_lo = 0, whistle_hi = 0, up = 1, down = 1.7f, bov_hz = 0, bov_len = 0, flutter_love = 0;
    float partial[14]{};
    int partials = 0;
    // engine
    float rpm = 0, rpm_v = 0, gas = 0, last_raw = 0, fall = 0, rise = 0, share = 0;
    float shaft = 0.1f, boost = 0, open = 0, on = 0;
    float idleRpm = 800, idleMs = 0, pullRpm = 0;
    float gapGain = 0, storedBoost = 0, coast = 0, cabinLift = 0;
    float whistleEnv = 0, briefSpin = 0;
    float peakMs = 0, peakBlend = 0;
    float steadyMs = 0, cruiseBlend = 0, cruiseRpm = 0;
    float gas_peak = 0, quiet_ms = 0, held_ms = 0, rpm_top = 0;
    // sound
    double ph = 0, ph1 = 0, ph2 = 0, ph3 = 0, ph_shaft = 0;
    float wob = 0, wob_t = 0, wob2 = 0, wob2_t = 0, shim[14]{}, shim_t[14]{};
    float a_tone = 0, a_hiss = 0, a_whistle = 0, a_whoosh = 0;
    float secondaryWhistle = .20f;
    float f_tone = 100, f_w1 = 2000, f_w2 = 3000;
    float bov = 0, bov_t = 1e9f, bov_tail = 0, bov_low = 0;
    double bov_ph = 0;
    float flut = 0, flut_t = 1e9f, flut_next = 0, flut_env = 0, flut_rate = 0, flut_amp = 0;
    int flut_left = 0;
    float flut_gap = 0, flut_t0 = 1, flut_body = 0, flut_atk = 0, flut_air = 0, gas_hi = 0;
    double ph_crank = 0, release_phase = 0;
    float release_hz = 2000, release_pressure = 0, beat_len = .08f, release_gain = 0;
    bool returning = false;
    float cyl[8]{1, 1, 1, 1, 1, 1, 1, 1}, fire = 0, turb = 0, turb_lp = 0, tick = 0, f_crank = 13, rough = 0;
    Svf hiss, whoosh, bov1, bov2, bov3, flutf, flutb, growl, roar, tame;
    Rng r;
    int blowoffs = 0, flutters = 0;  // for the log

    void choose(const Input& in) {
        kind = static_cast<Kind>(in.kind);
        car = in.car;
        secondaryWhistle = kind == Kind::TwinTurbo ? (car == carKey(0x096412BE222F408BULL) ? 0.f : .55f) : .20f;
        stage = in.stage;
        whineLift = blowerLift(kind, car, stage);
        Rng c;
        c.s = in.car * 2654435761u + 0x51F15EEDu;
        if (!c.s) c.s = 1;
        for (int i = 0; i < 8; i++) c.next();
        const float v1 = c.bi(), v2 = c.bi(), v3 = c.bi(), v4 = c.uni();
        // Overtone levels in dB as measured, main tone first.
        static constexpr float kScrew[14] = {-3, -1, -6, -14, -17, -22, -24, -28, -32, -34, -36, -39, -42, -45};
        static constexpr float kRoots[14] = {-2, -1, -5, -11, -14, -16, -20, -23, -26, -28, -30, -32, -34, -36};
        static constexpr float kCentri[14] = {0, -5, -3, -13, -10, -12, -14, -21, -28, -33, -34, -38, -40, -48};
        const float* set = kind == Kind::Roots ? kRoots : kind == Kind::Centrifugal ? kCentri : kScrew;
        partials = 14;
        for (int i = 0; i < 14; i++) partial[i] = db(set[i] + (i ? c.bi() * 3.f : 0.f));
        if (kind == Kind::Screw) {
            // Four lobes at 2.5 times crank speed. Keep the whine near 650-1200 Hz at 4000-7000 rpm.
            ratio = (4.f * 2.5f / 60.f) * (1.f + 0.025f * v1);
            // Compensate for energy spread into crank sidebands at twice the main frequency.
            partial[1] = db(kScrew[1]);
        } else {
            ratio = (kind == Kind::Roots ? 0.100f : 0.180f) * (1.f + 0.08f * v1);
        }
        const auto profile = blowerProfile(kind, car);
        blower = profile.voice;
        roadSpeed = std::fabs(in.speed);
        roadAccel = bypassLoad = freeRev = shiftCut = 0;
        intakeLoad = cabinPath = inletBurst = 0;
        pedalHistory = in.gas;
        inletFill = crack = crackTail = 0;
        liftArmed = false;
        valveDip = ventAir = returnEdge = 0;
        if (blower != Blower::Other) {
            ratio = profile.order / 60.f;
            partials = 6;
        }
        // Turbo size: small ones whistle higher and answer faster.
        const float big = clamp01(0.5f + 0.35f * v1 + 0.07f * static_cast<float>(stage)) * (kind == Kind::TwinTurbo ? 0.7f : 1.f);
        whistle_lo = 1750 - 450 * big + 150 * v2;
        whistle_hi = 6700 - 1500 * big + 300 * v3;
        up = 0.82f + 0.60f * big;
        down = 1.35f + 0.6f * big;
        if (kind == Kind::Diesel) whistle_lo = 1300, whistle_hi = 4600 + 400 * v2, up = 1.2f, down = 1.6f;
        bov_hz = 3600 + 900 * v2;
        bov_len = 0.17f + 0.05f * v3 + 0.02f * static_cast<float>(stage);
        flutter_love = kind == Kind::Diesel ? 0.f : 0.82f + 0.14f * v4;  // how often a lift chatters instead of only hissing
        flut_gap = 0.056f + 0.026f * big + 0.004f * v3;  // seconds between beats: big wheels surge slower
        for (float& x : cyl) x = 1 + 0.30f * c.bi();     // no two cylinders pull the same
        shaft = 0.1f;
        idleRpm = 800;
        idleMs = pullRpm = 0;
        gapGain = storedBoost = coast = cabinLift = 0;
        whistleEnv = briefSpin = 0;
        peakMs = peakBlend = 0;
        steadyMs = cruiseBlend = 0;
        cruiseRpm = in.rpm;
        boost = open = a_tone = a_hiss = a_whistle = a_whoosh = 0;
        bov_t = flut_t = 1e9f;
        flut_left = 0;
        gas_peak = gas_hi = held_ms = 0;
        flut_env = flut_body = flut_atk = release_gain = 0;
        flutf = flutb = Svf{};
        returning = false;
        quiet_ms = 1000;
    }

    void blow(float power) {
        bov = power;
        bov_t = 0;
        bov_tail = bov_len * (0.75f + 0.5f * r.uni()) * (0.6f + 0.6f * power);
        bov1.set(bov_hz, 0.7f);
        blowoffs++;
    }
    void chatter(float power, bool shift) {
        returning = false;
        release_pressure = power;
        flut_amp = 0.18f + 0.82f * power;
        flut_left = shift ? 3 + static_cast<int>(3 * power + r.uni() * 2) : 6 + static_cast<int>(13 * power + r.uni() * 4);
        flut_rate = flut_gap * (1.18f + 0.08f * r.bi());
        flut_next = 0;
        flut_t = 0;
        flutters++;
    }

    // One millisecond of engine.
    void stepVigero(const Input& in, float turn, float pressure, float drag) {
        // The bypass valve unloads on small throttle openings even at high rpm.
        // Use pressure change for the short induction rush on a throttle stab.
        const float charge = pressure * (0.40f + 0.60f * pressure);
        const float opening = std::max(0.f, charge - intakeLoad);
        inletBurst += (opening - inletBurst) * glide(opening > inletBurst ? 12.f : 65.f);
        intakeLoad += (charge - intakeLoad) * glide(charge > intakeLoad ? 48.f : 21.f);
        cabinPath += ((in.inside ? 1.f : 0.f) - cabinPath) * glide(55.f);

        const float speedGain = ramp(0.12f, 0.88f, turn);
        const float leakage = drag * (0.012f + 0.038f * share);
        a_tone = turn * (leakage + (0.30f + 0.68f * speedGain) * intakeLoad + 0.34f * inletBurst);
        a_hiss = turn * (turn * intakeLoad + 1.6f * inletBurst);
        // Keep the LT4 pitch and load response. Bias the harmonic balance
        // toward the Demon: stronger rotor fundamental, less upper whine.
        const float pull = intakeLoad * (1.f - freeRev) * speedGain;
        const float transmission = cabinPath * pull;
        const float dodgeUpper = 0.48f - 0.36f * bypassLoad * (1.f - freeRev);
        partial[0] = 0.17f - 0.14f * transmission;
        partial[1] = 0.99f - 0.25f * transmission;
        partial[2] = 0.13f - 0.09f * transmission;
        partial[3] = 0.65f * dodgeUpper + 0.35f * (0.48f + 0.04f * pull + 0.46f * transmission);
        partial[4] = 0.085f - 0.060f * transmission;
        partial[5] = 0.17f + 0.02f * pull - 0.03f * transmission;
        rough = 0.061f + 0.051f * pressure + 0.060f * freeRev + 0.05f * inletBurst;
        growl.set(f_tone, 7.f + 6.f * pull);
        roar.set(f_tone * 2.f, 8.f + 9.f * pull);
    }

    void stepBlower(const Input& in, bool shifting) {
        // Compare the rates of engine and wheel acceleration. This is a load
        // estimate: a clutch pedal value is unavailable in this build.
        const float speed = std::fabs(in.speed);
        const float delta = (speed - roadSpeed) * glide(85);
        roadSpeed += delta;
        roadAccel += (1000.f * delta - roadAccel) * glide(60);
        const float coupledRise = rpm * std::max(0.f, roadAccel) / std::max(roadSpeed, 4.f);
        const float slip = ramp(1100.f, 5500.f, rpm_v - coupledRise);
        const float rolling = ramp(0.8f, 5.f, roadSpeed);
        const float held = std::max(in.brake, in.handbrake ? 1.f : 0.f);
        const float unloaded = std::max(1.f - rolling, slip) * (1.f - held);
        freeRev += (unloaded - freeRev) * glide(42);

        const bool change = shifting || (rolling > 0.6f && fall > 4500 && rpm_top - rpm > 400);
        shiftCut += ((change ? 1.f : 0.f) - shiftCut) * glide(change ? 16 : 72);
        const float throttle = ramp(0.035f, 0.94f, gas);
        const float restraint = 1.f - rolling * (in.handbrake ? 0.78f : 0.52f * in.brake);
        const float demand = throttle * restraint * (1.f - 0.48f * freeRev) * (1.f - 0.84f * shiftCut);
        const float release = in.handbrake ? 22.f : 47.f - 17.f * in.brake;
        bypassLoad += (demand - bypassLoad) * glide(demand > bypassLoad ? 23.f : release);

        const float turn = clamp01(rpm / std::max(in.redline, 3000.f));
        const float blip = freeRev * ramp(900.f, 4700.f, rise) * gas;
        float pressure = clamp01(bypassLoad + 0.53f * blip);
        if (blower == Blower::Hellcat) {
            // The first breath precedes the full note. Let rising revs and
            // pedal demand fill it faster, retaining pressure between blips.
            const float attack = 126.f - 44.f * throttle - 24.f * ramp(900.f,4700.f,rise);
            inletFill += (pressure-inletFill) * glide(pressure > inletFill ? attack : 19.f);
            pressure = .24f * pressure + .76f * inletFill;
        }
        const float drag = (1.f - 0.6f * held) * (1.f - 0.75f * shiftCut);
        const float residual = (0.022f + 0.085f * share) * drag;
        a_tone = turn * (residual + pressure * (1.f - residual));
        a_hiss = turn * turn * pressure;
        f_tone = std::max(20.f, rpm * ratio) * (1.f + 0.0009f * wob);
        f_crank = std::max(8.f, rpm / 60.f);
        rough = 0.07f + 0.09f * pressure + 0.06f * blip;
        const float pull = bypassLoad * (1.f - freeRev);
        if (blower == Blower::Vigero) {
            stepVigero(in, turn, pressure, drag);
        } else if (blower == Blower::Hellcat) {
            mainLevel = 1.f;
            secondLevel = 0.48f - 0.36f * pull;
            thirdLevel = 0.14f + 0.06f * pull;
        } else {
            mainLevel = 0.68f;
            secondLevel = 0.77f;
            thirdLevel = 0.46f;
        }
        // Rapid pedal changes unload the inlet before rotor speed falls.
        // Follow the pedal independently of gear shifts and keep phase continuous.
        const float edge = in.running ? pedalHistory - gas : 0.f;
        pedalHistory += (gas - pedalHistory) * glide(92.f);
        const float opening = ramp(0.04f, 0.56f, -edge);
        const float closing = ramp(0.035f, 0.54f, edge);
        const float vent = closing * clamp01(pressure * 1.65f);
        ventAir += (vent - ventAir) * glide(vent > ventAir ? 9.f : 24.f);
        valveDip += (closing - valveDip) * glide(closing > valveDip ? 27.f : 90.f - 79.f * throttle);
        returnEdge += (opening - returnEdge) * glide(opening > returnEdge ? 8.f : 20.f);
        const float high = ramp(0.20f, 0.68f, turn);
        const float dip = high * valveDip;
        const float bite = high * returnEdge;
        a_tone *= 1.f - 0.79f * dip;
        const float ventGain = blower == Blower::Vigero ? 0.82f : 1.12f;
        a_hiss = a_hiss * (1.f - dip) + turn * high * (ventGain * ventAir + 0.10f * bite);
        if (blower == Blower::Hellcat) {
            // One short, filtered air transient on a fast loaded lift. No
            // sample retrigger on a gear cut or normal RPM decay.
            if (!in.running || change || in.launch || in.handbrake) liftArmed=false;
            else if (in.gas > .52f && pressure > .33f && edge < .03f) liftArmed=true;
            if (liftArmed && in.gas < .32f) {
                const float snap = ramp(.15f,.55f,pedalHistory-in.gas)*ramp(.085f,.37f,gas-in.gas);
                crackTail = std::max(crackTail, snap*pressure*high);
                liftArmed=false;
            }
            crack += (crackTail-crack)*glide(3.f);
            crackTail *= 1.f-glide(22.f);
            if (crackTail < .00001f) crackTail=0;
            if (crack < .00001f && !crackTail) crack=0;
            a_hiss += 1.12f*turn*crack;
        }
        const float upper = 1.f + 1.38f * bite - 0.52f * dip;
        if (blower == Blower::Vigero) {
            partial[3] *= upper;
            partial[1] *= 1.f - 0.24f * bite;
        } else {
            secondLevel *= upper;
            mainLevel *= 1.f - 0.24f * bite;
        }
        whoosh.set(1100.f + 2100.f * turn, 0.8f);
        hiss.set(4300.f, 0.6f);
    }

    // Recede only when the high note has settled under sustained throttle.
    // Leave pitch, boost, air noise and the valve and flutter envelopes alone.
    void easeCruise(const Input& in, bool shifting) {
        const bool held = in.running && !in.launch && !in.handbrake && in.brake < .04f
            && in.gas > .68f && in.speed > 27.f;
        // A 75-85 ms telemetry interval can exaggerate the instantaneous
        // RPM slope. Track the signed trend, keeping pedal history across
        // automatic shifts. A genuine lift starts the next pull fresh.
        if (!held || shifting) cruiseRpm = rpm;
        cruiseRpm += (rpm - cruiseRpm) * glide(300.f);
        const float trend = std::fabs(rpm - cruiseRpm) / std::max(3000.f, in.redline);
        if (!held) steadyMs = 0;
        else if (!shifting && trend < .040f) steadyMs = std::min(6000.f, steadyMs + 1.f);
        else if (!shifting) steadyMs = std::max(0.f, steadyMs - 1.f);
        if (steadyMs <= 2000.f && cruiseBlend == 0.f) return;
        const float high = is_turbo(kind) ? ramp(.50f,.86f,shaft) : ramp(.35f,.72f,share);
        const float goal = (shifting ? 0.f : ramp(2000.f,6000.f,steadyMs)) * ramp(27.f,40.f,in.speed)
                         * ramp(.68f,.90f,gas) * high;
        cruiseBlend += (goal-cruiseBlend) * (goal > cruiseBlend ? glide(230.f) : glide(105.f));
        if (goal == 0.f && cruiseBlend < .00001f) cruiseBlend = 0.f;
    }

    // Count actual time near full boost. Tall gears and an automatic
    // upshift can hold the turbine near peak even while road RPM changes.
    void easeTurboPeak(const Input& in, bool shifting) {
        const bool held = in.running && !in.launch && !in.handbrake && in.brake < .04f
                       && in.gas > .72f && in.speed > 18.f;
        if (!held) peakMs = 0;
        else if (shaft > .80f && boost > .65f) peakMs = std::min(3100.f, peakMs + 1.f);
        else if (!shifting && shaft < .74f) peakMs = std::max(0.f,peakMs - 3.f);
        if (peakMs <= 1420.f && peakBlend == 0.f) return;
        const float goal = ramp(1420.f,3100.f,peakMs) * ramp(18.f,25.f,in.speed)
                         * ramp(.72f,.92f,gas) * ramp(.70f,.89f,shaft);
        // On lift let pressure fall first. The base shaft tone, valve and
        // flutter have their own release and must not swell back up.
        if (in.gas < .08f && boost > .025f) return;
        const float rate = (in.gas < .08f && shaft > .82f) ? glide(480.f) : glide(88.f);
        peakBlend += (goal-peakBlend)*rate;
        if (goal == 0.f && peakBlend < .00001f) peakBlend = 0.f;
    }

    void step(const Input& in, const Levels& lv) {
        // The game answers 15 to 60 times a second. This follows it smoothly, without stairs in the pitch.
        const float wn = 34.f, dt = 0.001f;
        rpm_v += (wn * wn * (in.rpm - rpm) - 2 * wn * rpm_v) * dt;
        rpm += rpm_v * dt;
        if (rpm < 0) rpm = 0;
        gas += (in.gas - gas) * glide(in.gas > gas ? 35 : 25);
        on += ((in.running ? 1.f : 0.f) - on) * glide(in.running ? 120 : 90);
        share = clamp01((rpm - 800) / std::max(1500.f, in.redline - 800));
        fall += (std::max(0.f, -rpm_v) - fall) * glide(25);
        rise += (std::max(0.f, rpm_v) - rise) * glide(60);
        rpm_top = std::max(rpm, rpm_top - 1.5f);  // forgets a peak within about half a second
        // A real gear change drops the revs well below that peak. Bouncing off the limiter does not.
        const bool shifting = gas > 0.45f && fall > 3000 && rpm_top - rpm > 650;
        easeCruise(in, shifting);
        if (blower != Blower::Other) {
            if (r.uni() < 0.03f) wob_t = r.bi();
            wob += (wob_t - wob) * glide(28);
            stepBlower(in, shifting);
            return;
        }
        // Revving without load hardly makes boost. Launch control does: that is what it is for.
        const float load = in.launch ? 1.f : gas * (1.f - 0.65f * ramp(5200, 9000, rise) * (in.speed < 4 ? 1.f : 0.35f));

        // Blower: the valve that lets the air round it closes with the gas.
        const float want = shifting ? 0.25f : ramp(0.05f, 0.85f, load);
        open += (want - open) * glide(want > open ? 45 : 70);

        // Turbo: exhaust gas pushes the shaft, and only drag slows it.
        const float flow = load * ramp(0.10f, 0.58f, share);
        const float target = in.launch ? 0.92f : 0.10f + 0.14f * share + 0.80f * std::pow(flow, 0.75f);
        float tau = target > shaft ? up * lv.lag * (1.55f - 0.95f * share) * (shaft < 0.35f ? 1.15f : 0.8f) : down;
        if (shifting) tau = down * 0.9f;
        shaft += ((shifting ? shaft * 0.8f : target) - shaft) * dt / tau;
        const float made = ramp(0.38f, 0.92f, shaft);
        const float was = boost;
        boost += ((shifting ? 0.f : made * ramp(0.1f, 0.6f, load)) - boost) * glide(shifting || load < 0.1f ? 22 : 190);

        if (kind == Kind::Turbo || kind == Kind::TwinTurbo) easeTurboPeak(in,shifting);
        // Feroci 2JZ-GTE: the second turbo joins under load. Blend through
        // the measured mid band. Neither the release valve nor pitch retriggers.
        if (car == carKey(0x096412BE222F408BULL) && kind == Kind::TwinTurbo) {
            const float demand = .55f * ramp(3000.f, 4000.f, rpm) * boost;
            secondaryWhistle += (demand - secondaryWhistle) * glide(demand > secondaryWhistle ? 105.f : 165.f);
        }
        // Lifting off with boost in the pipes.
        quiet_ms += 1;
        gas_peak = std::max(gas_peak * 0.9985f, was);
        gas_hi = std::max(gas, gas_hi * 0.9975f);
        const bool lifted = gas < 0.18f || shifting || (gas_hi > 0.5f && gas < 0.45f * gas_hi);
        // End the current note smoothly. Do not schedule one extra beat after re-opening.
        if ((!in.running || (in.gas > 0.6f && !shifting && flut_t > 0.09f)) && flut_env > 0) {
            flut_left = 0;
            returning = true;
        }
        if (!lifted) held_ms += 1;
        if (lifted && held_ms > 160 && quiet_ms > (shifting ? 260 : 420) && is_turbo(kind)) {
            const float p = gas_peak * (shifting ? 0.62f : 1.f);
            if (p > 0.14f) {
                if (kind == Kind::Diesel) blow(p * 0.35f);
                else if (r.uni() < flutter_love || (!shifting && p > 0.65f)) {
                    chatter(p, shifting);
                    if (p > 0.45f) blow(p * (0.22f + 0.33f * r.uni()));  // some of it still leaves through the valve
                } else blow(p);
                quiet_ms = 0;
            }
            held_ms = 0;
            gas_peak = 0;
        } else if (lifted) held_ms = 0;

        // Small faults of a real machine: nothing holds a perfectly steady pitch or level.
        if (r.uni() < 0.03f) wob_t = r.bi();
        if (r.uni() < 0.05f) wob2_t = r.bi();
        wob += (wob_t - wob) * glide(28);
        wob2 += (wob2_t - wob2) * glide(16);
        for (int i = 0; i < partials; i++) {
            if (r.uni() < 0.02f) shim_t[i] = r.bi();
            shim[i] += (shim_t[i] - shim[i]) * glide(45);
        }

        if (is_turbo(kind)) {
            const float size = kind == Kind::Diesel ? 1.5f : 1.f;
            // Learn idle from settled, stationary samples. A gear change must not reset it.
            const bool settled = in.running && std::fabs(in.speed) < 1.f && gas < 0.025f
                && rpm > 400.f && rpm < 1600.f && std::fabs(rpm_v) < 100.f;
            idleMs = settled ? std::min(idleMs + 1.f, 350.f) : 0.f;
            if (idleMs >= 350.f) idleRpm += (rpm - idleRpm) * glide(220);

            // Follow the current pull back to idle. Keep the shaft simulation separate
            // so a long coast cannot retrigger a blow-off or change boost on re-entry.
            if (gas > 0.30f) pullRpm = rpm;
            const float span = std::max(pullRpm - idleRpm, 0.40f * (in.redline - idleRpm));
            const float remaining = clamp01((rpm - idleRpm) / std::max(500.f, span));
            const float lowRevs = 1.f - ramp(0.f, 0.45f, remaining);
            const float freewheel = 1.f - ramp(0.02f, 0.30f, load);
            storedBoost = std::max(boost, storedBoost * (1.f - dt * (0.25f / down + 3.f * lowRevs)));
            coast += (freewheel * lowRevs - coast) * glide(120);
            const float pitchScale = 1.f - 0.60f * coast;
            f_w1 = (whistle_lo + (whistle_hi - whistle_lo) * std::min(1.05f, shaft)) * (1 + 0.004f * wob);
            f_w2 = f_w1 * (kind == Kind::TwinTurbo ? 1.035f + 0.006f * wob2 : 1.0f) + (kind == Kind::TwinTurbo ? 0 : 900 * (1.1f - shaft));
            f_w1 *= pitchScale;
            f_w2 *= pitchScale;
            const float spin = clamp01(shaft);
            const float tail = 0.12f * storedBoost * freewheel * remaining * (2.f - remaining);
            const float idleFade = 1.f - coast * (1.f - ramp(0.f, 0.12f, remaining));
            a_whistle = (spin * spin * (0.30f + 0.70f * boost) + tail) * idleFade * size;
            if (kind != Kind::Diesel && pullRpm > 0.f) {
                // Audio only. A quick unloaded blip can spin the wheel without
                // opening the valve. Use normalized revs, never a specific gear.
                const float quick = ramp(0.32f, 1.15f, rise / std::max(1500.f, in.redline - idleRpm));
                const float light = quick * gas * share * spin * (1.f - ramp(.06f, .40f, boost));
                briefSpin += (light - briefSpin) * (light > briefSpin ? glide(38) : glide(185));
                const float extra = .17f * briefSpin * freewheel * idleFade;
                const float targetLevel = a_whistle + extra;
                // A faster drop in revs gets more smoothing. Follow slower
                // coasts directly. Reopening the throttle hands back to the shaft.
                const float rapid = ramp(.22f, 1.25f, fall / std::max(1500.f, in.redline - idleRpm));
                const float smoothing = freewheel * (1.f - boost) * (1.f - boost);
                const float rate = glide(43) + rapid * (glide(105) - glide(43));
                const float smooth = whistleEnv + (targetLevel - whistleEnv) * rate;
                whistleEnv = targetLevel + smoothing * std::max(0.f, smooth - targetLevel);
                a_whistle = whistleEnv;
            }
            // Preserve glass compensation. FR36 gets +3.5 dB on whistle and flutter only.
            const float glass = in.windowsIntact ? 1.12201845f : 1.f;
            const float cabinTarget = !in.inside ? 0.f : car == carKey(0xD8AD81C94214C243ULL)
                ? 1.49623566f*glass-1.f : (in.windowsIntact ? 0.12201845f : 0.f);
            cabinLift += (cabinTarget - cabinLift) * glide(55);
            a_whistle *= 1.f + cabinLift;
            a_whoosh = (0.75f * boost + 0.12f * flow) * (0.35f + 0.65f * share) * size;
            whoosh.set(480 + 1750 * shaft, 0.95f);
            roar.set(300 + 420 * shaft, 0.9f);
        } else {
            f_tone = std::max(20.f, rpm * ratio) * (1 + 0.0035f * wob);
            rough = 0.45f + 0.55f * open;
            growl.set(260 + 260 * share, 1.1f);
            roar.set(520 + 700 * share, 0.7f);
            tame.set(std::min(9000.f, 2600 + 5200 * share), 0.6f);
            const float turn = std::pow(clamp01(rpm / std::max(3000.f, in.redline)), 0.95f);
            const float shut = kind == Kind::Roots ? 0.24f : kind == Kind::Centrifugal ? 0.17f : 0.15f;  // still heard with the gas closed
            a_tone = turn * (shut + (1 - shut) * open);
            a_hiss = turn * turn * open * (kind == Kind::Centrifugal ? 1.8f : 1.f);
            whoosh.set(kind == Kind::Centrifugal ? 1500 + 2600 * turn : 900 + 1500 * turn, 0.8f);
        }
        f_crank = std::max(8.f, rpm / 60);
        hiss.set(is_turbo(kind) ? 5200 : 4300, 0.6f);
        if (bov_t < 2) {  // bright when the valve cracks open, darker as the pressure goes
            const float q = std::exp(-bov_t / (bov_tail * 1.6f));
            bov1.set(bov_hz * (0.42f + 1.05f * q), 0.6f);
            bov2.set(8800 * (0.45f + 0.55f * q), 0.6f);
            bov3.set(620 + 900 * q, 2.6f);
        }
        if (flut_left > 0 || flut_env > 1e-3f) {
            // Follow the spinning compressor as it slows. The intake resonance is lower
            // than the blade tone. A short downward bend gives each pulse its own vowel.
            release_hz = f_w1 * (0.39f + 0.048f * release_pressure) * lv.flutterPitch
                       * (0.89f + 0.14f * flut_atk + 0.009f * wob2);
            flutf.set(release_hz, 17.f);
            flutb.set(release_hz * 0.55f, 3.2f);
        }
    }

    // Adds n samples. levels are fixed for the block.
    float s_tone = 0, s_hiss = 0, s_whistle = 0, s_whoosh = 0, s_f = 100, s_f1 = 2000, s_f2 = 3000, s_crank = 13;
    void render(const Input& in, const Levels& lv, float* out, int n) {
        if (kind != static_cast<Kind>(in.kind) || car != in.car || stage != in.stage) {
            if (on > 0.004f) {  // let the old car fade first
                Input off = in;
                off.running = false;
                off.gas = 0;
                off.kind = static_cast<int>(kind);
                step(off, lv);
            } else choose(in);
        } else step(in, lv);
        const float inv = 1.f / static_cast<float>(n);
        // Keep the added level on pulls and let it recede at sustained speed.
        // One shared opening envelope. Restore the 1 dB glass difference only on whistle.
        const bool opened = in.running && in.inside && in.gap;
        const float targetGap = !opened ? 0.f : is_turbo(kind) && !in.windowsIntact ? .2956867f : .154782f;
        gapGain += (targetGap-gapGain)*glide(65.f);
        if (!opened && gapGain < .000001f) gapGain = 0.f;
        const float extra = gapGain * (1.f-std::max(peakBlend,cruiseBlend));
        const float tone = (1.f + extra) * a_tone * (1.f - .25010579f * cruiseBlend)
                         * (1.f + whineLift * (1.f - cruiseBlend));
        float whistleGain = 1.f - .33165608f * cruiseBlend;
        if (peakBlend > 0.f) {
            // Fade the pressure component, leaving the 30% shaft bed.
            // Take the lower of the two gains so the cuts never stack.
            // Open up gradually as pressure drains. A direct division by
            // boost would amplify the residual whistle right at pedal lift.
            const float drop = 1.f - boost;
            whistleGain = std::min(whistleGain, 1.f - peakBlend*(.70f - .23f*drop*drop));
        }
        const float whistle = a_whistle * whistleGain * (1.f + extra);
        const float d_t = (tone - s_tone) * inv, d_h = (a_hiss - s_hiss) * inv, d_w = (whistle - s_whistle) * inv, d_o = (a_whoosh - s_whoosh) * inv;
        const float d_f = (f_tone - s_f) * inv, d_1 = (f_w1 - s_f1) * inv, d_2 = (f_w2 - s_f2) * inv;
        const float d_c = (f_crank - s_crank) * inv;
        const bool turbo = is_turbo(kind);
        float amp[14];
        const bool vigero = blower == Blower::Vigero;
        if (vigero) {
            for (int i = 0; i < 6; ++i)
                amp[i] = partial[i] * clamp01((15500.f - 0.5f * s_f * (i + 1)) / 3000.f);
        } else if (blower != Blower::Other) {
            amp[0] = mainLevel;
            amp[1] = secondLevel;
            amp[2] = thirdLevel;
            amp[3] = 0.12f;
            amp[4] = 0.07f;
            amp[5] = 0.04f;
            for (int i = 2; i < 6; ++i)
                amp[i] *= clamp01((15500.f - s_f * static_cast<float>(i + 1)) / 3000.f);
        } else if (!turbo) {
            for (int i = 0; i < partials; ++i)
                amp[i] = partial[i] * (1 + 0.22f * shim[i]) * clamp01((15500 - s_f * static_cast<float>(i + 1)) / 3000);
        }
        for (int k = 0; k < n; k++) {
            s_tone += d_t; s_hiss += d_h; s_whistle += d_w; s_whoosh += d_o; s_f += d_f; s_f1 += d_1; s_f2 += d_2;
            const float white = r.bi();
            float y = 0;
            turb_lp += (r.bi() - turb_lp) * 0.016f;  // air is never even: gusts of about 100 a second
            turb += (turb_lp * 6.f - turb) * 0.02f;
            s_crank += d_c;
            if (turbo) {
                // A whistle is a tone smeared by moving air, not a test beep.
                const float back = 1 - 0.024f * flut_body * std::min(lv.flutter, 1.f);  // the wheel is braked by every beat of a flutter
                ph1 += s_f1 * back / kRate + 0.020f * r.bi();
                ph2 += s_f2 * back / kRate + 0.030f * r.bi();
                ph1 -= std::floor(ph1);
                ph2 -= std::floor(ph2);
                hiss.run(white);
                whoosh.run(white);
                roar.run(white);
                const float w = std::sin(2 * kPi * static_cast<float>(ph1)) + secondaryWhistle * std::sin(2 * kPi * static_cast<float>(ph2));
                y += lv.whistle * 0.080f * s_whistle * w * (1 + 0.5f * turb) * (1 + 0.65f * flut_body * std::min(lv.flutter, 1.f));
                y += lv.whoosh * s_whoosh * (1 + 0.45f * turb) * (0.50f * whoosh.band + 0.30f * roar.band + 0.07f * hiss.band);
            } else if (blower != Blower::Other) {
                // One continuous rotor phase, with light crank sidebands. No fixed
                // vowel filters, extra playback threads or per-sample allocations.
                ph_crank += s_crank / kRate;
                ph_crank -= std::floor(ph_crank);
                if (vigero)
                    ph += 0.5f * s_f / kRate + 0.00072f * white;
                else
                    ph += s_f / kRate + 0.0007f * white;
                ph -= std::floor(ph);
                const float crank = std::sin(2.f * kPi * static_cast<float>(ph_crank));
                const float angle = 2.f * kPi * static_cast<float>(ph) + rough * crank;
                const float twiceCos = 2.f * std::cos(angle);
                float prev = 0, wave = std::sin(angle), sum = 0;
                for (int i = 0; i < 6; ++i) {
                    sum += amp[i] * wave;
                    const float next = twiceCos * wave - prev;
                    prev = wave;
                    wave = next;
                }
                whoosh.run(white);
                hiss.run(white);
                if (vigero) {
                    growl.run(white);
                    roar.run(white);
                    const float mesh = 0.14f * growl.band + 0.085f * roar.band;
                    const float texture = 1.f + 0.09f * crank + 0.21f * turb;
                    y += lv.whine * 0.065f * s_tone * (sum * texture + mesh);
                    y += lv.whoosh * s_hiss * (0.041f * whoosh.band + 0.018f * hiss.band);
                } else {
                    const float texture = 1.f + 0.08f * crank + 0.15f * turb;
                    y += lv.whine * 0.083f * s_tone * sum * texture;
                    y += lv.whoosh * s_hiss * (0.034f * whoosh.band + 0.015f * hiss.band);
                }
            } else {
                // The belt hangs on the crank, and the crank jerks forward with every cylinder. That shakes pitch and
                // level at crank speed, which is the grit a clean whine does not have.
                ph_crank += s_crank / kRate;
                if (ph_crank >= 2) ph_crank -= 2;  // two turns: all eight have fired
                const float turn = static_cast<float>(ph_crank) * 4;
                const int c = static_cast<int>(turn) & 7;
                const float in_stroke = turn - std::floor(turn);
                const float kick = cyl[c] * std::exp(-3.2f * in_stroke);
                fire += (kick - fire) * 0.045f;
                const float jerk = std::sin(kPi * static_cast<float>(ph_crank)) * 0.5f + std::sin(2 * kPi * static_cast<float>(ph_crank));
                ph += s_f / kRate + 0.0045f * r.bi();
                ph_shaft += s_f / kRate * (kind == Kind::Roots ? 1.0 / 3 : 0.25);
                ph -= std::floor(ph);
                ph_shaft -= std::floor(ph_shaft);
                const float a = 2 * kPi * static_cast<float>(ph) + rough * (0.52f * jerk + 0.60f * (fire - 0.33f)), c2 = 2 * std::cos(a);
                float s0 = 0, s1 = std::sin(a), sum = 0;
                for (int i = 0; i < partials; i++) {  // all overtones from one sine and cosine
                    sum += amp[i] * s1;
                    const float s2 = c2 * s1 - s0;
                    s0 = s1;
                    s1 = s2;
                }
                const float rotor = std::sin(2 * kPi * static_cast<float>(ph_shaft));
                sum *= (1 + (kind == Kind::Roots ? 0.26f : 0.16f) * rotor) * (1 - 0.45f * rough + 1.35f * rough * fire) * (1 + 0.35f * turb);
                const float hot = sum * 1.35f;  // metal at its limit: the tones grind against each other
                tame.run(hot / (1 + 0.55f * std::fabs(hot)));
                hiss.run(white);
                whoosh.run(white);
                growl.run(white * (0.25f + 2.1f * fire));
                roar.run(white * (0.45f + 1.3f * fire));
                y += lv.whine * 0.092f * s_tone * tame.low;
                y += lv.whine * 0.115f * s_tone * (2.0f * growl.band + 1.35f * roar.band);
                y += lv.whoosh * s_hiss * (0.040f * hiss.band * (0.5f + fire) + 0.085f * whoosh.band);
            }
            if (bov_t < 2) {
                const float t = bov_t;
                bov_t += 1 / kRate;
                bov1.run(white);
                bov2.run(white);
                bov3.run(white);
                const float open_up = std::min(1.f, t / 0.007f);
                const float e = open_up * (0.78f * std::exp(-t / bov_tail) + 0.22f * std::exp(-t / (bov_tail * 3.2f)));
                // The valve flaps as it closes on the last of the pressure.
                const float late = clamp01((t - bov_tail * 1.1f) / 0.08f);
                bov_ph += (31 + 60 * t) / kRate;
                const float flap = 1 - 0.55f * late * (0.5f + 0.5f * std::sin(2 * kPi * static_cast<float>(bov_ph - std::floor(bov_ph))));
                const float knock = std::exp(-t / 0.004f) * (1 - std::exp(-t / 0.0006f));
                y += lv.blowoff * bov * (e * flap * (1 + 0.55f * turb) * (1.02f * bov1.band + 0.24f * bov2.low + 0.42f * bov3.band) + 0.22f * knock * bov3.low);
            }
            if (flut_left > 0 || flut_env > 1e-3f) {
                flut_t += 1 / kRate;
                if (flut_left > 0 && (flut_next -= 1 / kRate) <= 0) {
                    flut_env = flut_amp * (0.91f + 0.18f * r.uni());
                    // Taper the last scheduled beats. No new triggers or RNG draws.
                    if (flut_left <= 3 && flut_t > .02f)
                        flut_env *= flut_left == 3 ? .84f : flut_left == 2 ? .53f : .21f;
                    flut_atk = 1;
                    flut_t0 = 0;
                    flut_amp *= 0.916f;
                    beat_len = flut_next = flut_rate * (1 + 0.055f * r.bi()) / lv.flutterRate;
                    flut_rate = std::max(flut_gap * 0.78f, flut_rate * 0.972f);
                    flut_left--;
                }
                flut_t0 += 1 / kRate;
                flut_atk *= 0.99913f;
                if (returning) flut_env *= 0.9974f; // 8 ms
                else if (!flut_left && flut_t0 > beat_len) flut_env *= 0.998f;
                const float u = flut_t0 / beat_len;
                const float pulse = ramp(0, 0.16f, u) * (1 - ramp(0.20f, 0.92f, u));
                const float goal = flut_env * (pulse + 0.045f * (1 - ramp(0.70f, 1.15f, u)));
                release_gain += (goal - release_gain) * 0.012f;
                flut_body = release_gain;
                // Phase never restarts at a beat boundary. Spread the tone with
                // turbulent air from the same input used for the pressure release.
                release_phase += release_hz * (1 + 0.026f * turb) / kRate + 0.010f * white;
                release_phase -= std::floor(release_phase);
                const float tone = std::sin(2 * kPi * static_cast<float>(release_phase));
                flutf.run(white);
                flutb.run(white);
                const float breath = 0.105f * flutf.band + 0.095f * flutb.band + 0.036f * flut_atk * hiss.band;
                y += lv.flutter * (1.f + cabinLift) * release_gain * (0.158f * tone * (1 + 0.28f * turb) + lv.flutterAir * breath);
            } else flut_body = release_gain = 0;
            out[k] += y * on;
        }
    }
};

// Model-specific downshift shapes. Timings in ms; load only matching
// EngineTone mid loops. Keep the approved Gauntlet calibration independent.
struct ShiftProfile {
    uint32_t car;
    const char* label;
    float center, edge, minRPM, minRise, fraction, overshoot;
    float peak, coastPeak, settleAt, coastSettle, attack, coastAttack;
    int length, coastLength;
    // All paired engines inherit lift-off detection. These are detection
    // thresholds, independent of the individual sound and brake envelopes.
    float coastFloor=1650.f, coastRise=220.f, coastRatio=.07f;
    bool gradualBrake=false;
    // Short-window contrast in the reference tracks, limited in the mixer.
    float contrastDb=4.f, maxStep=1.8f;
};
inline constexpr ShiftProfile demonShift{
    carKey(0x1E4C5B339626C217ULL),"Gauntlet",3900,6,2450,410,.12f,.064f,
    150,175,245,340,98,120,400,500,1650.f,220.f,.07f,false,1.95f};
// LT4. L3X9j_BBVAE at 136.7 and 182.0 s: short, close-ratio blips.
inline constexpr ShiftProfile zl1Shift{
    carKey(0x30034415462A23E1ULL),"ZL1",3780,.65f,2100,300,.095f,.032f,
    190,240,310,400,126,165,430,525,1650.f,220.f,.07f,false,9.37f};
// VQ35DE. axcPTBjG2tE at 124.65 and 141.84 s: wider sweep and softer return.
inline constexpr ShiftProfile g35Shift{
    carKey(0xD8AD81C94214C243ULL),"FR36",4140,.85f,2350,460,.16f,.044f,
    280,350,400,495,180,235,540,650,1750.f,245.f,.075f,false,4.69f};
// 10R80 Mustang GT. NbcDWMYQ26Q at 77.83 and 321.77, gradual rise.
inline constexpr ShiftProfile gtShift{
    carKey(0x72D7BF7ED381CA0CULL),"Mustang GT",3900,1.15f,1850,265,.105f,.052f,
    275,335,390,468,170,220,505,625,1650.f,220.f,.07f,true,4.10f};
// LT2 Stingray. jOSI-ga0bAE at 143.53 and 216.22, quick DCT catch.
inline constexpr ShiftProfile c8Shift{
    carKey(0x96F79E5E3405B7E9ULL),"C8",3600,1.35f,1900,310,.125f,.043f,
    160,205,250,312,100,132,385,465,1650.f,220.f,.07f,false,3.12f};
// IMGXc0LvhLs, 141.62 and 176.67 s: 120-205 and 145-185 Hz.
// 8HP70, broad 200-250 ms climb with a level catch.
inline constexpr ShiftProfile chargerShift{
    carKey(0x006FB8715D528CAEULL),"Charger 392",3900,1.f,1850,285,.11f,.022f,
    205,250,315,400,125,165,465,560,1650.f,220.f,.07f,true,2.93f};
// lsrI1HG4q4Y, 81.82 and 252.54 s: 100-130-120 and 220-360-335 Hz.
// Quick PDK catch. The observed peak settles by roughly six percent.
inline constexpr ShiftProfile carreraShift{
    carKey(0xF061C09618DF81F2ULL),"Carrera S",4200,.92f,1850,260,.105f,.064f,
    100,135,305,395,65,88,420,505,1650.f,220.f,.07f,false,2.72f};
// F87 M2 N55 DCT. RN6Lgx97Sos 90.47 / 104.14 and 2vah6XGRnbQ
// 195.25. Short catch, longer settling on a light-pedal lift.
inline constexpr ShiftProfile m2Shift{
    carKey(0x321B763D05866BADULL),"M2",3900,1.1f,1850,265,.105f,.035f,
    135,185,270,350,85,120,410,495,1650.f,220.f,.07f,false,3.45f};
// 2UR-GSE eight-speed. fdEL5FhmAeM 23.94 and EhRz7p6RJ5c 19.96.
// Longer rise into the V8 note, then a smooth return.
inline constexpr ShiftProfile rcfShift{
    carKey(0xCAD62DB35E82D608ULL),"RC F",3975,1.06f,1900,295,.11f,.048f,
    220,280,355,440,140,180,495,590,1650.f,225.f,.07f,true,5.24f};
// LP610-4 LDF. Vc9ryByQpzw 8.00 / 9.76 and cMY2CBPaFAA 141.38.
// 3960 rpm mid anchor: allow the V10 to sweep through its high band.
inline constexpr ShiftProfile huracanShift{
    carKey(0xC5DFEB180225A12AULL),"Huracan",3960,1.22f,1950,290,.11f,.071f,
    155,205,315,385,92,125,435,515,1700.f,230.f,.07f,false,3.97f,2.15f};
// Urus 4.0 TT. RJgAaiNp5PY 14.88 / 42.74, 4dZwKcd1lGE 5.65.
// Broad converter-auto ramp, with a less pronounced overshoot than the V10.
inline constexpr ShiftProfile urusShift{
    carKey(0xA01897A6CC17886AULL),"Urus",3825,.98f,1750,255,.105f,.038f,
    245,315,385,480,150,200,525,635,1600.f,215.f,.07f,true,3.26f};
// R32 5MT. 22PS8PKJdWM 44.70 / 58.34: broad rise to 155 Hz, then 145.
inline constexpr ShiftProfile rb26Shift{
    carKey(0xD3A19CECE719C563ULL),"R32",4700,.95f,2100,330,.125f,.065f,
    310,365,465,535,195,240,575,675,1700.f,230.f,.07f,true,5.38f};
// FK8 rev-match. Ip2PXmijEE4 194.17: 105-135-130 Hz. e6UAl21YKJs 3.72.
inline constexpr ShiftProfile fk8Shift{
    carKey(0x370BE17E0B6B7ED5ULL),"Type R",3900,1.05f,1950,285,.11f,.037f,
    145,190,305,385,90,125,425,515,1650.f,220.f,.07f,false,2.59f,1.88f};
// W213 MCT. tpzhiyfj8o0 218.94 / 228.80: quick 130-170 Hz step, flat catch.
inline constexpr ShiftProfile e63Shift{
    carKey(0xFC18BB001EEEAB2FULL),"E63 S",3825,1.12f,1800,255,.10f,.019f,
    125,170,255,330,78,110,395,485,1600.f,210.f,.07f,false,2.31f};
// F95 8HP. qr9FfFbI5ow 248.69: 120-175-165 Hz. Co91DER7n08 180.68.
inline constexpr ShiftProfile x5mShift{
    carKey(0x98DF87F7F6F8963DULL),"X5 M",4425,1.f,1750,260,.105f,.057f,
    220,285,360,450,135,185,490,595,1600.f,215.f,.07f,true,3.30f};
// 8.4 V10 6MT. 6yko25cRB20 33.11: 110-165-160 Hz. Soft manual return.
inline constexpr ShiftProfile viperShift{
    carKey(0x4892BE1F9E76DE37ULL),"Viper",4200,.90f,1850,315,.12f,.032f,
    260,325,430,510,165,215,555,655,1650.f,230.f,.07f,true,4.05f};
// SV ISR. ul_HVALBrAA 92.10 / 129.68: 120-190-170 and 530-605-570 Hz.
inline constexpr ShiftProfile aventadorShift{
    carKey(0xB6D4DCD1E5ACCBE0ULL),"Aventador SV",4200,1.21f,2000,300,.115f,.069f,
    185,230,325,405,110,145,450,540,1700.f,230.f,.07f,false,5.11f,2.07f};
// 8V S tronic. -qaLGePcfZM 26.20: 110-140 Hz with a short plateau.
inline constexpr ShiftProfile rs3Shift{
    carKey(0x973E6181F0D879DDULL),"RS3",4320,1.1f,1850,270,.105f,.031f,
    170,215,335,415,105,140,465,560,1650.f,215.f,.07f,false,6.01f};
// B9 Tiptronic. 4s4kD3HpQEs 42.30 / 99.15: broad sweep, 165-145 Hz return.
inline constexpr ShiftProfile rs5Shift{
    carKey(0x23C17EE8ED35894AULL),"RS5",4300,1.02f,1800,265,.105f,.055f,
    230,290,385,465,145,185,525,610,1600.f,215.f,.07f,true,3.28f};
// LT4 8L90. gvItN1nayJU 160.67 and yvaSECSvQOM 186.89: 105-130 and 140-190-175 Hz.
inline constexpr ShiftProfile ctsvShift{
    carKey(0xFD47A5EC186F2E11ULL),"CTS-V",4425,1.12f,1850,280,.11f,.047f,
    215,275,350,440,135,180,485,585,1650.f,220.f,.07f,true,3.58f};
// XE Quickshift. FEWCXFl6x2k 379.12: 115-170-160 Hz. ukxDGfERemo 96.68.
inline constexpr ShiftProfile project8Shift{
    carKey(0x910B1F8191B0BE04ULL),"Project 8",4200,1.08f,1850,275,.11f,.058f,
    155,205,305,390,97,133,440,535,1650.f,220.f,.07f,true,5.09f};
// 718 S PDK. IxfCAgjApmY 16.74: quick 215-190 Hz decay.
inline constexpr ShiftProfile caymanShift{
    carKey(0x45F41128D3E3CCE2ULL),"Cayman S",4350,.94f,1900,265,.105f,.069f,
    115,155,265,345,72,102,390,475,1650.f,220.f,.07f,false,3.29f};
// California DCT. gOKoU5AoVeM 86.99 / QEebnPrjREU 240.04: short attack and level catch.
inline constexpr ShiftProfile californiaShift{
    carKey(0xAB50F48174204E80ULL),"California",4050,1.18f,2000,295,.115f,.031f,
    140,190,295,375,87,125,425,515,1700.f,225.f,.07f,false,3.13f,2.02f};
// W212 MCT. PIoyWQZRJ_g 79.50 / TWtq2IttLYA 63.46: quick catch, falling tail.
inline constexpr ShiftProfile w212Shift{
    carKey(0x503D4B6178ED53FFULL),"W212",4200,1.12f,1800,270,.105f,.058f,
    175,230,340,425,108,150,465,555,1600.f,215.f,.07f,true,5.56f};
// G63 9-speed. MSfl51xBZbI 47.15 and c9RUVK2pGWU 54.74: 130-160 and 110-170-155 Hz.
inline constexpr ShiftProfile g63Shift{
    carKey(0x2E0B7176D1978A5CULL),"G63",4125,.95f,1750,255,.105f,.052f,
    245,310,390,485,150,195,530,635,1600.f,210.f,.07f,true,4.36f};
// Macan PDK. _GweG1koh1o 181.58 and pJqnl0gjVrE 117.32: lower band peaks at 160/140 Hz.
inline constexpr ShiftProfile macanShift{
    carKey(0x233129AD7F008CCFULL),"Macan Turbo",4100,1.f,1850,270,.105f,.057f,
    165,215,310,390,98,132,435,530,1650.f,220.f,.07f,false,5.96f};
// IS300 2JZ-GE. mi7J6zZcNTw 190.58: wide 130-220-215 Hz sweep.
inline constexpr ShiftProfile is300Shift{
    carKey(0x17E47FD641C94862ULL),"IS300",4200,.84f,1900,325,.13f,.026f,
    315,375,465,550,205,245,590,685,1700.f,230.f,.07f,true,7.14f};
// E30 M3. oGoSQUtggxc 357.61: 105-150-145 Hz, broad manual climb.
inline constexpr ShiftProfile e30Shift{
    carKey(0x4956E53AFB9AE09AULL),"E30 M3",4050,.98f,2000,315,.125f,.037f,
    265,325,420,510,170,210,545,645,1700.f,230.f,.07f,true,3.39f,1.85f};
// AE86. gHRuHjOV1_E 81.50: 150-210-205 Hz. Keep room for 4A-GE high revs.
inline constexpr ShiftProfile ae86Shift{
    carKey(0x4C4015FEB328AF2CULL),"AE86",3900,1.07f,2050,325,.13f,.029f,
    280,340,425,510,175,220,560,650,1700.f,230.f,.07f,true,2.53f,2.05f};
// Diablo 5MT. 67oxCP7F0_k 54.49 and CrML5RmotuI 3.68: 110-155 and 100-160 Hz.
inline constexpr ShiftProfile diabloShift{
    carKey(0x541613F9417C82BAULL),"Diablo",4400,1.02f,2000,340,.13f,.036f,
    290,355,450,525,180,230,570,660,1700.f,230.f,.07f,true,4.18f};
// F512 M manual. Q2RCt8rzMpc 61.24 and THSLv9GlbNM 18.52: 105-160 and 160-145 Hz.
inline constexpr ShiftProfile f512mShift{
    carKey(0xA7F6AF9F0637077CULL),"F512 M",4200,1.07f,2000,330,.125f,.055f,
    270,335,425,505,175,215,555,650,1700.f,230.f,.07f,true,3.76f,1.90f};
// Senna SSG. Wb-7-P_Y5wY 417.54: 140-180-175 Hz. 7g71mswtxA4 9.87: 270-260 Hz.
inline constexpr ShiftProfile sennaShift{
    carKey(0x9132B1FA6B156C7CULL),"Senna",4800,1.10f,1900,265,.105f,.033f,
    125,165,255,325,79,105,380,465,1650.f,215.f,.07f,false,2.59f};
// SF90 DCT. lkML0Wh26Og 349.65 and tzNTmd9Ipos 224.22: 155-195-190 and 125-230 Hz.
inline constexpr ShiftProfile sf90Shift{
    carKey(0xFC18EF4CCE88602DULL),"SF90",4500,1.14f,1900,260,.105f,.027f,
    140,185,270,340,85,115,395,475,1650.f,215.f,.07f,false,3.14f,1.89f};
// C7 LT1. jQwmjZ98fbE 73.43 and Yk1sLBuWeuI 278.33: 145-220 and 105-155 Hz.
inline constexpr ShiftProfile c7Shift{
    carKey(0xEAAF21F38026627DULL),"C7",4350,1.06f,1850,285,.11f,.037f,
    225,285,370,445,145,180,495,590,1650.f,220.f,.07f,true,2.20f};
// Cobra R 6MT. wAmRy9DQsPo 52.20 / 86.27: 130-120 and 130-125 Hz catches.
inline constexpr ShiftProfile cobrarShift{
    carKey(0xC9B18CF6B7CCF553ULL),"Cobra R",4275,1.f,1900,315,.12f,.051f,
    275,340,430,520,175,220,555,660,1650.f,230.f,.07f,true,2.68f};
// CG3yoviDPVM 66.47 s: 120-160-155 Hz. Quick SMG catch, longer lift.
inline constexpr ShiftProfile m6Shift{
    carKey(0x460AE9E4BC7992D1ULL),"M6 V10",4260,1.06f,1900,275,.105f,.045f,
    160,215,295,385,100,137,435,530,1650.f,220.f,.07f,false,4.12f,1.98f};
// fNRMTm9xOrs 128.84 s: 100-140-135 Hz. XA9KlCYqn0M 379.22 s: 95-145 Hz.
inline constexpr ShiftProfile durangoShift{
    carKey(0x879E06ECBD2569E2ULL),"Durango SRT",3975,1.f,1800,245,.096f,.037f,
    195,260,340,435,122,164,470,570,1600.f,215.f,.07f,true,3.83f};
// P3ZA1TiFRuY 127.34 s: 120-160-155 Hz. vUM1ZxvzjRU 56.45 s: broad 100-125 Hz rise.
inline constexpr ShiftProfile hemi300Shift{
    carKey(0x3907B800D6180FB1ULL),"300C",3975,.88f,1750,255,.105f,.034f,
    245,310,405,495,158,202,540,625,1550.f,220.f,.07f,true,2.04f};
// noJgGoyt6vM 83.84 s: 105-125-120 Hz. Softer return on the W12.
inline constexpr ShiftProfile w12Shift{
    carKey(0xD97CB42A0C5CC67DULL),"Continental GT",3900,.85f,1800,260,.10f,.041f,
    170,225,310,395,112,153,455,545,1600.f,215.f,.07f,false,3.17f};
// w54RRWMO8-g 324.23 s: 100-120-115 Hz. JBJFnU2v02o 22.76 s: 95-115-110 Hz.
inline constexpr ShiftProfile esvShift{
    carKey(0xE10EC77986103679ULL),"Escalade ESV",3975,.82f,1750,225,.09f,.028f,
    235,300,405,485,160,205,555,625,1550.f,205.f,.07f,true,3.43f};
// 6atZbD0I6yo 50.60 s: 85-115-110 Hz, 129.14 s: 180-230 Hz.
inline constexpr ShiftProfile raptorShift{
    carKey(0x72FF33CB56CBAFCBULL),"Raptor",4100,.96f,1750,235,.092f,.035f,
    185,250,335,430,117,165,470,565,1550.f,205.f,.07f,true,2.76f};
// Eclipse 4G63. rCUFLOsCv_k 26.51 s: 85-135-125 Hz. afsRhGaH6wQ 105.74 s: 95-170-165 Hz.
inline constexpr ShiftProfile gstShift{
    carKey(0xAB82B7E169E2278EULL),"Eclipse GS-T",3900,1.01f,1950,305,.12f,.056f,
    275,345,415,525,170,215,555,665,1700.f,230.f,.07f,true,3.54f,1.88f};
// Aristo 2JZ. rVxM7ieQ1iE 168.20 s: 80-110-100 Hz. KLUtAHlSu68 12.56 s: 200-265-250 Hz.
inline constexpr ShiftProfile aristoShift{
    carKey(0x096412BE222F408BULL),"Aristo V300",3500,.93f,1750,270,.105f,.045f,
    235,305,385,480,155,195,530,625,1550.f,220.f,.07f,true,3.89f,1.97f};
// S197 Coyote. FxJ2X9efKOk 27.38 s: 255-295-285 Hz. -1mVZ9fj3_k 25.67 s: 115-135-130 Hz.
inline constexpr ShiftProfile s197Shift{
    carKey(0x01A1AE9AB2380F78ULL),"S197 GT",4425,1.08f,1850,285,.105f,.041f,
    230,295,375,455,145,188,505,595,1650.f,220.f,.07f,true,2.96f};
// Air-cooled 3.2. KfguFKrAyGY 221.36 s: 140-175-170 Hz. 3EUMBB7COEQ 114.35 s: 110-160-155 Hz.
inline constexpr ShiftProfile air911Shift{
    carKey(0xD13C87879EDBAE35ULL),"Carrera 3.2",3900,1.03f,1900,305,.115f,.034f,
    255,320,405,500,165,205,545,645,1650.f,225.f,.07f,true,2.56f};
// Cullinan. LOqM_HFdliQ 6.62 s: 220-265-260 Hz. QFHzhQmqzb0 20.63 s: 180-295-285 Hz.
inline constexpr ShiftProfile cullinanShift{
    carKey(0xDFEDAFE6AF0544CAULL),"Cullinan",3500,.74f,1650,225,.088f,.019f,
    220,285,395,475,160,200,545,635,1500.f,200.f,.07f,true,4.08f};
// A7 S tronic. uTQQrPLZed8 29.54 s: 155-190-185 Hz. Z7dXNVHpfoI 22.73 s: 85-120-115 Hz.
inline constexpr ShiftProfile a7Shift{
    carKey(0xDA58F0E6EFC40711ULL),"A7 55 TFSI",3900,.92f,1800,245,.095f,.029f,
    155,205,290,375,101,137,420,515,1600.f,210.f,.07f,false,4.30f};
// Zerouno. Bsyg-EhXThE 30.65 s: 165-230-220 Hz catch.
inline constexpr ShiftProfile zeroShift{
    carKey(0xE2DB600C92AC9F01ULL),"Zerouno V10",4980,1.05f,1950,265,.105f,.046f,
    145,195,280,365,92,125,405,495,1650.f,215.f,.07f,false,5.05f};
// P530. 8uiG0eWhFS8 130.07 s: 75-105-100 Hz. gp343N-uO2g 2.12 s: 85-120-115 Hz.
inline constexpr ShiftProfile p530Shift{
    carKey(0x40992EE4E6B8203DULL),"Range Rover P530",3750,.83f,1700,230,.094f,.037f,
    195,255,355,435,135,174,490,580,1550.f,210.f,.07f,true,3.48f};
// Navigator. JFHsKEOzsgI 390.29 s: 80-95-90 Hz. 3Y37wsZQhmw 8.39 s: 165-225-215 Hz.
inline constexpr ShiftProfile navShift{
    carKey(0x0969E976D376E60BULL),"Navigator L",3600,.81f,1650,225,.090f,.034f,
    200,265,365,445,137,181,510,595,1500.f,205.f,.07f,true,3.68f};
// 2009 Suburban. 1gTcaBeOD_w 90.83 s: wide 125-255-245 Hz climb.
inline constexpr ShiftProfile subShift{
    carKey(0x1226EFAFEE3CCE80ULL),"Suburban 5.3",3900,.85f,1750,260,.102f,.049f,
    285,355,445,530,185,235,580,680,1550.f,215.f,.07f,true,5.72f};
// 2016 Suburban. GhBrcnpNLmQ 115.85 s: 135-190-185 Hz catch.
inline constexpr ShiftProfile ltzShift{
    carKey(0xEAA63C6E490A96D5ULL),"Suburban LTZ",4050,.90f,1750,245,.097f,.028f,
    220,280,380,455,146,190,525,610,1550.f,210.f,.07f,true,3.58f};
// Tundra. BjEQBUQ0i_4 25.82 s: extended 120-230-220 Hz rise.
inline constexpr ShiftProfile tundraShift{
    carKey(0xDEAC79748CD8CB2CULL),"Tundra 5.7",3375,.91f,1800,265,.104f,.043f,
    300,370,465,550,193,240,600,690,1600.f,220.f,.07f,true,4.83f};
// Silverado. SmVJs7cyJSw 7.82 s: 75-100-95 Hz.
inline constexpr ShiftProfile silverShift{
    carKey(0x896C98E9E590C2EBULL),"Silverado 5.3",4125,.88f,1750,245,.095f,.048f,
    230,300,390,470,153,197,530,625,1550.f,210.f,.07f,true,4.57f};
// Ram. EcDpW-Loubw 338.27 s: 105-125-120 Hz. -_Gc-9z-Fc4 130.79 s: 205-240-235 Hz.
inline constexpr ShiftProfile ramShift{
    carKey(0x090032E09079F6FEULL),"Ram 1500 HEMI",3225,.94f,1700,235,.093f,.031f,
    205,275,355,450,132,178,505,605,1550.f,210.f,.07f,true,2.50f,1.85f};
// Wrangler. timeMeIln1o 7.85 s: 125-220-215 Hz. zewtTwz2TD4 167.78 s: 85-155-150 Hz.
inline constexpr ShiftProfile jkShift{
    carKey(0xBFB1B6CF400D352AULL),"Wrangler JK",3700,.93f,1850,270,.11f,.033f,
    270,335,415,510,177,218,565,655,1600.f,220.f,.07f,true,3.51f};
// Charger R/T. Phsq2IZGoA8 76.17 s: 155-190-180 Hz. LZtECi9bnUk 61.37 s: 305-375-360 Hz.
inline constexpr ShiftProfile rtShift{
    carKey(0x4A107770FE63D53AULL),"Charger RT 5.7",3450,1.02f,1800,270,.103f,.045f,
    210,280,370,455,135,185,510,595,1550.f,215.f,.07f,true,2.05f};
// Divo W16. pmoistrxTeA 46.28 s: 180-220-205 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile divoShift{
    carKey(0x98616824B640027AULL),"Divo W16",4275,1.02f,1900,255,.101f,.041f,
    175,245,350,440,115,160,485,575,1600.f,210.f,.07f,false,2.47f};
// Dawn V12. XRIs_3u8CHE 16.46 s: 130-200-175 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile dawnShift{
    carKey(0xE35F4C932B2E9C3FULL),"Dawn V12",3600,.82f,1650,230,.09f,.045f,
    195,270,365,455,130,182,510,605,1500.f,205.f,.07f,true,4.45f};
// GLS 550. UXtrE6zLwTw 53.39 s: 110-135-130 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile glsShift{
    carKey(0x4BAA0F622BBAB2ADULL),"GLS 550",4275,.85f,1650,230,.093f,.037f,
    240,305,410,495,160,205,540,640,1500.f,205.f,.07f,true,3.50f};
// Range Rover Sport 5.0. RRRxwQ3suSM 16.19 s: 90-130-115 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile rrsShift{
    carKey(0xAC66DA55BED1EB5FULL),"Range Rover Sport 5.0",3075,.92f,1750,245,.097f,.049f,
    205,270,400,485,133,175,550,640,1550.f,210.f,.07f,true,2.74f,2.10f};
// Impala SS LT1. VIEWtpJUr8s 320.66 s: 95-115-110 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile ss95Shift{
    carKey(0xA8F68CE7E46E0D83ULL),"Impala SS LT1",3300,.91f,1650,235,.093f,.043f,
    230,300,430,505,148,195,575,665,1500.f,205.f,.07f,true,5.17f};
// Mustang 289. HF_zU_RNCKg 107.21 s: 110-130-125 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile ponyShift{
    carKey(0x5C47104599AA0B25ULL),"Mustang 289",3450,.96f,1700,255,.101f,.038f,
    295,365,455,540,190,240,595,685,1550.f,215.f,.07f,true,3.64f};
// Sting Ray 327. z3AeiL9z504 136.73 s: 85-125-110 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile c2Shift{
    carKey(0xD71B36A1BD18A62CULL),"Sting Ray 327",3450,1.01f,1800,260,.102f,.05f,
    250,320,425,515,160,206,565,660,1600.f,215.f,.07f,true,5.66f};
// Challenger 440. UDSYKlXHb8E 9.47 s: 145-175-160 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile challShift{
    carKey(0x89A0FB6C8537830EULL),"Challenger 440",3450,.98f,1700,250,.096f,.047f,
    210,285,405,490,140,190,555,645,1550.f,210.f,.07f,true,4.01f};
// Accord J35. 7mhG7zcOGDA 279.65 s: 75-120-110 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile j35Shift{
    carKey(0x08B52B6B0C6D8F2CULL),"Accord J35",3800,.92f,1850,255,.103f,.045f,
    195,265,365,455,130,175,505,595,1600.f,215.f,.07f,true,4.38f};
// Vib0XnlI9WQ 8.09s 105-160-145Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile cam30Shift{
    carKey(0x3E06C57806FDECD2ULL),"Camry 3.0 1MZ-FE",4500,0.82f,1800,380,.095f,0.050f,
    190,260,355,445,124,169,505,595,1650.f,210.f,.07f,true,6.00f,1.80f};
// Bronco 2.7. g23wCMbmXQM 50.18 s: 65-100-95 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile broncoShift{
    carKey(0x1798B68C10F9C5D6ULL),"Bronco 2.7",3800,.86f,1700,240,.094f,.044f,
    210,280,390,475,138,185,535,620,1550.f,210.f,.07f,true,6.f};
// Crown Victoria 4.6. 1JQodNIQBG4 283.82 s: 165-275-270 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile vicShift{
    carKey(0xBF0A70C52349C98FULL),"Crown Victoria 4.6",3075,.88f,1700,230,.092f,.025f,
    285,355,440,520,185,235,585,675,1500.f,205.f,.07f,true,2.50f};
// Durango 5.9. i8wYYGHVOvo 89.78 s: 105-125-120 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile magnumShift{
    carKey(0x109C27150483CB0FULL),"Durango 5.9",3225,.87f,1650,230,.091f,.033f,
    240,315,415,505,156,205,560,660,1500.f,205.f,.07f,true,2.49f};
// RAV4 2.5. 7o7TfX0lRSY 4.1 s: 105-150-140 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile ravShift{
    carKey(0xF6A2671DB763F034ULL),"RAV4 2.5",4350,.80f,1750,245,.096f,.04f,
    205,280,405,490,132,188,545,640,1550.f,210.f,.07f,true,6.f};
// Daytona Coupe 289. J_X27Ied0c4 288.11 s: 120-170-160 Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile daytonaShift{
    carKey(0x7BC49229355A3150ULL),"Daytona Coupe 289",4275,1.04f,1900,265,.106f,.049f,
    205,275,355,440,135,180,490,580,1650.f,215.f,.07f,true,4.85f};
// OjIh2lS6tcQ 206.42s 90-140-135Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile taurShift{
    carKey(0xE72C86983FEF4C16ULL),"Taurus 3.5",3800,.88f,1800,245,.097f,.036f,
    255,320,395,480,165,210,530,615,1550.f,210.f,.07f,true,3.08f};
// coMLGA4sRNo 20.13s 80-115-110Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile explShift{
    carKey(0xAB8A9425D879B1C4ULL),"Explorer Sport 3.5",3800,.91f,1750,245,.094f,.045f,
    205,270,375,455,130,175,520,610,1550.f,210.f,.07f,true,5.92f};
// 2fr9Id_mp_U 10.21s 125-190-170Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile tracShift{
    carKey(0xF8725D4D916C3935ULL),"Sport Trac 4.6",4350,.88f,1700,240,.092f,.05f,
    255,320,405,490,165,210,545,635,1500.f,205.f,.07f,true,5.06f};
// 6JqYaxwhR20 23.97s 180-220-205Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile novaShift{
    carKey(0x4D2A4F546914F0A4ULL),"Nova 350",3150,.97f,1700,245,.097f,.049f,
    245,315,395,485,160,205,545,635,1550.f,210.f,.07f,true,2.8f};
// XL8UWYXUNBo 6.33s 135-190-170Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile c10Shift{
    carKey(0x3A3B70BC9FAEDEE9ULL),"C10 350",3375,.9f,1650,235,.093f,.048f,
    285,355,445,530,185,230,580,675,1500.f,205.f,.07f,true,3.1f};
// 6_VXeDj3e-w 51.77s 130-165-160Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile ram95Shift{
    carKey(0x9F29DF31FB88898FULL),"Ram 5.9",2850,.87f,1650,230,.091f,.031f,
    275,345,425,505,180,225,570,655,1500.f,205.f,.07f,true,2.23f};
// FUjeCxcgee4 133.61s 80-110-100Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile c20Shift{
    carKey(0x5003005B5D442414ULL),"C20 454",3225,.88f,1650,230,.091f,.048f,
    250,320,410,495,165,210,560,650,1500.f,205.f,.07f,true,6.f};
// mKaVZYLGZrs 2.90s 135-170-160Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile xltShift{
    carKey(0xA50F1E0137DD851FULL),"Explorer XLT 4.0",3300,.83f,1700,235,.093f,.042f,
    200,270,390,465,132,178,525,625,1500.f,205.f,.07f,true,3.44f};
// ZAzSj0tpym8 42.71s 185-230-220Hz contour. Pedal timing modeled.
inline constexpr ShiftProfile cv55Shift{
    carKey(0xE5735C4129014981ULL),"Crown Victoria 272",2550,.89f,1650,230,.09f,.042f,
    220,295,405,490,145,195,550,640,1500.f,205.f,.07f,true,3.98f,1.82f};
// 1RzEKUvuyUo 9.77s 125-215-205Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile ta77Shift{
    carKey(0x7D409A35DAD5745BULL),"Firebird 400",3525,0.96f,1650,230,.095f,0.049f,
    185,255,350,440,120,166,500,590,1500.f,210.f,.07f,true,3.43f,1.80f};
// SBBECyPJg1o 9.01s 60-80-70Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile ta82Shift{
    carKey(0xFD7543F31248CA3AULL),"Trans Am 305",3375,0.91f,1650,230,.095f,0.050f,
    215,285,380,470,140,185,530,620,1500.f,210.f,.07f,true,3.32f,1.80f};
// ezlUPsoWMx0 168.57s 65-85-80Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile chevelleShift{
    carKey(0x3D45E1E69EC09232ULL),"Chevelle 350",3150,0.96f,1700,280,.095f,0.050f,
    230,300,395,485,150,195,545,635,1550.f,210.f,.07f,true,3.05f,1.80f};
// 8OZ-ij8sr64 27.05s 75-90-85Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile elcamShift{
    carKey(0x0BF60E4074345147ULL),"El Camino 350",3750,0.93f,1700,280,.095f,0.050f,
    265,335,430,520,172,218,580,670,1550.f,210.f,.07f,true,3.88f,1.80f};
// nEzb-LjTSDw 247.93s 65-80-75Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile cutlassShift{
    carKey(0x48AE8B3AD2BCF538ULL),"442 400",3525,0.96f,1700,280,.095f,0.050f,
    285,355,450,540,185,231,600,690,1550.f,210.f,.07f,true,4.72f,1.80f};
// 1-fRZNaQ894 25.09s 90-105-100Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile amcShift{
    carKey(0xA6476A758597B199ULL),"Javelin 401",3300,0.98f,1700,280,.095f,0.050f,
    220,290,385,475,143,189,535,625,1550.f,210.f,.07f,true,4.17f,1.80f};
// 8iAtdSjOmMg 8.69s 145-200-185Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile rivShift{
    carKey(0x5E9E7A5F19DC7A1AULL),"Riviera 425",2925,0.9f,1650,230,.095f,0.050f,
    235,305,400,490,153,198,550,640,1500.f,210.f,.07f,true,2.81f,1.80f};
// Gjcu2HlB9mI 322.45s 65-80-75Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile lincolnShift{
    carKey(0x6B51DDE796318472ULL),"Continental 430",3000,0.8f,1650,230,.095f,0.050f,
    310,380,475,565,202,247,625,715,1500.f,210.f,.07f,true,2.97f,1.80f};
// 8rt42R2RbxY 26.77s 105-140-125Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile k10Shift{
    carKey(0xFDC2384703533C75ULL),"K10 350",2700,0.86f,1650,230,.095f,0.050f,
    295,365,460,550,192,237,610,700,1500.f,210.f,.07f,true,5.72f,1.87f};
// NM1DT60FWwg 208.57s 110-145-140Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile hiluxShift{
    carKey(0xE6D023B848F1A02CULL),"Hilux 22R",3150,0.78f,1700,280,.095f,0.036f,
    280,350,445,535,182,228,595,685,1550.f,210.f,.07f,true,6.00f,1.80f};
// SQQsyOW5gKQ 17.01s 80-140-125Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile q45Shift{
    carKey(0xF859BABFBA9680C7ULL),"Q45 VK45DE",4050,0.88f,1800,380,.095f,0.050f,
    215,285,380,470,140,185,530,620,1650.f,210.f,.07f,true,3.55f,1.80f};
// M22aP3m9DHM 3.21s 125-165-150Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile e4Shift{
    carKey(0xF213540D1A44A7F7ULL),"Eclipse GT 6G75",3800,0.94f,1800,380,.095f,0.050f,
    270,340,435,525,176,221,585,675,1650.f,210.f,.07f,true,3.88f,1.80f};
// V_12ZVoKF6g 108.49s 95-120-115Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile patrolShift{
    carKey(0xFDF0D712CD97F52CULL),"Patrol TB42",3100,0.82f,1650,230,.095f,0.043f,
    245,315,410,500,159,205,560,650,1500.f,210.f,.07f,true,5.43f,1.80f};
// xBkmez9xPDw 11.13s 125-140-135Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile f100Shift{
    carKey(0xC5101D817A676095ULL),"F100 Y-block 272",2550,0.86f,1650,230,.095f,0.037f,
    305,375,470,560,198,244,620,710,1500.f,210.f,.07f,true,5.32f,1.90f};
// uNztu4ss7cc 17.01s 70-95-90Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile mk8Shift{
    carKey(0x6CA96923A869BA29ULL),"Mark VIII 4.6",3450,0.9f,1700,280,.095f,0.050f,
    275,345,440,530,179,224,590,680,1550.f,210.f,.07f,true,3.80f,1.80f};
// qdOEC4XIgwY 100.41s 125-175-160Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile reattaShift{
    carKey(0xEBFC100021CE01E2ULL),"Reatta 3800",3300,0.8f,1650,230,.095f,0.050f,
    210,280,375,465,137,182,525,615,1500.f,210.f,.07f,true,5.84f,1.80f};
// zvoD7l8hk4M 66.77s 100-130-115Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile stsShift{
    carKey(0x334A71C4C0F2E29EULL),"Seville STS 4.6",4200,0.92f,1800,380,.095f,0.050f,
    200,270,365,455,130,176,515,605,1650.f,210.f,.07f,true,2.72f,1.80f};
// 15Ol0ahShMk 2.33s 140-270-260Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile rancheroShift{
    carKey(0x65A46D35B8A9CFADULL),"Ranchero 351C",3525,0.93f,1700,280,.095f,0.038f,
    260,330,425,515,169,215,575,665,1550.f,210.f,.07f,true,6.00f,1.80f};
// Nd_t8huAXM0 84.77s 55-85-80Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile f250Shift{
    carKey(0x272CFEA2B47C0A26ULL),"F250 390 FE",3150,0.84f,1650,230,.095f,0.050f,
    300,370,465,555,195,241,615,705,1500.f,210.f,.07f,true,6.00f,1.80f};
// rwDAtxnbsxU 2.25s 350-420-390Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile rangerShift{
    carKey(0x2C53994D504CB073ULL),"Ranger 2.3",4200,0.9f,1700,280,.095f,0.050f,
    190,260,355,445,124,169,505,595,1550.f,210.f,.07f,true,3.54f,1.80f};
// qsfERz6NFMg 61.77s 70-95-90Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile eldo59Shift{
    carKey(0xE0E74980BEB45423ULL),"Eldorado 390",2925,0.86f,1650,230,.095f,0.050f,
    280,350,445,535,182,228,595,685,1500.f,210.f,.07f,true,6.00f,1.80f};
// ZwWwlcMN8hE 352.49s 250-370-365Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile eldo77Shift{
    carKey(0x3FF96578A9E94CCEULL),"Eldorado 425",2700,0.88f,1650,230,.095f,0.014f,
    245,315,410,500,159,205,560,650,1500.f,210.f,.07f,true,6.00f,1.80f};
// 5EsehO0VcV8 15.33s 115-150-140Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile ht41Shift{
    carKey(0x8DB3B5E206EACA67ULL),"Fleetwood HT4100",2550,0.83f,1650,230,.095f,0.050f,
    285,355,450,540,185,231,600,690,1500.f,210.f,.07f,true,5.64f,1.80f};
// GayTISF3eUk 21.29s 85-120-110Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile malibuShift{
    carKey(0x606B327520962239ULL),"Malibu 305",2925,0.92f,1650,230,.095f,0.050f,
    295,365,460,550,192,237,610,700,1500.f,210.f,.07f,true,3.24f,1.80f};
// I6XsCjkodRc 0.53s 135-205-190Hz. Modeled brake and coast timing.
inline constexpr ShiftProfile crxShift{
    carKey(0x2C2AED8CDC208C27ULL),"CRX Si 1.5",4650,0.91f,1800,380,.095f,0.050f,
    275,345,440,530,179,224,590,680,1650.f,210.f,.07f,true,6.00f,1.80f};
struct ShiftLoop { const ShiftProfile* profile; const wchar_t* file; };
inline constexpr ShiftLoop shiftLoops[] = {
    {&demonShift,L"demon_sport_out_mid.wav"},
    {&zl1Shift,L"zl1_stock_out_mid.wav"}, {&zl1Shift,L"zl1_sport_out_mid.wav"},
    {&zl1Shift,L"zl1_street_out_mid.wav"},
    {&g35Shift,L"stock_out_mid.wav"}, {&g35Shift,L"small_out_mid.wav"},
    {&g35Shift,L"bolted_out_mid.wav"}, {&g35Shift,L"street_out_mid.wav"},
    {&gtShift,L"gt_stock_out_mid.wav"},{&gtShift,L"gt_sport_out_mid.wav"},{&gtShift,L"gt_street_out_mid.wav"},
    {&c8Shift,L"c8_stock_out_mid.wav"},{&c8Shift,L"c8_sport_out_mid.wav"},{&c8Shift,L"c8_street_out_mid.wav"},
    {&chargerShift,L"charger_stock_out_mid.wav"},{&chargerShift,L"charger_sport_out_mid.wav"},{&chargerShift,L"charger_street_out_mid.wav"},
    {&carreraShift,L"carrera_stock_out_mid.wav"},{&carreraShift,L"carrera_sport_out_mid.wav"},{&carreraShift,L"carrera_street_out_mid.wav"},
    {&m2Shift,L"m2_stock_out_mid.wav"},{&m2Shift,L"m2_sport_out_mid.wav"},{&m2Shift,L"m2_street_out_mid.wav"},
    {&rcfShift,L"rcf_stock_out_mid.wav"},{&rcfShift,L"rcf_sport_out_mid.wav"},{&rcfShift,L"rcf_street_out_mid.wav"},
    {&huracanShift,L"huracan_stock_out_mid.wav"},{&huracanShift,L"huracan_sport_out_mid.wav"},{&huracanShift,L"huracan_street_out_mid.wav"},
    {&urusShift,L"urus_stock_out_mid.wav"},{&urusShift,L"urus_sport_out_mid.wav"},{&urusShift,L"urus_street_out_mid.wav"},
    {&rb26Shift,L"rb26_stock_out_mid.wav"},{&rb26Shift,L"rb26_sport_out_mid.wav"},{&rb26Shift,L"rb26_street_out_mid.wav"},
    {&fk8Shift,L"fk8_stock_out_mid.wav"},{&fk8Shift,L"fk8_sport_out_mid.wav"},{&fk8Shift,L"fk8_street_out_mid.wav"},
    {&e63Shift,L"e63_stock_out_mid.wav"},{&e63Shift,L"e63_sport_out_mid.wav"},{&e63Shift,L"e63_street_out_mid.wav"},
    {&x5mShift,L"x5m_stock_out_mid.wav"},{&x5mShift,L"x5m_sport_out_mid.wav"},{&x5mShift,L"x5m_street_out_mid.wav"},
    {&viperShift,L"viper_stock_out_mid.wav"},{&viperShift,L"viper_sport_out_mid.wav"},{&viperShift,L"viper_street_out_mid.wav"},
    {&aventadorShift,L"aventador_stock_out_mid.wav"},{&aventadorShift,L"aventador_sport_out_mid.wav"},{&aventadorShift,L"aventador_street_out_mid.wav"},
    {&rs3Shift,L"rs3_stock_out_mid.wav"},{&rs3Shift,L"rs3_sport_out_mid.wav"},{&rs3Shift,L"rs3_street_out_mid.wav"},
    {&rs5Shift,L"rs5_stock_out_mid.wav"},{&rs5Shift,L"rs5_sport_out_mid.wav"},{&rs5Shift,L"rs5_street_out_mid.wav"},
    {&ctsvShift,L"ctsv_stock_out_mid.wav"},{&ctsvShift,L"ctsv_sport_out_mid.wav"},{&ctsvShift,L"ctsv_street_out_mid.wav"},
    {&project8Shift,L"project8_stock_out_mid.wav"},{&project8Shift,L"project8_sport_out_mid.wav"},{&project8Shift,L"project8_street_out_mid.wav"},
    {&caymanShift,L"cayman_stock_out_mid.wav"},{&caymanShift,L"cayman_sport_out_mid.wav"},{&caymanShift,L"cayman_street_out_mid.wav"},
    {&californiaShift,L"california_stock_out_mid.wav"},{&californiaShift,L"california_sport_out_mid.wav"},{&californiaShift,L"california_street_out_mid.wav"},
    {&w212Shift,L"w212_stock_out_mid.wav"},{&w212Shift,L"w212_sport_out_mid.wav"},{&w212Shift,L"w212_street_out_mid.wav"},
    {&g63Shift,L"g63_stock_out_mid.wav"},{&g63Shift,L"g63_sport_out_mid.wav"},{&g63Shift,L"g63_street_out_mid.wav"},
    {&macanShift,L"macan_stock_out_mid.wav"},{&macanShift,L"macan_sport_out_mid.wav"},{&macanShift,L"macan_street_out_mid.wav"},
    {&is300Shift,L"is300_stock_out_mid.wav"},{&is300Shift,L"is300_sport_out_mid.wav"},{&is300Shift,L"is300_street_out_mid.wav"},
    {&e30Shift,L"e30_stock_out_mid.wav"},{&e30Shift,L"e30_sport_out_mid.wav"},{&e30Shift,L"e30_street_out_mid.wav"},
    {&ae86Shift,L"ae86_stock_out_mid.wav"},{&ae86Shift,L"ae86_sport_out_mid.wav"},{&ae86Shift,L"ae86_street_out_mid.wav"},
    {&diabloShift,L"diablo_stock_out_mid.wav"},{&diabloShift,L"diablo_sport_out_mid.wav"},{&diabloShift,L"diablo_street_out_mid.wav"},
    {&f512mShift,L"f512m_stock_out_mid.wav"},{&f512mShift,L"f512m_sport_out_mid.wav"},{&f512mShift,L"f512m_street_out_mid.wav"},
    {&sennaShift,L"senna_stock_out_mid.wav"},{&sennaShift,L"senna_sport_out_mid.wav"},{&sennaShift,L"senna_street_out_mid.wav"},
    {&sf90Shift,L"sf90_stock_out_mid.wav"},{&sf90Shift,L"sf90_sport_out_mid.wav"},{&sf90Shift,L"sf90_street_out_mid.wav"},
    {&c7Shift,L"c7_stock_out_mid.wav"},{&c7Shift,L"c7_sport_out_mid.wav"},{&c7Shift,L"c7_street_out_mid.wav"},
    {&cobrarShift,L"cobrar_stock_out_mid.wav"},{&cobrarShift,L"cobrar_sport_out_mid.wav"},{&cobrarShift,L"cobrar_street_out_mid.wav"},
    {&m6Shift,L"m6_stock_out_mid.wav"},{&m6Shift,L"m6_sport_out_mid.wav"},{&m6Shift,L"m6_street_out_mid.wav"},
    {&durangoShift,L"durango_stock_out_mid.wav"},{&durangoShift,L"durango_sport_out_mid.wav"},
    {&hemi300Shift,L"hemi300_stock_out_mid.wav"},{&hemi300Shift,L"hemi300_sport_out_mid.wav"},
    {&w12Shift,L"w12_stock_out_mid.wav"},{&w12Shift,L"w12_sport_out_mid.wav"},{&w12Shift,L"w12_street_out_mid.wav"},
    {&esvShift,L"esv_stock_out_mid.wav"},{&esvShift,L"esv_sport_out_mid.wav"},{&esvShift,L"esv_street_out_mid.wav"},
    {&raptorShift,L"raptor_stock_out_mid.wav"},{&raptorShift,L"raptor_sport_out_mid.wav"},{&raptorShift,L"raptor_street_out_mid.wav"},
    {&gstShift,L"gst_stock_out_mid.wav"},{&gstShift,L"gst_sport_out_mid.wav"},{&gstShift,L"gst_street_out_mid.wav"},
    {&aristoShift,L"aristo_stock_out_mid.wav"},{&aristoShift,L"aristo_sport_out_mid.wav"},{&aristoShift,L"aristo_street_out_mid.wav"},
    {&s197Shift,L"s197_stock_out_mid.wav"},{&s197Shift,L"s197_sport_out_mid.wav"},{&s197Shift,L"s197_street_out_mid.wav"},
    {&air911Shift,L"air911_stock_out_mid.wav"},{&air911Shift,L"air911_sport_out_mid.wav"},{&air911Shift,L"air911_street_out_mid.wav"},
    {&cullinanShift,L"cullinan_stock_out_mid.wav"},{&cullinanShift,L"cullinan_sport_out_mid.wav"},{&cullinanShift,L"cullinan_street_out_mid.wav"},
    {&a7Shift,L"a7_stock_out_mid.wav"},{&a7Shift,L"a7_sport_out_mid.wav"},{&a7Shift,L"a7_street_out_mid.wav"},
    {&zeroShift,L"zero_stock_out_mid.wav"},{&zeroShift,L"zero_sport_out_mid.wav"},
    {&p530Shift,L"p530_stock_out_mid.wav"},{&p530Shift,L"p530_sport_out_mid.wav"},{&p530Shift,L"p530_street_out_mid.wav"},
    {&navShift,L"nav_stock_out_mid.wav"},{&navShift,L"nav_sport_out_mid.wav"},{&navShift,L"nav_street_out_mid.wav"},
    {&subShift,L"sub_stock_out_mid.wav"},{&subShift,L"sub_sport_out_mid.wav"},{&subShift,L"sub_street_out_mid.wav"},
    {&ltzShift,L"ltz_stock_out_mid.wav"},{&ltzShift,L"ltz_sport_out_mid.wav"},{&ltzShift,L"ltz_street_out_mid.wav"},
    {&tundraShift,L"tundra_stock_out_mid.wav"},{&tundraShift,L"tundra_sport_out_mid.wav"},{&tundraShift,L"tundra_street_out_mid.wav"},
    {&silverShift,L"silver_stock_out_mid.wav"},{&silverShift,L"silver_sport_out_mid.wav"},{&silverShift,L"silver_street_out_mid.wav"},
    {&ramShift,L"ram_stock_out_mid.wav"},{&ramShift,L"ram_sport_out_mid.wav"},{&ramShift,L"ram_street_out_mid.wav"},
    {&jkShift,L"jk_stock_out_mid.wav"},{&jkShift,L"jk_sport_out_mid.wav"},{&jkShift,L"jk_street_out_mid.wav"},
    {&rtShift,L"rt_stock_out_mid.wav"},{&rtShift,L"rt_sport_out_mid.wav"},{&rtShift,L"rt_street_out_mid.wav"},
    {&divoShift,L"divo_stock_out_mid.wav"},{&divoShift,L"divo_sport_out_mid.wav"},
    {&dawnShift,L"dawn_stock_out_mid.wav"},{&dawnShift,L"dawn_sport_out_mid.wav"},{&dawnShift,L"dawn_street_out_mid.wav"},
    {&glsShift,L"gls_stock_out_mid.wav"},{&glsShift,L"gls_sport_out_mid.wav"},{&glsShift,L"gls_street_out_mid.wav"},
    {&rrsShift,L"rrs_stock_out_mid.wav"},{&rrsShift,L"rrs_sport_out_mid.wav"},{&rrsShift,L"rrs_street_out_mid.wav"},
    {&ss95Shift,L"ss95_stock_out_mid.wav"},{&ss95Shift,L"ss95_sport_out_mid.wav"},{&ss95Shift,L"ss95_street_out_mid.wav"},
    {&ponyShift,L"pony_stock_out_mid.wav"},{&ponyShift,L"pony_sport_out_mid.wav"},{&ponyShift,L"pony_street_out_mid.wav"},
    {&c2Shift,L"c2_stock_out_mid.wav"},{&c2Shift,L"c2_sport_out_mid.wav"},{&c2Shift,L"c2_street_out_mid.wav"},
    {&challShift,L"chall_stock_out_mid.wav"},{&challShift,L"chall_sport_out_mid.wav"},{&challShift,L"chall_street_out_mid.wav"},
    {&j35Shift,L"j35_stock_out_mid.wav"},{&j35Shift,L"j35_sport_out_mid.wav"},{&j35Shift,L"j35_street_out_mid.wav"},
    {&cam30Shift,L"cam30_stock_out_mid.wav"},{&cam30Shift,L"cam30_sport_out_mid.wav"},{&cam30Shift,L"cam30_street_out_mid.wav"},
    {&broncoShift,L"bronco_stock_out_mid.wav"},{&broncoShift,L"bronco_sport_out_mid.wav"},{&broncoShift,L"bronco_street_out_mid.wav"},
    {&vicShift,L"vic_stock_out_mid.wav"},{&vicShift,L"vic_sport_out_mid.wav"},{&vicShift,L"vic_street_out_mid.wav"},
    {&magnumShift,L"magnum_stock_out_mid.wav"},{&magnumShift,L"magnum_sport_out_mid.wav"},{&magnumShift,L"magnum_street_out_mid.wav"},
    {&ravShift,L"rav_stock_out_mid.wav"},{&ravShift,L"rav_sport_out_mid.wav"},{&ravShift,L"rav_street_out_mid.wav"},
    {&daytonaShift,L"daytona_stock_out_mid.wav"},{&daytonaShift,L"daytona_sport_out_mid.wav"},{&daytonaShift,L"daytona_street_out_mid.wav"},
    {&taurShift,L"taur_street_out_mid.wav"},
    {&explShift,L"expl_street_out_mid.wav"},
    {&tracShift,L"trac_street_out_mid.wav"},
    {&novaShift,L"nova_street_out_mid.wav"},
    {&c10Shift,L"c10_street_out_mid.wav"},
    {&ram95Shift,L"ram95_street_out_mid.wav"},
    {&c20Shift,L"c20_street_out_mid.wav"},
    {&xltShift,L"xlt_street_out_mid.wav"},
    {&cv55Shift,L"cv55_street_out_mid.wav"},
    {&ta77Shift,L"ta77_street_out_mid.wav"},
    {&ta82Shift,L"ta82_street_out_mid.wav"},
    {&chevelleShift,L"chevelle_street_out_mid.wav"},
    {&elcamShift,L"elcam_street_out_mid.wav"},
    {&cutlassShift,L"cutlass_street_out_mid.wav"},
    {&amcShift,L"amc_street_out_mid.wav"},
    {&rivShift,L"riv_street_out_mid.wav"},
    {&lincolnShift,L"lincoln_street_out_mid.wav"},
    {&k10Shift,L"k10_street_out_mid.wav"},
    {&hiluxShift,L"hilux_street_out_mid.wav"},
    {&q45Shift,L"q45_street_out_mid.wav"},
    {&e4Shift,L"e4_street_out_mid.wav"},
    {&patrolShift,L"patrol_street_out_mid.wav"},
    {&f100Shift,L"f100_street_out_mid.wav"},
    {&mk8Shift,L"mk8_street_out_mid.wav"},
    {&reattaShift,L"reatta_street_out_mid.wav"},
    {&stsShift,L"sts_street_out_mid.wav"},
    {&rancheroShift,L"ranchero_street_out_mid.wav"},
    {&f250Shift,L"f250_street_out_mid.wav"},
    {&rangerShift,L"ranger_street_out_mid.wav"},
    {&eldo59Shift,L"eldo59_street_out_mid.wav"},
    {&eldo77Shift,L"eldo77_street_out_mid.wav"},
    {&ht41Shift,L"ht41_street_out_mid.wav"},
    {&malibuShift,L"malibu_street_out_mid.wav"},
    {&crxShift,L"crx_street_out_mid.wav"}
};
constexpr int loopCount = sizeof shiftLoops / sizeof shiftLoops[0];
// Use the same body exhaust slot and stage fallback as EngineTone.
inline int shiftSlot(uint64_t model, uint32_t tip, int stage, bool probe=false) {
    switch(model) {
    case 0x6CA96923A869BA29ULL: return probe || tip==0x6391CD2F ? 234 : -1;
    case 0xEBFC100021CE01E2ULL: return probe || tip==0xC7AA7903 ? 235 : -1;
    case 0x334A71C4C0F2E29EULL: return probe || tip==0x89054272 ? 236 : -1;
    case 0x65A46D35B8A9CFADULL: return probe || tip==0x3F1FE7E2 || tip==0xD888195C ? 237 : -1;
    case 0x272CFEA2B47C0A26ULL: return probe || tip==0x6D151BF8 || tip==0xF475AE37 ? 238 : -1;
    case 0x2C53994D504CB073ULL: return probe || tip==0xBB214549 || tip==0x87D15D8A ? 239 : -1;
    case 0xE0E74980BEB45423ULL: return probe || tip==0xC8FB7A5A ? 240 : -1;
    case 0x3FF96578A9E94CCEULL: return probe || tip==0x2B352EFF ? 241 : -1;
    case 0x8DB3B5E206EACA67ULL: return probe || tip==0x6EE186B9 ? 242 : -1;
    case 0x606B327520962239ULL: return probe || tip==0x649F3B76 || tip==0x46B280BD ? 243 : -1;
    case 0x2C2AED8CDC208C27ULL: return probe || tip==0xA205D912 || tip==0xA385D9AE ? 244 : -1;
    case 0x7D409A35DAD5745BULL: return probe || tip==0xEFE46F97 || tip==0xCCFC9FC4 ? 220 : -1;
    case 0xFD7543F31248CA3AULL: return probe || tip==0x0244DF78 || tip==0x4946ED83 ? 221 : -1;
    case 0x3D45E1E69EC09232ULL: return probe || tip==0x3FDC7C1E || tip==0x2DB7D675 ? 222 : -1;
    case 0x0BF60E4074345147ULL: return probe || tip==0xC13794B6 || tip==0xC66FC71B ? 223 : -1;
    case 0x48AE8B3AD2BCF538ULL: return probe || tip==0xFD3EC047 || tip==0x23780BC1 ? 224 : -1;
    case 0xA6476A758597B199ULL: return probe || tip==0x67A1887E || tip==0xEC191043 ? 225 : -1;
    case 0x5E9E7A5F19DC7A1AULL: return probe || tip==0x28732DED || tip==0x0025DEA7 ? 226 : -1;
    case 0x6B51DDE796318472ULL: return probe || tip==0x384850AF ? 227 : -1;
    case 0xFDC2384703533C75ULL: return probe || tip==0x2FBC6340 || tip==0x55BE308F ? 228 : -1;
    case 0xE6D023B848F1A02CULL: return probe || tip==0x253042E0 || tip==0xC69706BF ? 229 : -1;
    case 0xF859BABFBA9680C7ULL: return probe || tip==0x5D589B43 || tip==0x6E99BB51 ? 230 : -1;
    case 0xF213540D1A44A7F7ULL: return probe || tip==0xAE4FA98B || tip==0x0171520D ? 231 : -1;
    case 0xFDF0D712CD97F52CULL: return probe || tip==0x2A216184 ? 232 : -1;
    case 0xC5101D817A676095ULL: return probe || tip==0xF7DEAF73 || tip==0xD2F6E6C4 ? 233 : -1;
    case 0xE72C86983FEF4C16ULL: return probe || tip==0x9F077CA9 || tip==0xB26FA5B5 ? 211 : -1;
    case 0xAB8A9425D879B1C4ULL: return probe || tip==0xE54FCD92 || tip==0xC9CC19F7 ? 212 : -1;
    case 0xF8725D4D916C3935ULL: return probe || tip==0x252D0337 || tip==0x591DEC38 ? 213 : -1;
    case 0x4D2A4F546914F0A4ULL: return probe || tip==0x4BAC3160 || tip==0xE554ED10 ? 214 : -1;
    case 0x3A3B70BC9FAEDEE9ULL: return probe || tip==0xEC629809 || tip==0x713F5FA5 ? 215 : -1;
    case 0x9F29DF31FB88898FULL: return probe || tip==0x82659580 || tip==0x71F4F34F ? 216 : -1;
    case 0x5003005B5D442414ULL: return probe || tip==0x5E9372DB || tip==0x0146329A ? 217 : -1;
    case 0xA50F1E0137DD851FULL: return probe || tip==0x977A8450 ? 218 : -1;
    case 0xE5735C4129014981ULL: return probe || tip==0x29C8C844 ? 219 : -1;
    case 0x460AE9E4BC7992D1ULL:
        if (tip==0x42A1F3E5) return 106;
        return stage>=3 || tip==0x8D587899 || tip==0x73F5C814 ? 105 : 104;
    case 0x879E06ECBD2569E2ULL:
        return stage>=3 ? 108 : 107;
    case 0x3907B800D6180FB1ULL:
        return stage>=3 || tip==0x779E60EF || tip==0x21A8361C ? 110 : 109;
    case 0xD97CB42A0C5CC67DULL:
        if (tip==0x07919A27) return 113;
        return stage>=3 || tip==0x7EC20ACA || tip==0x881E1B3E ? 112 : 111;
    case 0xE10EC77986103679ULL:
        if (tip==0x2E29CEC1) return 116;
        return stage>=3 || tip==0xF30CD728 || tip==0x3068D0FF ? 115 : 114;
    case 0x72FF33CB56CBAFCBULL:
        if (tip==0x24E74617 || tip==0x466887FD || tip==0x875109D1) return 119;
        return stage>=3 || tip==0xDEF7BA65 || tip==0xB51766A5 ? 118 : 117;
    case 0xAB82B7E169E2278EULL:
        if (tip==0x88B0D6E8) return 122;
        return stage>=3 || tip==0xFF524019 || tip==0x4E0CDD8D ? 121 : 120;
    case 0x096412BE222F408BULL:
        if (tip==0xF8B1AE65) return 125;
        return stage>=3 || tip==0xE3C4A59C || tip==0xADC11885 ? 124 : 123;
    case 0x01A1AE9AB2380F78ULL:
        if (tip==0x53AE51E1) return 128;
        return stage>=3 || tip==0x13474892 || tip==0xEF208045 || tip==0x373A98FA || tip==0x680D7A9F ? 127 : 126;
    case 0xD13C87879EDBAE35ULL:
        if (tip==0x15090429) return 131;
        return stage>=3 || tip==0x1D447A70 || tip==0x3EA93C11 ? 130 : 129;
    case 0xDFEDAFE6AF0544CAULL:
        if (tip==0x85B79781) return 134;
        return stage>=3 || tip==0x1087B4F3 || tip==0x2B066378 ? 133 : 132;
    case 0xDA58F0E6EFC40711ULL:
        if (tip==0x2B8B99DA) return 137;
        return stage>=3 || tip==0xE04C68F4 || tip==0xD8A07405 ? 136 : 135;
    case 0xE2DB600C92AC9F01ULL:
        return stage>=3 ? 139 : 138;
    case 0x40992EE4E6B8203DULL:
        if (tip==0x6DFCB0B8) return 142;
        return stage>=3 || tip==0x39D8CBC9 || tip==0xD80805ED ? 141 : 140;
    case 0x0969E976D376E60BULL:
        if (tip==0x6E38AC9E) return 145;
        return stage>=3 || tip==0x520877B6 || tip==0x74EEBC4A ? 144 : 143;
    case 0x1226EFAFEE3CCE80ULL:
        if (tip==0xB5B47EC8) return 148;
        return stage>=3 || tip==0xDA76484B ? 147 : 146;
    case 0xEAA63C6E490A96D5ULL:
        if (tip==0xC0F0200E) return 151;
        return stage>=3 || tip==0xCCD4D9B2 || tip==0xA72E033D ? 150 : 149;
    case 0xDEAC79748CD8CB2CULL:
        if (tip==0x35B07019) return 154;
        return stage>=3 || tip==0x400A8411 || tip==0x5258A8AD || tip==0x61A74732 || tip==0x727E68E0 ? 153 : 152;
    case 0x896C98E9E590C2EBULL:
        if (tip==0xC72B5252) return 157;
        return stage>=3 || tip==0x65BF0987 || tip==0x57F96DFC || tip==0x2E979B39 || tip==0xBBA73B4A ? 156 : 155;
    case 0x090032E09079F6FEULL:
        if (tip==0x8252C247) return 160;
        return stage>=3 || tip==0xAEAB19BB || tip==0x8439C4D9 || tip==0x31B49FD0 || tip==0x7751AB09 ? 159 : 158;
    case 0xBFB1B6CF400D352AULL:
        if (tip==0xA7A639B8) return 163;
        return stage>=3 || tip==0x5C66A336 ? 162 : 161;
    case 0x4A107770FE63D53AULL:
        if (tip==0xDD534707) return 166;
        return stage>=3 || tip==0x359FF03F || tip==0xBFFD8C5C ? 165 : 164;
    case 0x98616824B640027AULL:
        return stage>=3 ? 168 : 167;
    case 0xE35F4C932B2E9C3FULL:
        if (tip==0xC4194C80) return 171;
        return stage>=3 || tip==0x5DEA7954 || tip==0x63EA84F4 ? 170 : 169;
    case 0x4BAA0F622BBAB2ADULL:
        if (tip==0x3B21C639) return 174;
        return stage>=3 || tip==0xBBF35672 || tip==0x20FD9429 ? 173 : 172;
    case 0xAC66DA55BED1EB5FULL:
        if (tip==0xED1E0D77) return 177;
        return stage>=3 || tip==0xFE26AD38 || tip==0xFA2F2799 ? 176 : 175;
    case 0xA8F68CE7E46E0D83ULL:
        if (tip==0xD399EA0F) return 180;
        return stage>=3 || tip==0x3860B28B || tip==0x2B9E9907 || tip==0x63B88A9A || tip==0x94A16C6B ? 179 : 178;
    case 0x5C47104599AA0B25ULL:
        if (tip==0xEE793AFF) return 183;
        return stage>=3 || tip==0x56EDFF70 || tip==0x45445C1D || tip==0x96FF8C0D || tip==0xFD55D8B8 ? 182 : 181;
    case 0xD71B36A1BD18A62CULL:
        if (tip==0x9D156C90) return 186;
        return stage>=3 || tip==0xC3B838DD || tip==0x98E8E333 || tip==0xB04692F2 || tip==0xC28C377D ? 185 : 184;
    case 0x89A0FB6C8537830EULL:
        if (tip==0x6CCB9738) return 189;
        return stage>=3 || tip==0x468749DC || tip==0x50F9DFA9 || tip==0x7E8BBACC || tip==0x9349E448 ? 188 : 187;
    case 0x08B52B6B0C6D8F2CULL:
        if (tip==0xF3887B25) return 192;
        return stage>=3 || tip==0xC3C41111 ? 191 : 190;
    case 0x3E06C57806FDECD2ULL:
        if (tip==0x66B58BB0) return 195;
        return stage>=3 || tip==0x2D801946 ? 194 : 193;
    case 0x1798B68C10F9C5D6ULL:
        if (tip==0x5A17B730) return 198;
        return stage>=3 || tip==0xFE846687 || tip==0xF8FD5B79 || tip==0xD69196A2 || tip==0x8F4721CE ? 197 : 196;
    case 0xBF0A70C52349C98FULL:
        if (tip==0x4BE0D174) return 201;
        return stage>=3 || tip==0xE8CA8EB5 || tip==0x5D78F810 || tip==0x79D4AD2F || tip==0x836AC05B ? 200 : 199;
    case 0x109C27150483CB0FULL:
        if (tip==0x9DFF8706) return 204;
        return stage>=3 || tip==0xC0A54C51 ? 203 : 202;
    case 0xF6A2671DB763F034ULL:
        if (tip==0x53EC88C2) return 207;
        return stage>=3 || tip==0x69EBB7F4 || tip==0x3C265B8A ? 206 : 205;
    case 0x7BC49229355A3150ULL:
        if (tip==0x755B506F) return 210;
        return stage>=3 || tip==0xEBD83D67 || tip==0x3C9D5EF0 || tip==0x2CB5BF25 ? 209 : 208;
    case 0x541613F9417C82BAULL:
        if (tip==0x5E9EEE0F) return 88;
        return stage>=3 || tip==0xE3527878 || tip==0x118152F1 ? 87 : 86;
    case 0xA7F6AF9F0637077CULL:
        if (tip==0x0BFF9FA1) return 91;
        return stage>=3 || tip==0x0A88A01B || tip==0x63B45061 ? 90 : 89;
    case 0x9132B1FA6B156C7CULL:
        if (tip==0x32F73513) return 94;
        return stage>=3 || tip==0x2D8AA6DA || tip==0xDB918529 ? 93 : 92;
    case 0xFC18EF4CCE88602DULL:
        if (tip==0x3E5C6F51) return 97;
        return stage>=3 || tip==0x428AF46A || tip==0x21673437 ? 96 : 95;
    case 0xEAAF21F38026627DULL:
        if (tip==0x974133DD) return 100;
        return stage>=3 || tip==0x306FE740 || tip==0x87AA94B0 ? 99 : 98;
    case 0xC9B18CF6B7CCF553ULL:
        if (tip==0xCC6F1F58) return 103;
        return stage>=3 || tip==0x8F978932 || tip==0xD91B1B50 || tip==0x7E0A028F || tip==0xD73D34F4 ? 102 : 101;
    case 0x503D4B6178ED53FFULL:
        if (tip==0xAFFE4D73) return 70;
        return stage>=3 || tip==0xCB0F8735 || tip==0xCD2907C4 ? 69 : 68;
    case 0x2E0B7176D1978A5CULL:
        if (tip==0xE7A2655B) return 73;
        return stage>=3 || tip==0xC0B88D8C || tip==0x4DD6A586 ? 72 : 71;
    case 0x233129AD7F008CCFULL:
        if (tip==0x5619FBFF) return 76;
        return stage>=3 || tip==0xD4FFFC15 || tip==0x43CBD763 ? 75 : 74;
    case 0x17E47FD641C94862ULL:
        if (tip==0x50973278) return 79;
        return stage>=3 || tip==0xF849CE16 || tip==0x450F1938 ? 78 : 77;
    case 0x4956E53AFB9AE09AULL:
        if (tip==0xE6EB834C) return 82;
        return stage>=3 || tip==0xA6D500E0 || tip==0xB1471B64 ? 81 : 80;
    case 0x4C4015FEB328AF2CULL:
        if (tip==0xFFF1EEF1) return 85;
        return stage>=3 || tip==0xCA817DD4 || tip==0x89A5741D ? 84 : 83;
    case 0x973E6181F0D879DDULL:
        if (tip==0xC0169B37) return 52;
        return stage>=3 || tip==0x19674A2B || tip==0x01320FB1 ? 51 : 50;
    case 0x23C17EE8ED35894AULL:
        if (tip==0x9FC8C311) return 55;
        return stage>=3 || tip==0xE119469D || tip==0x21CF4808 ? 54 : 53;
    case 0xFD47A5EC186F2E11ULL:
        if (tip==0xA043E9F6) return 58;
        return stage>=3 || tip==0x585F8F4A || tip==0xD2F45072 ? 57 : 56;
    case 0x910B1F8191B0BE04ULL:
        if (tip==0x5D677F34) return 61;
        return stage>=3 || tip==0xA5C11E66 || tip==0x46F2524A ? 60 : 59;
    case 0x45F41128D3E3CCE2ULL:
        if (tip==0x50E6F638) return 64;
        return stage>=3 || tip==0xB613C3D8 || tip==0x34CEB1BC ? 63 : 62;
    case 0xAB50F48174204E80ULL:
        if (tip==0xE79D8E96) return 67;
        return stage>=3 || tip==0x1366CCEC || tip==0xF107A16A ? 66 : 65;
    case 0xD3A19CECE719C563ULL:
        if (tip==0x11B61978) return 34;
        return stage>=3 || tip==0xBE21DA9C || tip==0xA2B823CD ? 33 : 32;
    case 0x370BE17E0B6B7ED5ULL:
        if (tip==0x9B71CC4A) return 37;
        return stage>=3 || tip==0x0A11ABB8 || tip==0xF9E68A3E ? 36 : 35;
    case 0xFC18BB001EEEAB2FULL:
        if (tip==0x91F6A7EC) return 40;
        return stage>=3 || tip==0xA6B0504B || tip==0xAC0E5D3B ? 39 : 38;
    case 0x98DF87F7F6F8963DULL:
        if (tip==0x87AD9847) return 43;
        return stage>=3 || tip==0xE3014FE5 || tip==0x2D6D65BC ? 42 : 41;
    case 0x4892BE1F9E76DE37ULL:
        if (tip==0x2D0DAF2D) return 46;
        return stage>=3 || tip==0x5D4A0421 || tip==0x9353FBB8 ? 45 : 44;
    case 0xB6D4DCD1E5ACCBE0ULL:
        if (tip==0x18AE793F) return 49;
        return stage>=3 || tip==0xA8E77D6B || tip==0xCE0547AA ? 48 : 47;
    case 0x321B763D05866BADULL:
        if (tip==0xB47B81B0) return 22;
        return stage>=3 || tip==0x8338A1AF || tip==0x376A0877 ? 21 : 20;
    case 0xCAD62DB35E82D608ULL:
        if (tip==0x6C66158A) return 25;
        return stage>=3 || tip==0x20E6FB6D || tip==0x47C0491F ? 24 : 23;
    case 0xC5DFEB180225A12AULL:
        if (tip==0x148AAC1E) return 28;
        return stage>=3 || tip==0x02B4739E || tip==0x064D0FA3 ? 27 : 26;
    case 0xA01897A6CC17886AULL:
        if (tip==0x66C2EB62) return 31;
        return stage>=3 || tip==0x01E6A3BF || tip==0x347C86D6 ? 30 : 29;
    case 0x006FB8715D528CAEULL:
        if (tip==0x0D28E324 || tip==0xB7DCB88D) return 16;
        return stage>=3 || tip==0xBDBABCBD ? 15 : 14;
    case 0xF061C09618DF81F2ULL:
        if (tip==0x4B78B8B3) return 19;
        return stage>=3 || tip==0xCD4DC89F || tip==0xF2618D5E ? 18 : 17;
    case 0x72D7BF7ED381CA0CULL:
        if (tip==0x78C1A42B || tip==0xBB9829D7) return 10;
        return stage>=3 || tip==0x0E19A2D6 || tip==0x66D9D9B5 || tip==0x2B9E09E1 ? 9 : 8;
    case 0x96F79E5E3405B7E9ULL:
        if (tip==0x357E30D2) return 13;
        return stage>=3 || tip==0x36E47B47 ? 12 : 11;
    case 0x1E4C5B339626C217ULL: return 0;
    case 0x30034415462A23E1ULL:
        if (tip==0x60793F79) return 3;
        if (stage>=3 || tip==0x176E367A || tip==0x445A0F31 ||
            tip==0x214B411A || tip==0x37116CA6) return 2;
        return 1;
    case 0xD8AD81C94214C243ULL:
        return tip==0x5B52408D ? 5 : tip==0x535F9F88 ? 6 : tip==0xA88C59EC ? 7 : 4;
    default: return -1;
    }
}
struct RevSource {
    static constexpr int count = 44308;
    float pcm[count+1]{};
    int frames = 0;
    const ShiftProfile* profile = &demonShift;
    float contrast=.35f, contour=0;
    float read(float position) const {
        const int j = int(position);
        const float x = pcm[j] + (position-j)*(pcm[j+1]-pcm[j]);
        float sample = x;
        if (position >= frames-480) {
            const int head = j - (frames-480);
            const float intro = pcm[head]+(position-j)*(pcm[head+1]-pcm[head]);
            sample += (intro-x)*ramp(float(frames-480),float(frames),position);
        }
        return sample;
    }
    bool prepare(const int16_t* samples, int n=count, const ShiftProfile* config=&demonShift) {
        if (n<32000 || n>count) return false;
        profile = config;
        // Only the narrow mid-band sources. Do this once at bank load.
        const auto id=config->car;
        contour=id==aventadorShift.car ? 1.f : id==sf90Shift.car ? .82f :
                id==sennaShift.car ? .74f : id==zeroShift.car ? .63f :
                id==diabloShift.car ? .56f : id==viperShift.car ? .46f : 0.f;
        contrast = 1.f-db(-std::min(6.f,config->contrastDb));
        Svf edge, roll;
        edge.set(480.f,0.707f);
        roll.set(3100.f,0.707f);
        double energy = 0;
        float peak = 0;
        for (int i = 0; i < n; ++i) {
            const float x = samples[i] / 32768.f;
            edge.run(x);
            roll.run(x + profile->edge * (1.f-.32f*contour) * edge.high(x));
            pcm[i] = roll.low;
            energy += pcm[i]*pcm[i];
            peak = std::max(peak,std::fabs(pcm[i]));
        }
        if (energy < 0.01) return false;
        const float gain = std::min(0.84f / peak, 0.134f / std::sqrt(float(energy/n)));
        for (int i=0; i<n; ++i) pcm[i] *= gain;
        frames = n;
        pcm[n] = pcm[0];
        return true;
    }
};

// Quiet exhaust texture, rendered from this car's existing engine sample.
// No additional device, files, game callbacks or pop triggers.
struct Burble {
    Rng rng;
    float load=0, level=0, pos=0, step=0, low=0, ripple=0, target=0;
    int wait=0;
    void block(const Input& in,const RevSource& src,bool shifting,float* out) {
        const auto& cfg=*src.profile;
        const bool driving=in.running && in.car==cfg.car && !in.handbrake && in.speed>3.f;
        if (in.gas<=.025f && load<.0001f && !level) {load=0;return;}
        const float pedal=driving ? ramp(.025f,.18f,in.gas) : 0.f;
        load+=(pedal-load)*(pedal>load ? glide(95.f) : glide(740.f));
        // Fade out before idle and give the top of the range to Overrun.
        const float band=ramp(1150,1650,in.rpm)*(1.f-ramp(.46f,.56f,in.rpm/std::max(1.f,in.redline)));
        const float amount=driving && !shifting ? band*ramp(3,8,in.speed)*
            (1.f-ramp(.20f,.39f,in.gas))*(1.f-.45f*ramp(.025f,.16f,in.gas))*
            (1.f-.70f*ramp(.04f,.70f,in.brake))*load : 0.f;
        if (amount<.006f && level<.00002f) {level=low=step=0;wait=0;return;}
        // Irregular swells follow engine speed, without firing extra anti-lag shots.
        if (--wait<=0) {
            wait=int((3.f+3.f*rng.uni())*60000.f/std::clamp(in.rpm,1300.f,4000.f));
            target=rng.uni();
        }
        ripple+=(target-ripple)*glide(23.f);
        const float goal=.32f*amount*(.85f+.0375f*std::clamp(in.stage,0,4))*
            (1.f-src.contrast*(1.f-ripple))*ramp(.08f,.54f,ripple);
        const float next=level+(goal-level)*(shifting||!driving ? glide(6.f) :
            goal>level ? glide(18.f) : glide(34.f));
        const float rate=std::clamp(in.rpm/cfg.center,.25f,1.6f);
        step=step==0.f ? rate : step+(rate-step)*glide(32.f);
        for(int i=0;i<kStep;++i) {
            // One-pole smoothing softens the high edge in the rev-match source.
            low+=.065f*(src.read(pos)-low);
            out[i]+=low*(level+(next-level)*((i+1.f)/kStep));
            pos+=step;
            if(pos>=src.frames)pos-=src.frames-480;
        }
        level=next;
    }
};

struct RevMatch {
    Burble burble;
    const RevSource* source = nullptr;
    int events = 0, age = 700, off = 0, cursor = 0, available = 0;
    float rpm[32]{}, speed[32]{};
    float start = 0, target = 0, position = 0, settle = 0, lastGain = 0;
    float coast = 0, cabinGain = 1;
    float rate=0, chest=0, residue=0, tailPos=0, tailGain=0;
    bool texture=true;
    int duration = 400;
    bool fading = false;
    void block(const Input& in, float* out, float cabin = -1.f) {
        if (!source || !source->frames) return;
        const auto& cfg = *source->profile;
        const bool rolling = in.aggressive && in.running && in.car == cfg.car
            && !in.launch && in.gas <= 0.18f;
        if (!rolling || in.speed < 8.f || in.rpm < 1200.f) {
            available = off = 0;
            // The speed and RPM floors gate new shifts. Crossing one while
            // coasting should not chop off a shift that is already settling.
            if (age < duration && (!rolling || coast == 0.f || in.speed < 1.f || in.rpm < 600.f))
                fading = true;
        } else if (++off % 10 == 0) {
            // Compare tach and road speed over 160 and up to 320 ms. A lift
            // alone never plays a shift. Only use history from this throttle-off run.
            const int last = (cursor+16)&31;
            const float from = rpm[last], v = speed[last];
            const float rise = in.rpm - from;
            const bool coastInput = in.brake < .04f && in.gas <= .06f;
            // A rolling X pull may rev-match just like L2. Require road
            // speed loss for X alone; retain the slower coast detector too.
            const bool handOnly = in.handbrake && in.brake < .04f;
            const bool braking = in.brake >= .04f || handOnly;
            // Keep the three original calibrations. New profiles use the
            // GT/C8 tolerance for speed fluctuations under braking.
            const float tolerance = (cfg.car==demonShift.car || cfg.car==zl1Shift.car || cfg.car==g35Shift.car) ? .25f : .06f;
            const bool fast = available>=16 && in.rpm >= cfg.minRPM &&
                ((braking && (handOnly ? in.speed<v-.01f : in.speed<=v+tolerance)) || (coastInput && in.speed<v-.01f)) &&
                in.speed >= v-4.f && rise >= std::max(cfg.minRise,cfg.fraction*from) &&
                in.rpm < 2.05f*from;
            const int first = (cursor+32-available)&31;
            const float earlier = rpm[first], road = speed[first];
            const bool natural = coastInput && available>=16 &&
                in.rpm>=cfg.coastFloor && in.rpm<1.8f*earlier &&
                in.speed<=road-.03f && in.speed>=road-3.f && in.speed<=v+.06f &&
                rise>=50.f && in.rpm-earlier>=std::max(cfg.coastRise,cfg.coastRatio*earlier);
            const bool brakeSweep = cfg.gradualBrake && braking && available==32 &&
                in.gas<=.06f && in.rpm>=cfg.minRPM && in.rpm<1.8f*earlier &&
                in.speed<=road-.08f && in.speed>=road-3.f && in.speed<=v+.06f &&
                rise>=50.f && in.rpm-earlier>=std::max(cfg.minRise,cfg.fraction*earlier);
            if ((fast || natural || brakeSweep) && age >= std::max(450,duration) && in.rpm <= in.redline) {
                start = fast ? from : earlier;
                // Compensate the cabin filter at the start of the sweep. Measured
                // against the original close exterior mix at 2100..4700 rpm.
                const float hi = clamp01((start-2100.f)/2600.f);
                cabinGain = cfg.car==zl1Shift.car ? .97f+.10f*hi :
                            cfg.car==g35Shift.car ? .91f+.04f*hi :
                            cfg.car==c8Shift.car ? 1.f+.325f*hi : .98f+.25f*hi;
                settle = target = in.rpm;
                position = lastGain = 0;
                if (source->contour>0.f) {
                    // Advance through the same recording on successive shifts.
                    // No random pitch offsets or repeated artificial crackle.
                    position=float((unsigned(events)*7919u+unsigned(start)*3u)%unsigned(source->frames-480));
                    tailPos=position+source->frames*.381966f;
                    if(tailPos>=source->frames)tailPos-=source->frames-480;
                    chest=residue=tailGain=0;
                    rate=std::clamp(start/cfg.center,.3f,cfg.maxStep);
                }
                // Latch pedal pressure once, so a changing brake input cannot
                // jump the envelope forward or restart the pitch sweep.
                coast = in.handbrake ? 0.f : 1.f - ramp(.04f,.55f,in.brake);
                duration = cfg.length + int((cfg.coastLength-cfg.length)*coast);
                age = 0;
                ++events;
                fading = false;
            }
            rpm[cursor] = in.rpm;
            speed[cursor] = in.speed;
            cursor = (cursor+1)&31;
            available = std::min(32,available+1);
        }
        if (age >= duration) {
            if (age < 450) ++age;
            return;
        }
        const float t = float(age++);
        if (!fading) {
            if (t < cfg.peak-40.f) target = std::max(target,std::min(in.rpm,in.redline));
            settle += (std::min(in.rpm,in.redline)-settle)*glide(38.f+26.f*coast);
        }
        // Demon at 4.08 s: 208 -> 268 -> 252 Hz. Limit the brief overrun
        // to available headroom. Actual gear ratio and RPM set the endpoints.
        const float jump = ramp(.1f,.24f,(target-start)/start);
        const float crest = std::min(in.redline,target*(1.f+cfg.overshoot*jump));
        const float peakAt = cfg.peak + (cfg.coastPeak-cfg.peak)*coast;
        float pitch = start + (crest-start)*ramp(0,peakAt,t) +
                            (settle-crest)*ramp(peakAt,cfg.settleAt+(cfg.coastSettle-cfg.settleAt)*coast,t);
        const float goal = (0.68f+0.30f*jump)*(0.85f+0.0375f*std::clamp(in.stage,0,4));
        // Emphasize the initial bark, then return to the normal settling level.
        // A large RPM jump adds 1.5 dB on coast and 2 dB under firm braking.
        const float accent = (0.2589254f-0.0704232f*coast)*(0.70f+0.30f*jump);
        const float punch = 1.f + accent*(1.f-ramp(peakAt,peakAt+118.f,t));
        // Only the blip follows this camera trim. Raw voice renders stay at unity.
        const float trim = cabin<0 ? 1.f : 1.425f+(cabinGain-1.425f)*cabin;
        const float gain = fading ? lastGain*0.70f :
            trim*goal*punch*ramp(0,cfg.attack+(cfg.coastAttack-cfg.attack)*coast,t)*(1.f-0.46f*(1.f-coast)*ramp(cfg.peak+15.f,cfg.peak+88.f,t))
            *(1.f-ramp(cfg.settleAt+(cfg.coastPeak-cfg.settleAt)*coast,float(duration-2),t));
        if (source->contour>0.f) {
            // Preserve the ISR, DCT and manual timing profiles and the peak
            // timestamp sent to Overrun. Rejoin actual RPM after the crest.
            const float shape=source->contour;
            const float seat=cfg.settleAt+(cfg.coastSettle-cfg.settleAt)*coast;
            const float up=ramp(0,peakAt,t), down=ramp(peakAt,seat,t);
            pitch+=shape*((crest-start)*.39f*up*(1.f-up)
                         +(settle-crest)*.54f*down*(1.f-down));
            const float next=std::clamp(pitch/cfg.center,.3f,cfg.maxStep);
            const float warm=ramp(.72f*peakAt,seat,t);
            const float energy=.62f+.38f*jump;
            const float end=fading?gain:gain*(1.f+shape*(.072f-.108f*up+.13f*warm));
            // Soft exhaust return, drawn from a different section at the
            // same firing rate. Honor the independent burble switch.
            const float tail=texture&&!fading ? shape*energy*(.20f-.055f*coast)
                *ramp(peakAt,seat,t)*(1.f-ramp(seat,float(duration-2),t)) : 0.f;
            const float tailEnd=tailGain+(tail-tailGain)*glide(fading?3.f:10.f);
            for(int i=0;i<kStep;++i) {
                const float u=(i+1.f)/kStep;
                const float inc=rate+(next-rate)*u;
                const float x=source->read(position);
                chest+=.072f*(x-chest);
                float y=x+shape*(.11f+.20f*warm)*(chest-x);
                if(tailGain>0.f || tailEnd>0.f) {
                    residue+=.10f*(source->read(tailPos)-residue);
                    y+=residue*(tailGain+(tailEnd-tailGain)*u);
                }
                out[i]+=y*(lastGain+(end-lastGain)*u);
                position+=inc;
                tailPos+=inc;
                if(position>=source->frames)position-=source->frames-480;
                if(tailPos>=source->frames)tailPos-=source->frames-480;
            }
            rate=next;tailGain=tailEnd;lastGain=end;
            if(fading && end<.0001f)age=duration;
            return;
        }
        const float step = std::clamp(pitch/cfg.center,0.3f,cfg.maxStep);
        // The VQ sweep can span a loop at high RPM. Crossfade the seam.
        for (int i=0; i<kStep; ++i) {
            const float sample = source->read(position);
            out[i] += sample * (lastGain + (gain-lastGain)*((i+1.f)/kStep));
            position += step;
            if (position >= source->frames) position -= source->frames-480;
        }
        lastGain = gain;
        if (fading && gain < 0.0001f) age = duration;
    }
};

// Downshift-only stereo reflections. At 24 kHz the 29-67 ms paths have
// a common midband decay near one second. The feedback matrix is orthogonal.
struct ShiftRoom {
    static constexpr int delay[4]={701,907,1223,1601};
    static constexpr float feedback[4]={.817f,.770f,.703f,.631f};
    float line[4][2048]{}, tone[4]{}, scatter[2][256]{};
    float left[kStep]{}, right[kStep]{}, lastL=0,lastR=0,bass=0;
    int w=0, remaining=0;
    void reset() {
        if (remaining) *this=ShiftRoom{};
    }
    float diffuse(float x, int n, int len) {
        const float y=scatter[n][(w-len)&255]-.59f*x;
        scatter[n][w&255]=x+.59f*y;
        return y;
    }
    void block(const float* blip,bool playing,float cabin,const Levels& lv,bool vitello) {
        if (lv.echo<=0) { reset(); return; }
        if (playing) remaining=1400;
        else if (!remaining) return;
        else if (remaining==1) { reset(); return; }
        else --remaining;
        // Vitello only: more reflected body behind the existing close blip.
        // Keep the same delay paths, stereo placement, cutoff time and echo switch.
        const float send=lv.echo*(.155f*(1.f-cabin)+.15f*cabin*lv.inside)
                         *(vitello ? 1.48f-.15f*cabin : 1.f);
        static constexpr float svFeedback[4]={.834f,.790f,.725f,.654f};
        const float* decay=vitello ? svFeedback : feedback;
        const float smooth=vitello ? .47f-.22f*cabin : .54f-.28f*cabin;
        for (int j=0;j<kStep;j+=2) {
            float x=.5f*(blip[j]+blip[j+1]);
            bass+=.018f*(x-bass);
            x=diffuse(diffuse(x-bass,0,113),1,241);
            float sum=0;
            for (int i=0;i<4;++i) {
                tone[i]+=smooth*(line[i][(w-delay[i])&2047]-tone[i]);
                sum+=tone[i];
            }
            for (int i=0;i<4;++i)
                line[i][w]=x+(tone[i]-.5f*sum)*decay[i]+1e-20f;
            w=(w+1)&2047;
            const float l=(tone[0]+tone[2])*.70710678f*send;
            const float r=(tone[1]+tone[3])*.70710678f*send;
            left[j]=.5f*(lastL+l); right[j]=.5f*(lastR+r);
            left[j+1]=lastL=l; right[j+1]=lastR=r;
        }
    }
};

// Keep the direct exhaust out of the intake/body filters and the second
// echo network. A single shelf avoids summing differently delayed copies.
struct DirectShift {
    Svf clear;
    float extra[kStep]{}, low=0, left=0, right=0;
    bool active=false;
    void block(const float* dry,const RevMatch& rev,float cabin,float cut,const Levels& lv) {
        if (!active) { low=0; clear=Svf{}; active=true; }
        const auto& cfg=*rev.source->profile;
        const float peak=cfg.peak+(cfg.coastPeak-cfg.peak)*rev.coast;
        clear.set(std::min(16000.f,cut*(1.f+1.65f*cabin)),.707f);
        for(int i=0;i<kStep;i++) {
            const float ms=float(rev.age-1)+(i+1.f)/kStep;
            const float attack=1.f-ramp(.32f*peak,peak+55.f,ms);
            low+=.0864f*(dry[i]-low);
            const float x=dry[i]*(.91f+.28f*attack+.035f*cabin)+(dry[i]-low)*(.78f+.19f*attack);
            clear.run(x);
            // Matched against 245 loops with the previous stereo output.
            extra[i]=clear.low*(.91f*(1.f-cabin)+.945f*1.25f*lv.inside*cabin);
        }
    }
};

// Everything after the car: cabin, distance, left and right, a little street echo.
struct Mixer {
    unsigned suite=31;
    float induction=1, release=1, flutterGain=1;
    void suiteMix(Levels& l) {
        // Audio block glide. Never change the user's INI or attenuate rev matching.
        const bool turbo=is_turbo(static_cast<Kind>(in.kind));
        const auto fade=[](float& value,bool on){
            const float target=on?1.f:0.f;
            value+=(target-value)*glide(18.f);
            if(std::abs(target-value)<.0001f)value=target;
        };
        fade(induction,(suite & (turbo?1u:4u))!=0);
        fade(release,(suite & 2u)!=0);
        fade(flutterGain,(suite & 16u)!=0);
        l.whistle*=induction; l.whine*=induction; l.whoosh*=induction;
        l.blowoff*=release; l.flutter*=flutterGain;
    }
    DirectShift direct;
    ShiftRoom room;
    RevMatch rev;
    Voice car;
    Input in;
    Levels lv;
    float mono[kStep]{};
    int at = kStep;
    float cabin = 0, cut = 18000, g_l = 0, g_r = 0;
    Svf lp1, lp2, body;
    static constexpr int kLines = 4, kMax = 4096;
    static constexpr int kLen[kLines] = {1433, 1931, 2539, 3121};
    float line[kLines][kMax]{};
    float damp[kLines]{};
    int w = 0;
    bool sleeping = true;

    // The device requests 10 ms buffers. Ramp once per edge. Discard all
    // delayed energy and gear history so a resumed car cannot replay a blip.
    void renderDevice(float* lr, int frames, bool mute) {
        if (mute && sleeping) {
            std::fill(lr, lr+2*frames, 0.f);
            return;
        }
        if (mute) in.running=false, in.gas=0;
        if (sleeping && !mute) cabin=in.inside ? 1.f : 0.f;
        render(lr,frames);
        if (sleeping==mute) return;
        sleeping=mute;
        for (int i=0;i<frames;++i) {
            const float a=(i+1.f)/frames, gain=mute ? 1.f-a : a;
            lr[2*i]*=gain;
            lr[2*i+1]*=gain;
        }
        if (mute) {
            const RevSource* src=rev.source;
            direct=DirectShift{};
            room.reset();
            rev=RevMatch{};
            rev.source=src;
            car=Voice{};
            lp1=lp2=body=Svf{};
            for (auto& row:line) std::fill(row,row+kMax,0.f);
            std::fill(damp,damp+kLines,0.f);
            w=0; at=kStep; g_l=g_r=0;
        }
    }

    void block() {
        std::fill(mono, mono + kStep, 0.f);
        cabin += ((in.inside ? 1.f : 0.f) - cabin) * glide(55);
        // Follow the camera fade: +4 dB for the blower, +1.5 dB for turbo.
        Levels mix = lv;
        suiteMix(mix);
        mix.whine *= 1.f + 0.58489319f * cabin;
        mix.whistle *= 1.f + 0.18850223f * cabin;
        // A stock car can rev-match without any induction audio.
        if (in.kind != 0) {
            car.render(in, mix, mono, kStep);
            // Trim exterior induction by 1 dB before adding shifts and burble.
            if (cabin < .9999f) {
                const float trim = .89125094f + .10874906f * cabin;
                for (float& x : mono) x *= trim;
            }
        }
        else if (car.kind != Kind::None) car = Voice{};
        // Tap the rev-match before the burble and induction share its mix.
        float blip[kStep]{};
        bool playing=false;
        if (rev.source) {
            const bool started=rev.lastGain>0;
            rev.texture=(suite&8u)!=0;
            rev.block(in, blip, cabin);
            playing=started || rev.lastGain>0;
            room.block(blip,playing,cabin,lv,rev.source->profile->car==aventadorShift.car);
        } else room.reset();
        if (!(suite&8u)) { if(rev.burble.level!=0 || rev.burble.load!=0) rev.burble=Burble{}; }
        else if (rev.source && rev.source->frames)
            rev.burble.block(in,*rev.source,rev.age<rev.duration,mono);
        const float cabinHz = car.blower == Blower::Vigero ? lv.inside_hz * 1.23f : lv.inside_hz;
        cut = std::exp(std::log(std::max(300.f, in.air)) * (1 - cabin) + std::log(cabinHz) * cabin);
        const float l=in.hasOutlet ? in.outL : in.gain_l;
        const float r=in.hasOutlet ? in.outR : in.gain_r;
        // Only the driver's rev-match gets this closer, narrow stereo image.
        // Keep the normal centered level, far-camera falloff and cabin mix.
        const float power=std::min(1.f,std::sqrt(l*l+r*r));
        const float center=.70710678f*std::min(1.f,power*(1.f+.85f*(1.f-power)));
        const float side=.075f*(l-r);
        direct.left+=(((center+side)*(1.f-cabin)+.62f*cabin)-direct.left)*glide(26.f);
        direct.right+=(((center-side)*(1.f-cabin)+.62f*cabin)-direct.right)*glide(26.f);
        if (playing) direct.block(blip,rev,cabin,cut,lv);
        else direct.active=false;
        lp1.set(cut, 0.6f);
        lp2.set(cut * (1 + 0.8f * (1 - cabin)), 0.65f);
        body.set(210, 0.9f);
        at = 0;
    }
    void render(float* lr, int frames) {
        for (int k = 0; k < frames; k++) {
            if (at >= kStep) block();
            float x = mono[at++];
            lp1.run(x);
            lp2.run(lp1.low);
            body.run(x);
            // Inside: what comes through the firewall. Low, close, and the same from both sides.
            const float gi = lv.inside * cabin;
            x = lp2.low * (1 - cabin) + (lp1.low * 1.25f + body.band * 0.4f) * gi;
            const float tl = in.gain_l * (1 - cabin) + 0.62f * cabin, tr = in.gain_r * (1 - cabin) + 0.62f * cabin;
            g_l += (tl - g_l) * 0.0008f;
            g_r += (tr - g_r) * 0.0008f;
            float d[kLines], s = 0;
            for (int i = 0; i < kLines; i++) {
                d[i] = line[i][(w - kLen[i]) & (kMax - 1)];
                damp[i] += (d[i] - damp[i]) * 0.36f;
                s += damp[i];
            }
            for (int i = 0; i < kLines; i++) line[i][w] = x + (damp[i] - 0.5f * s) * 0.56f + 1e-20f;
            w = (w + 1) & (kMax - 1);
            float outletL=0,outletR=0;
            if (direct.active) {
                const float a=direct.extra[at-1];
                outletL=a*direct.left; outletR=a*direct.right;
            }
            const float wet = 0.105f * lv.echo * (1 - 0.8f * cabin);
            const float l = (outletL + x * g_l + (d[0] + d[2]) * wet * (g_l + 0.3f)) * lv.volume, rr = (outletR + x * g_r + (d[1] + d[3]) * wet * (g_r + 0.3f)) * lv.volume;
            float reverbL=0, reverbR=0;
            if (room.remaining) {
                const float a=room.left[at-1], b=room.right[at-1];
                const float mid=.5f*(a+b), side=.22f*(a-b);
                const float wetGain=.5f*(g_l+g_r)*lv.volume;
                reverbL=(mid+side)*wetGain; reverbR=(mid-side)*wetGain;
            }
            float left = std::tanh(l+reverbL), right = std::tanh(rr+reverbR);
            // Reserve headroom for the independently mixed engine and pop.
            // Unity through .30, then a smooth knee. Link channels to keep pan.
            const float peak = std::max(std::fabs(left),std::fabs(right));
            if (peak > .30f) {
                const float over = peak-.30f;
                const float gain = (.30f + over*(.15f/(.15f+over))) / peak;
                left *= gain;
                right *= gain;
            }
            lr[2 * k] = left;
            lr[2 * k + 1] = right;
        }
    }
};
}  // namespace spool
