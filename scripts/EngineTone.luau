-- Redline Automotive Overhaul road.2 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline suite road.2 only
-- EngineTone 0.24.0: Hermes, Hustler, Sungrazer, Riata Classic, Patriot, Injection, Transient, Parkland, Bogan, Youga, Youga XL, Transgressor, Guardian TX2, Sandking XL, Kamacho, Shuttle, Bandito, Dominator Buggy, Moocher, Akane, Greta, Sojourn, Grouse, Impaler 80, Crawler, Bison 04, Walton, Rumpo, Speedo, Shifter, FCR 1000, Arcturus, Lasso, Primo, Ganado, Reclaimer (both), Devanity, Manana, Emperor, Tulip M-100, Burrito, Blista, Bison, Phoenix, Ruiner, Tulip, Picador, Stallion, Deviant, Buccaneer, Chino, Rancher, Rebel, Intruder, Penumbra, Hellion, Slamvan, Alvino V1, Carbon RS, Sovereign 107, Sanchez, Street Blazer, Manchez, Bison 3800, Sandking XT, Aleutian, Lowline, Montagne, Montagne Pickup, Stanier, Vamos, Yosemite, Bison 900, Bobcat XL, Montagne XL, Stanier 55, Thrax, Windsor Drop, XLS, Baller, Impaler SZ, Dominator Classic, Coquette Classic, Gauntlet Custom, Chavos XS, Asterope GZ, Riata, Stanier G2, Dorado, Allander, Mamba GT, Zorrusso, Baller ST-D, Landstalker XL, Granger, Granger 3600LX, Contender, Yosemite 1500, Bison 1800, Mesa, Buffalo, Penumbra FF, Feroci, Dominator, Comet, Jubilee, Animus, APOC, Gresley XT, PMP 700, Paragon, Cavalcade XL, Caracara 4x4, Infernus, Cheetah, Emerus, Itali RSX, Coquette, Dominator ASP, Schafter V12, Dubsta, Astron, Sultan, Sentinel Classic 2, Futo, Tailgater S, Drafter, V-STR, Jugular, Growler, Carbonizzare, Elegy, Sugoi, Schafter S, Rebla GTS, Banshee, Vitello, Cypher, Vectre, Tempesta, Toros, Buffalo (2019), Comet S2, FR36, Gauntlet Hellfire, Vigero ZX Convertible, Dominator GT and Coquette D10. Additive engine loop layer using VISE.
-- Does not change game audio, Overrun, or Spool. One nearest traffic voice.
local native = vise.native
local audio = vise.audio
local Helpers = require("vise_helpers")
local function modelKey(name) return string.upper(Helpers.model_hash64(name)) end
local GAS_CONTROL = 0x5B9FD4E2
local CAM_POS, CAM_ROT = "0xF467A691A6ACDFDF", "0xA7D6A859FDAD2D4A"
local SEAT, TIMER, FADED = "0x8F49AC9944BF22DD", "0x582C0998B0981713", "0x20D007B80AB8D37F"
local CONFIG = {
    suiteGain = 1, masterGain = 1, partGain = 1, boundGain = 1, settleAt = 0,
    enabled = true,
    volume = 0.40, -- additive gain for EngineTone only
    insideGain = 0.76,
    outsideGain = 1.12201845, -- +1 dB, only in third person
    near = 5, far = 35,
    stageGain = {1, 1.04, 1.08, 1.13, 1.18},
    exhaustGain = {stock = 1, small = 1.01, bolted = 1.04, sport = 1.04, street = 1.08},
    trafficVolume = 0.25, -- base gain for ambient traffic (replaces 0.55; <=0 disables traffic scan)
    trafficCabinThird = 0.55, -- cabin attenuation when player is inside a vehicle (3rd-person)
    trafficCabinFirst = 0.38, -- cabin attenuation when player is inside a vehicle (1st-person)
    trafficRadius = 24, -- nearby traffic scan radius (m)
    trafficKeepRadius = 26, -- nearby traffic keep-alive radius (m)
    trafficRolloffPower = 2.2, -- nonlinear distance rolloff exponent
    trafficMinSoftnessStock = 0.38, -- minimum roadMix softness for stock traffic
    trafficMinSoftnessTuned = 0.18, -- minimum roadMix softness for tuned traffic
}
local ENGINE_STAGE = {[0x04BF7D0E] = 3, [0x05F7B77F] = 4, [0x1046941C] = 2, [0x11EDCF6B] = 3, [0x194A586E] = 3, [0x1D07C02C] = 1, [0x1E8930A1] = 1, [0x202B6BE6] = 2, [0x2711E7F7] = 3, [0x2894C4FC] = 4, [0x2D588206] = 4, [0x55231E1C] = 3, [0x71F2D7BB] = 1, [0x77B196AF] = 1, [0x78871B1F] = 3, [0x83FD8E1A] = 4, [0x84E1FD99] = 2, [0x86E837E1] = 4, [0x86EB3522] = 2, [0x93CC2DB7] = 3, [0xA06346E5] = 2, [0xA4136F72] = 3, [0xA6445F6C] = 1, [0xA80762F2] = 2, [0xAD4B8624] = 1, [0xAF0083DC] = 4, [0xB2780ACF] = 2, [0xB46A82A2] = 4, [0xC0B22743] = 1, [0xC2FB98DA] = 3, [0xD11FCC53] = 1, [0xD4AA3C37] = 4, [0xDF3A6888] = 2, [0xE138DC3E] = 1, [0xEE815092] = 4, [0xEFEB79A3] = 2}
local EXHAUST = {[0x5B52408D] = "small", [0x535F9F88] = "bolted", [0xA88C59EC] = "street"}
local BANDS = {{name = "idle", rpm = 760}, {name = "low", rpm = 2610}, {name = "mid", rpm = 4140}, {name = "high", rpm = 5530}}
-- Profiles have their own loop centers and part IDs. Each car uses just one
-- four-loop engine binding. The stock name is also the fallback for unknown tips.
local function bands(idle, low, mid, high)
    return {{name="idle", rpm=idle}, {name="low", rpm=low}, {name="mid", rpm=mid}, {name="high", rpm=high}}
end
local models = {
    [modelKey("hermes")] = {pilotDefault=123, pilotTips={}, label="Mercury flathead", prefix="mercflat_", startup=1.8, bands=bands(825,1350,2175,3525), level=.96, fittedOnly=true,
        exhausts={[0xDB976875]="sport", [0x06AE3DB6]="sport", [0xCE364C93]="sport", [0xCCBF4AFD]="street", [0xFF78AF03]="street"}},
    [modelKey("hustler")] = {pilotDefault=124, pilotTips={}, label="Deuce flathead", prefix="deuce_", startup=1.8, bands=bands(825,1725,2175,3525), level=.96, fittedOnly=true,
        exhausts={[0xA1CCC29E]="sport", [0xEE385B84]="sport", [0xFAA5745E]="sport", [0xB5BE6A91]="sport", [0xA0925EBC]="sport", [0x976B2DEB]="street", [0x56ECCB6A]="street"}},
    [modelKey("sungrazer")] = {pilotDefault=125, pilotTips={}, label="Comet 170", prefix="comet6_", startup=1.8, bands=bands(800,1300,2500,4100), level=.96, fittedOnly=true,
        exhausts={[0xDBBD50C0]="sport", [0xDF74583E]="street"}},
    [modelKey("riataclassic")] = {pilotDefault=109, pilotTips={}, label="Bronco 302", prefix="windsor_", startup=1.8, bands=bands(600,1950,2700,4575), level=.96, fittedOnly=true,
        exhausts={[0x2DF44793]="sport", [0xD6439833]="street"}},
    [modelKey("patriot3")] = {pilotDefault=126, pilotTips={}, label="H1 6.2 diesel", prefix="h1diesel_", startup=1.8, bands=bands(825,1425,1950,2850), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("bfinjection4")] = {pilotDefault=127, pilotTips={}, label="Baja 1600", prefix="baja_", startup=1.8, bands=bands(750,1650,3150,3750), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("willard")] = {pilotDefault=128, pilotTips={}, label="Regal 2.0T", prefix="regal_", startup=1.8, bands=bands(900,1950,4050,5850), level=.96, fittedOnly=true,
        exhausts={[0xCBFD9647]="sport", [0x6DB7D8DD]="street"}},
    [modelKey("parkland")] = {pilotDefault=110, pilotTips={}, label="Kingswood 400", prefix="estate_", startup=1.8, bands=bands(900,1500,3375,4425), level=.96, fittedOnly=true,
        exhausts={[0x123287FD]="sport", [0xFC1D5AA3]="sport", [0x2B7A3964]="sport", [0xD25F8850]="street", [0xE4C4ABF2]="street"}},
    [modelKey("bogan")] = {pilotDefault=129, pilotTips={}, label="Stratus 2.7", prefix="stratus_", startup=1.8, bands=bands(700,2300,3800,5800), level=.96, fittedOnly=true,
        exhausts={[0x8E010D93]="sport", [0x1AA5D771]="street", [0xA96BC468]="street"}},
    [modelKey("youga2")] = {pilotDefault=111, pilotTips={}, label="Tradesman 318", prefix="trades_", startup=1.8, bands=bands(825,1500,2850,3825), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("yougaxl")] = {pilotDefault=112, pilotTips={}, label="Maxi 360", prefix="maxi_", startup=1.8, bands=bands(750,1575,2700,4050), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("transgressor")] = {pilotDefault=113, pilotTips={}, label="Cougar 289", prefix="cougar_", startup=1.8, bands=bands(600,1650,3675,4200), level=.96, fittedOnly=true,
        exhausts={[0xE93F81FD]="sport", [0xEA02046A]="sport", [0xE03F7131]="sport", [0x322313C3]="street", [0x9995E3DF]="street"}},
    [modelKey("guardiantx2")] = {pilotDefault=130, pilotTips={}, label="F650 6.7", prefix="medium67_", startup=1.8, bands=bands(600,1200,1800,2775), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("sandking_4dr")] = {pilotDefault=131, pilotTips={}, label="F250 6.7", prefix="sd67_", startup=1.8, bands=bands(600,1200,1800,2775), level=.96, fittedOnly=true,
        exhausts={[0x27F39A8F]="sport", [0x90D0EC48]="sport", [0x74EBB47E]="sport", [0xC439D30D]="street", [0x30CAD5A6]="street"}},
    [modelKey("kamacho")] = {pilotDefault=132, pilotTips={}, label="Crew Chief 3.6", prefix="crew_", startup=1.8, bands=bands(700,2600,4200,6200), level=.96, fittedOnly=true,
        exhausts={[0xE821D57A]="sport", [0x869C1270]="sport", [0x69D9D8EC]="sport", [0x4F97A468]="street", [0xE9491739]="street"}},
    [modelKey("shuttle")] = {pilotDefault=133, pilotTips={}, label="Transit 3.7", prefix="transit37_", startup=1.8, bands=bands(700,2200,4400,5100), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("bandito")] = {pilotDefault=134, pilotTips={}, label="Buggy 1600", prefix="dune_", startup=1.8, bands=bands(750,1650,2700,3750), level=.96, fittedOnly=true, openAir=true,
        exhausts={}},
    [modelKey("dominatorbuggy")] = {pilotDefault=114, pilotTips={}, label="Mustang Baja 289", prefix="baja289_", startup=1.8, bands=bands(600,1650,3675,4200), level=.96, fittedOnly=true,
        exhausts={[0xC88CAC7A]="sport", [0xA04E5BFE]="sport", [0x4CD5C4DE]="sport", [0xB14531BC]="sport", [0x3FAE4E9C]="sport", [0x246818F0]="sport", [0xAC1FF3A9]="street", [0x4D60EA01]="street", [0x1101F220]="street"}},
    [modelKey("moocher")] = {pilotDefault=115, pilotTips={}, label="Southwind 454", prefix="southwind_", startup=1.8, bands=bands(825,1800,2400,3450), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("akane")] = {pilotDefault=135, pilotTips={}, label="Sonic 1.4T", prefix="sonic_", startup=1.8, bands=bands(750,2550,4200,5250), level=.96, fittedOnly=true,
        exhausts={[0xEC02A235]="sport", [0xA92DB504]="street", [0x5778F91C]="street"}},
    [modelKey("greta")] = {pilotDefault=136, pilotTips={}, label="Jetta 1.4 TSI", prefix="jetta_", startup=1.8, bands=bands(750,1950,4500,5550), level=.96, fittedOnly=true,
        exhausts={[0x447C89D8]="sport", [0xF8B9712B]="street", [0x27474F6E]="street"}},
    [modelKey("minivan")] = {pilotDefault=137, pilotTips={}, label="Caravan 3.6", prefix="caravan_", startup=1.8, bands=bands(700,2700,3500,5900), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("grouse")] = {pilotDefault=138, pilotTips={}, label="Skylark 3300", prefix="skylark_", startup=1.8, bands=bands(700,1900,3300,4300), level=.96, fittedOnly=true,
        exhausts={[0xE99871FE]="sport", [0x946EC7AC]="street"}},
    [modelKey("impaler6")] = {pilotDefault=116, pilotTips={}, label="Impala 305", prefix="imp80_", startup=1.8, bands=bands(825,1650,3075,4275), level=.96, fittedOnly=true,
        exhausts={[0x5AAF9803]="sport", [0x7228CA5D]="street"}},
    [modelKey("crawler")] = {pilotDefault=139, pilotTips={}, label="Scrambler 258", prefix="cj8_", startup=1.8, bands=bands(700,1700,2800,4400), level=.96, fittedOnly=true,
        exhausts={[0x5FB6099E]="sport", [0xB6BCB656]="street", [0x1555F4DF]="street"}},
    [modelKey("bison")] = {pilotDefault=140, pilotTips={}, label="Cummins 5.9 CR", prefix="cr59_", startup=1.8, bands=bands(800,1400,2200,2900), level=.96, fittedOnly=true,
        exhausts={[0xB859A634]="sport", [0xFDBDB0FF]="sport", [0x4D5DD03E]="sport", [0x5F697455]="street", [0x2C6A0D8B]="street"}},
    [modelKey("walton")] = {pilotDefault=141, pilotTips={}, label="S10 2.8", prefix="s10_", startup=1.8, bands=bands(800,2100,3400,4900), level=.96, fittedOnly=true,
        exhausts={[0xF4F31AB6]="sport", [0x021D350A]="sport", [0x40BF3159]="sport", [0xF7991FFA]="street", [0x2D960B07]="street"}},
    [modelKey("rumpo")] = {pilotDefault=117, pilotTips={}, label="Econoline 5.4", prefix="econoline_", startup=1.8, bands=bands(750,2025,3300,4575), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("speedo")] = {pilotDefault=118, pilotTips={}, label="Express 6.0", prefix="van60_", startup=1.8, bands=bands(825,2175,3825,5475), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("shifter")] = {pilotDefault=142, pilotTips={}, label="Transit 3.5 EB", prefix="transit_", startup=1.8, bands=bands(800,2000,3600,5700), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("fcr")] = {pilotDefault=143, pilotTips={}, label="R nineT boxer", prefix="rnine_", startup=1.8, bands=bands(1200,3300,5100,7500), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x76B018D6]="sport", [0xD32251B9]="sport", [0x1705A513]="street"}},
    [modelKey("asterope2")] = {pilotDefault=82, streetSoftness=.20, pilotTips={}, label="Camry 3.0 1MZ-FE", prefix="cam30_", startup=1.8, bands=bands(800,2300,4500,5500), level=.96, fittedOnly=true,
        exhausts={[0x2D801946]="sport", [0x66B58BB0]="street"}},
    [modelKey("arcturus")] = {pilotDefault=84, pilotTips={}, label="Mark VIII 4.6", prefix="mk8_", startup=1.8, bands=bands(975,2025,3450,5400), level=.96, fittedOnly=true,
        exhausts={[0xFEFB8404]="sport", [0x6391CD2F]="street"}},
    [modelKey("lasso")] = {pilotDefault=49, pilotTips={}, label="MX-5 NA", prefix="reatta_", startup=1.8, bands=bands(700,1900,3300,4500), level=.96, fittedOnly=true,
        exhausts={[0x0C8E03E9]="sport", [0xC7AA7903]="street"}},
    [modelKey("primo")] = {pilotDefault=83, pilotTips={}, label="Seville STS 4.6", prefix="sts_", startup=1.8, bands=bands(675,1950,4200,5400), level=.96, fittedOnly=true,
        exhausts={[0xD6665D2F]="sport", [0x89054272]="street"}},
    [modelKey("ganado")] = {pilotDefault=95, pilotTips={}, label="Ranchero 351C", prefix="ranchero_", startup=1.8, bands=bands(675,2400,3525,5325), level=.96, fittedOnly=true,
        exhausts={[0x3A2C5E4F]="sport", [0xD6B81768]="sport", [0xE4CEB395]="sport", [0x9BE721C3]="sport", [0x4CBA0316]="sport", [0xC187ECB0]="sport", [0x960395A8]="sport", [0xE73E3820]="sport", [0x3F1FE7E2]="street", [0xD888195C]="street"}},
    [modelKey("reclaimerclassic")] = {pilotDefault=96, pilotTips={}, label="F250 390 FE", prefix="f250_", startup=1.8, bands=bands(750,1725,3150,3900), level=.96, fittedOnly=true,
        exhausts={[0x28C193AA]="sport", [0x7E1D3E60]="sport", [0x6D151BF8]="sport", [0x28C596D6]="sport", [0xF475AE37]="street"}},
    [modelKey("reclaimer")] = {pilotDefault=66, pilotTips={}, label="Ranger 2.3", prefix="ranger_", startup=1.8, bands=bands(900,2100,4200,5850), level=.96, fittedOnly=true,
        exhausts={[0xACB62873]="sport", [0x9F7B8DFE]="sport", [0xBB214549]="sport", [0xD1B0F264]="sport", [0x87D15D8A]="street"}},
    [modelKey("devanity")] = {pilotDefault=97, pilotTips={}, label="Eldorado 390", prefix="eldo59_", startup=1.8, bands=bands(900,1500,2925,3750), level=.96, fittedOnly=true,
        exhausts={[0x5E9CA59A]="sport", [0xC8FB7A5A]="street"}},
    [modelKey("manana")] = {pilotDefault=98, pilotTips={}, label="Eldorado 425", prefix="eldo77_", startup=1.8, bands=bands(750,1800,2700,4275), level=.96, fittedOnly=true,
        exhausts={[0x86C8E5FD]="sport", [0x2B352EFF]="street"}},
    [modelKey("emperor")] = {pilotDefault=99, pilotTips={}, label="Fleetwood HT4100", prefix="ht41_", startup=1.8, bands=bands(975,1575,2550,3750), level=.96, fittedOnly=true,
        exhausts={[0x7D7623E2]="sport", [0x6EE186B9]="street"}},
    [modelKey("tulip2")] = {pilotDefault=85, pilotTips={}, label="Malibu 305", prefix="malibu_", startup=1.8, bands=bands(825,1950,2925,4200), level=.96, fittedOnly=true,
        exhausts={[0xBE14EE60]="sport", [0x649F3B76]="sport", [0x9B162983]="sport", [0x76986088]="sport", [0x46B280BD]="street"}},
    [modelKey("burrito")] = {pilotDefault=119, pilotTips={}, label="Express 5.7", prefix="express_", startup=1.8, bands=bands(825,1500,2850,4425), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("blista2")] = {pilotDefault=40, pilotTips={}, label="CRX Si 1.5", prefix="crx_", startup=1.8, bands=bands(750,2700,4650,6000), level=.96, fittedOnly=true,
        exhausts={[0xA205D912]="sport", [0xD2803DE6]="sport", [0xA385D9AE]="street"}},
    [modelKey("bison4")] = {pilotDefault=144, pilotTips={}, label="Ram 5.9 12V", prefix="ram12_", startup=1.8, bands=bands(600,1200,1900,2500), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("phoenix")] = {pilotDefault=86, pilotTips={}, label="Firebird 400", prefix="ta77_", startup=1.8, bands=bands(750,2250,3525,4500), level=.96, fittedOnly=true,
        exhausts={[0x1358B68F]="sport", [0xEFE46F97]="sport", [0x100925E0]="sport", [0x1466AE97]="sport", [0xCCFC9FC4]="street"}},
    [modelKey("ruiner")] = {pilotDefault=87, pilotTips={}, label="Trans Am 305", prefix="ta82_", startup=1.8, bands=bands(750,1875,3375,3900), level=.96, fittedOnly=true,
        exhausts={[0xE847235D]="sport", [0x0244DF78]="sport", [0xE4EFA4CE]="sport", [0x126F7FD5]="sport", [0x4946ED83]="street"}},
    [modelKey("tulip")] = {pilotDefault=88, pilotTips={}, label="Chevelle 350", prefix="chevelle_", startup=1.8, bands=bands(750,1800,3150,4725), level=.96, fittedOnly=true,
        exhausts={[0xBC2BF35F]="sport", [0x50E11CC7]="sport", [0x5F2AB95A]="sport", [0xDD74B5F0]="sport", [0xBBC873F8]="sport", [0x48980D95]="sport", [0x64AEC5C2]="sport", [0x11329ECB]="sport", [0x3FDC7C1E]="street", [0x2DB7D675]="street"}},
    [modelKey("picador")] = {pilotDefault=89, pilotTips={}, label="El Camino 350", prefix="elcam_", startup=1.8, bands=bands(675,2400,3750,5250), level=.96, fittedOnly=true,
        exhausts={[0x7A3C06C0]="sport", [0xC13794B6]="sport", [0x86C1C7A8]="sport", [0x68AF8B9C]="sport", [0xC66FC71B]="street"}},
    [modelKey("stallion")] = {pilotDefault=90, pilotTips={}, label="442 400", prefix="cutlass_", startup=1.8, bands=bands(825,2250,3525,5100), level=.96, fittedOnly=true,
        exhausts={[0x786B36A2]="sport", [0xFD3EC047]="sport", [0xBFAB4429]="sport", [0x43E54C9B]="sport", [0x23780BC1]="street"}},
    [modelKey("deviant")] = {pilotDefault=91, pilotTips={}, label="Javelin 401", prefix="amc_", startup=1.8, bands=bands(750,1725,3300,4500), level=.96, fittedOnly=true,
        exhausts={[0x4CFE5338]="sport", [0x67A1887E]="sport", [0xA20EFC30]="sport", [0xC928CA63]="sport", [0xEC191043]="street"}},
    [modelKey("buccaneer")] = {pilotDefault=100, pilotTips={}, label="Riviera 425", prefix="riv_", startup=1.8, bands=bands(825,1875,2925,4950), level=.96, fittedOnly=true,
        exhausts={[0xEDFF3906]="sport", [0x28732DED]="sport", [0x25A4A9A4]="sport", [0x5362051E]="sport", [0x0025DEA7]="street"}},
    [modelKey("chino")] = {pilotDefault=101, pilotTips={}, label="Continental 430", prefix="lincoln_", startup=1.8, bands=bands(750,1425,3000,3975), level=.96, fittedOnly=true,
        exhausts={[0x031A6654]="sport", [0x384850AF]="street"}},
    [modelKey("rancher")] = {pilotDefault=102, pilotTips={}, label="K10 350", prefix="k10_", startup=1.8, bands=bands(750,1800,2700,4575), level=.96, fittedOnly=true,
        exhausts={[0x66D9D17A]="sport", [0x94832CCC]="sport", [0x2FBC6340]="sport", [0x10A02654]="sport", [0x55BE308F]="street"}},
    [modelKey("rebel")] = {pilotDefault=145, pilotTips={}, label="Hilux 22R", prefix="hilux_", startup=1.8, bands=bands(750,2100,3150,4950), level=.96, fittedOnly=true,
        exhausts={[0xF3A6DFCE]="sport", [0xE0A239C5]="sport", [0x253042E0]="sport", [0x979E28CE]="sport", [0xC69706BF]="street"}},
    [modelKey("intruder")] = {pilotDefault=146, pilotTips={}, label="Q45 VK45DE", prefix="q45_", startup=1.8, bands=bands(675,2100,4050,5625), level=.96, fittedOnly=true,
        exhausts={[0x5D589B43]="sport", [0x89F6720A]="sport", [0x6E99BB51]="street"}},
    [modelKey("penumbra")] = {pilotDefault=147, pilotTips={}, label="Eclipse GT 6G75", prefix="e4_", startup=1.8, bands=bands(600,2400,3800,6000), level=.96, fittedOnly=true,
        exhausts={[0xAE4FA98B]="sport", [0x1F378D9D]="sport", [0x0171520D]="street"}},
    [modelKey("hellion")] = {pilotDefault=148, pilotTips={}, label="Patrol TB42", prefix="patrol_", startup=1.8, bands=bands(900,1500,3100,3800), level=.96, fittedOnly=true,
        exhausts={[0x266C5A1A]="sport", [0x2A216184]="street"}},
    [modelKey("slamvan")] = {pilotDefault=103, pilotTips={}, label="F100 Y-block 272", prefix="f100_", startup=1.8, bands=bands(825,1800,2550,4725), level=.96, fittedOnly=true,
        exhausts={[0xE20403BE]="sport", [0xF7DEAF73]="sport", [0x1B50F723]="sport", [0xF869B155]="sport", [0xD2F6E6C4]="street"}},
    [modelKey("alvinov1")] = {pilotDefault=149, pilotTips={}, label="Panigale V4", prefix="pani_", startup=1.8, bands=bands(1350,5400,7800,11400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x51718FFA]="sport", [0xA3BC348E]="sport", [0x917E9013]="street"}},
    [modelKey("carbonrs")] = {pilotDefault=150, pilotTips={}, label="Ninja ZX10R", prefix="zx10_", startup=1.8, bands=bands(1200,4650,9000,11400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x29D08FED]="sport", [0x60B47DB8]="sport", [0xDE89F961]="street"}},
    [modelKey("sovereign107")] = {pilotDefault=151, pilotTips={}, label="Road King 107", prefix="roadking_", startup=1.8, bands=bands(1100,1650,3750,5400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x93A9C3FA]="sport", [0xDA45D131]="street"}},
    [modelKey("sanchez")] = {pilotDefault=152, pilotTips={}, label="YZ450F", prefix="yz_", startup=1.8, bands=bands(2000,4200,6600,10200), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0xC1B52560]="sport", [0xDC2FDA51]="sport", [0x365095FF]="street"}},
    [modelKey("blazer4")] = {pilotDefault=153, pilotTips={}, label="Raptor 700", prefix="raptor700_", startup=1.8, bands=bands(1600,3300,4800,8400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x2EE0FF64]="sport", [0x6F778090]="sport", [0x6638EE13]="street"}},
    [modelKey("manchez")] = {pilotDefault=154, pilotTips={}, label="WR450F", prefix="wr_", startup=1.8, bands=bands(2000,4200,7800,9900), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x2FA1E535]="sport", [0xC70193F6]="sport", [0xA38CA005]="street"}},
    [modelKey("bison3800")] = {pilotDefault=155, pilotTips={}, label="Cummins 6.7", prefix="cummins_", startup=1.8, bands=bands(800,1300,1700,2900), level=.96, fittedOnly=true,
        exhausts={[0xD452D12A]="sport", [0x576457C3]="sport", [0x37FE98F8]="sport", [0xA8C6FA13]="sport", [0xAD3B0967]="street"}},
    [modelKey("sandkingxt")] = {pilotDefault=156, pilotTips={}, label="Power Stroke 6.7", prefix="powerstroke_", startup=1.8, bands=bands(675,1425,1875,2850), level=.96, fittedOnly=true,
        exhausts={[0x05432983]="sport", [0x005F9FBC]="sport", [0xDBFAD6F3]="sport", [0xC9BB3274]="sport", [0xD9EAD213]="street"}},
    [modelKey("aleutian")] = {pilotDefault=157, pilotTips={}, label="Expedition 3.5", prefix="exped_", startup=1.8, bands=bands(800,2400,3300,5400), level=.96,
        exhausts={}},
    [modelKey("lowline")] = {pilotDefault=65, pilotTips={}, label="Taurus 3.5", prefix="taur_", startup=1.8, bands=bands(800,2400,3800,5400), level=.96,
        exhausts={[0x9F077CA9]="sport", [0xDE0B7CEC]="sport", [0xB26FA5B5]="street"}},
    [modelKey("montagne")] = {pilotDefault=68, pilotTips={}, label="Explorer Sport 3.5", prefix="expl_", startup=1.8, bands=bands(700,2600,3800,6400), level=.96,
        exhausts={[0xE54FCD92]="sport", [0xE656D30C]="sport", [0xC9CC19F7]="street"}},
    [modelKey("montagnepu")] = {pilotDefault=80, pilotTips={}, label="Sport Trac 4.6", prefix="trac_", startup=1.8, bands=bands(675,2175,4350,4800), level=.96,
        exhausts={[0x79F1ACBF]="sport", [0x50C6DA6A]="sport", [0x252D0337]="sport", [0x676B08D2]="sport", [0x591DEC38]="street"}},
    [modelKey("stanier")] = {pilotDefault=120, pilotTips={}, label="Crown Victoria 98", prefix="cv98_", startup=1.8, bands=bands(600,2250,3150,4875), level=.96,
        exhausts={}},
    [modelKey("vamos")] = {pilotDefault=92, pilotTips={}, label="Nova 350", prefix="nova_", startup=1.8, bands=bands(825,1875,3150,4950), level=.96,
        exhausts={[0x1631C664]="sport", [0x4BAC3160]="sport", [0xF705106C]="sport", [0x2D297CB4]="sport", [0xE554ED10]="street"}},
    [modelKey("yosemite")] = {pilotDefault=94, pilotTips={}, label="C10 350", prefix="c10_", startup=1.8, bands=bands(825,1875,3375,5550), level=.96,
        exhausts={[0xFE583BF4]="sport", [0xEC629809]="sport", [0xC3BE04A1]="sport", [0xD605292F]="sport", [0x713F5FA5]="street"}},
    [modelKey("bison900")] = {pilotDefault=104, pilotTips={}, label="Ram 5.9", prefix="ram95_", startup=1.8, bands=bands(825,2175,2850,4050), level=.96,
        exhausts={[0xCB31271A]="sport", [0x77497F48]="sport", [0x82659580]="sport", [0x55873A74]="sport", [0x71F4F34F]="street"}},
    [modelKey("bobcatxl")] = {pilotDefault=105, pilotTips={}, label="C20 454", prefix="c20_", startup=1.8, bands=bands(750,1725,3225,4200), level=.96,
        exhausts={[0x31B6992A]="sport", [0x184E6652]="sport", [0x5E9372DB]="sport", [0x5C44E896]="sport", [0x0146329A]="street"}},
    [modelKey("montagnexl")] = {pilotDefault=81, pilotTips={}, label="Explorer XLT 4.0", prefix="xlt_", startup=1.8, bands=bands(900,1900,3300,5200), level=.96,
        exhausts={[0xA5CA20EF]="sport", [0x977A8450]="street"}},
    [modelKey("stanier55")] = {pilotDefault=106, pilotTips={}, label="Crown Victoria 272", prefix="cv55_", startup=1.8, bands=bands(825,1425,2550,3975), level=.96,
        exhausts={[0x3C436D39]="sport", [0x29C8C844]="street"}},
    [modelKey("thrax")] = {pilotDefault=54, pilotTips={}, label="Thrax W16 (Chiron)", prefix="divo_", startup=1.8, bands=bands(638,2138,4275,5438), level=.96,
        exhausts={}},
    [modelKey("windsor2")] = {pilotDefault=158, pilotTips={}, label="Dawn V12", prefix="dawn_", startup=1.8, bands=bands(650,2050,3600,5250), level=.96,
        exhausts={[0x5DEA7954]="sport", [0x63EA84F4]="sport", [0xC4194C80]="street"}},
    [modelKey("xls")] = {pilotDefault=67, pilotTips={}, label="GLS 550", prefix="gls_", startup=1.8, bands=bands(675,1650,4275,4875), level=.96,
        exhausts={[0xBBF35672]="sport", [0x20FD9429]="sport", [0x3B21C639]="street"}},
    [modelKey("baller2")] = {pilotDefault=69, pilotTips={}, label="Range Rover Sport 5.0", prefix="rrs_", startup=1.8, bands=bands(675,1800,3075,5850), level=.96,
        exhausts={[0xFE26AD38]="sport", [0xFA2F2799]="sport", [0xED1E0D77]="street"}},
    [modelKey("impaler5")] = {pilotDefault=63, pilotTips={}, label="Impala SS LT1", prefix="ss95_", startup=1.8, bands=bands(675,1800,3300,4500), level=.96,
        exhausts={[0x3860B28B]="sport", [0x2B9E9907]="sport", [0x63B88A9A]="sport", [0x94A16C6B]="sport", [0xD399EA0F]="street"}},
    [modelKey("dominatorclassic")] = {pilotDefault=121, pilotTips={}, label="Mustang 289", prefix="pony_", startup=1.8, bands=bands(750,1875,3450,4725), level=.96,
        exhausts={[0x56EDFF70]="sport", [0x45445C1D]="sport", [0x96FF8C0D]="sport", [0xFD55D8B8]="sport", [0xEE793AFF]="street"}},
    [modelKey("coquette2")] = {pilotDefault=93, pilotTips={}, label="Sting Ray 327", prefix="c2_", startup=1.8, bands=bands(825,1950,3450,5250), level=.96,
        exhausts={[0xC3B838DD]="sport", [0x98E8E333]="sport", [0xB04692F2]="sport", [0xC28C377D]="sport", [0x9D156C90]="street"}},
    [modelKey("gauntlet5")] = {pilotDefault=122, pilotTips={}, label="Challenger 440", prefix="chall_", startup=1.8, bands=bands(750,1800,3450,4500), level=.96,
        exhausts={[0x468749DC]="sport", [0x50F9DFA9]="sport", [0x7E8BBACC]="sport", [0x9349E448]="sport", [0x6CCB9738]="street"}},
    [modelKey("chavosxs")] = {pilotDefault=61, pilotTips={}, label="Accord Sport 2.0T", prefix="j35_", startup=1.8, bands=bands(700,2400,3800,6100), level=.96,
        exhausts={[0xC3C41111]="sport", [0xF3887B25]="street"}},
    [modelKey("riata")] = {pilotDefault=78, pilotTips={}, label="Bronco 2.7", prefix="bronco_", startup=1.8, bands=bands(700,1800,3800,5300), level=.96,
        exhausts={[0xFE846687]="sport", [0xF8FD5B79]="sport", [0xD69196A2]="sport", [0x8F4721CE]="sport", [0x5A17B730]="street"}},
    [modelKey("stanierg2")] = {pilotDefault=34, pilotTips={[0x5D78F810]=34,[0x4BE0D174]=34}, label="Crown Victoria 4.6", prefix="vic_", startup=1.8, bands=bands(675,2250,3075,5475), level=.96,
        exhausts={[0xE8CA8EB5]="sport", [0x5D78F810]="sport", [0x79D4AD2F]="sport", [0x836AC05B]="sport", [0x4BE0D174]="street"}},
    [modelKey("dorado")] = {pilotDefault=107, pilotTips={}, label="Durango 5.9", prefix="magnum_", startup=1.8, bands=bands(600,2100,3225,4050), level=.96,
        exhausts={[0xC0A54C51]="sport", [0x9DFF8706]="street"}},
    [modelKey("allander")] = {pilotDefault=77, streetSoftness=.18, pilotTips={}, label="RAV4 2.5", prefix="rav_", startup=1.8, bands=bands(900,2400,4350,6150), level=.96,
        exhausts={[0x69EBB7F4]="sport", [0x3C265B8A]="sport", [0x53EC88C2]="street"}},
    [modelKey("mambagt")] = {pilotDefault=108, pilotTips={}, label="Daytona Coupe 289", prefix="daytona_", startup=1.8, bands=bands(900,2850,4275,5700), level=.96,
        exhausts={[0xEBD83D67]="sport", [0x3C9D5EF0]="sport", [0x2CB5BF25]="sport", [0x755B506F]="street"}},
    [modelKey("zorrusso")] = {pilotDefault=39, pilotTips={}, label="Zerouno V10", prefix="zero_", startup=1.8, bands=bands(960,2580,4980,6000), level=.96,
        exhausts={}},
    [modelKey("baller8")] = {pilotDefault=64, pilotTips={}, label="Range Rover P530", prefix="p530_", startup=1.8, bands=bands(675,1800,3750,4950), level=.96,
        exhausts={[0x39D8CBC9]="sport", [0xD80805ED]="sport", [0x6DFCB0B8]="street"}},
    [modelKey("landstalker2")] = {pilotDefault=73, pilotTips={}, label="Navigator L", prefix="nav_", startup=1.8, bands=bands(700,1800,3600,5000), level=.96,
        exhausts={[0x520877B6]="sport", [0x74EEBC4A]="sport", [0x6E38AC9E]="street"}},
    [modelKey("granger")] = {pilotDefault=70, pilotTips={}, label="Suburban 5.3", prefix="sub_", startup=1.8, bands=bands(675,2175,3900,4650), level=.96,
        exhausts={[0xDA76484B]="sport", [0xB5B47EC8]="street"}},
    [modelKey("granger3600lx")] = {pilotDefault=42, pilotTips={}, label="Suburban LTZ", prefix="ltz_", startup=1.8, bands=bands(675,1875,4050,4725), level=.96,
        exhausts={[0xCCD4D9B2]="sport", [0xA72E033D]="sport", [0xC0F0200E]="street"}},
    [modelKey("contender")] = {pilotDefault=72, pilotTips={}, label="Tundra 5.7", prefix="tundra_", startup=1.8, bands=bands(675,1650,3375,5025), level=.96,
        exhausts={[0x400A8411]="sport", [0x5258A8AD]="sport", [0x61A74732]="sport", [0x727E68E0]="sport", [0x35B07019]="street"}},
    [modelKey("yosemite1500")] = {pilotDefault=71, pilotTips={}, label="Silverado 5.3", prefix="silver_", startup=1.8, bands=bands(600,1725,4125,5625), level=.96,
        exhausts={[0x65BF0987]="sport", [0x57F96DFC]="sport", [0x2E979B39]="sport", [0xBBA73B4A]="sport", [0xC72B5252]="street"}},
    [modelKey("bison1800")] = {pilotDefault=44, pilotTips={}, label="Ram 1500 HEMI", prefix="ram_", startup=1.8, bands=bands(750,1725,3225,5475), level=.96,
        exhausts={[0xAEAB19BB]="sport", [0x8439C4D9]="sport", [0x31B49FD0]="sport", [0x7751AB09]="sport", [0x8252C247]="street"}},
    [modelKey("mesa")] = {pilotDefault=79, pilotTips={}, label="Wrangler JK", prefix="jk_", startup=1.8, bands=bands(700,2600,3700,5100), level=.96,
        exhausts={[0x5C66A336]="sport", [0xA7A639B8]="street"}},
    [modelKey("buffalo")] = {pilotDefault=48, pilotTips={}, label="Charger SRT8", prefix="rt_", startup=1.8, bands=bands(675,2175,3450,4575), level=.96,
        exhausts={[0x359FF03F]="sport", [0xBFFD8C5C]="sport", [0xDD534707]="street"}},
    [modelKey("penumbraff")] = {pilotDefault=31, pilotTips={[0x4E0CDD8D]=31,[0x88B0D6E8]=31}, label="Eclipse GS-T", prefix="gst_", startup=1.8, bands=bands(900,2550,3900,6300), level=.96,
        exhausts={[0xFF524019]="sport", [0x4E0CDD8D]="sport", [0x88B0D6E8]="street"}},
    [modelKey("feroci")] = {pilotDefault=57, pilotTips={}, label="GS300 2JZ GE", prefix="aristo_", startup=1.8, bands=bands(800,2100,3500,5700), level=.96,
        exhausts={[0xE3C4A59C]="sport", [0xADC11885]="sport", [0xF8B1AE65]="street"}},
    [modelKey("dominator")] = {pilotDefault=59, pilotTips={}, label="Mustang GT 4.6", prefix="s197_", startup=1.8, bands=bands(750,2325,4425,6675), level=.96,
        exhausts={[0x13474892]="sport", [0xEF208045]="sport", [0x373A98FA]="sport", [0x680D7A9F]="sport", [0x53AE51E1]="street"}},
    [modelKey("cometretro")] = {pilotDefault=53, pilotTips={}, label="930 Turbo", prefix="air911_", startup=1.8, bands=bands(900,2400,3900,5900), level=.96,
        exhausts={[0x1D447A70]="sport", [0x3EA93C11]="sport", [0x15090429]="street"}},
    [modelKey("jubilee")] = {pilotDefault=159, pilotTips={}, label="Cullinan", prefix="cullinan_", startup=1.8, bands=bands(650,1700,3500,4450), level=.96,
        exhausts={[0x1087B4F3]="sport", [0x2B066378]="sport", [0x85B79781]="street"}},
    [modelKey("animus")] = {pilotDefault=47, pilotTips={}, label="RS7 C8", prefix="a7_", startup=1.8, bands=bands(800,2100,3900,5900), level=.96,
        exhausts={[0xE04C68F4]="sport", [0xD8A07405]="sport", [0x2B8B99DA]="street"}},
    [modelKey("zion2")] = {pilotDefault=23, pilotTips={[0x8D587899]=23,[0x73F5C814]=23}, label="M6 S85", prefix="m6_", startup=1.8, bands=bands(900,2160,4260,7800), level=.96,
        exhausts={[0x8D587899]="sport", [0x73F5C814]="sport", [0x42A1F3E5]="street"}},
    [modelKey("gresleyxt")] = {pilotDefault=75, pilotTips={}, label="Durango SRT 392", prefix="durango_", startup=1.8, bands=bands(825,2175,3975,6075), level=.96,
        exhausts={}},
    [modelKey("pmp700")] = {pilotDefault=58, pilotTips={}, label="300 SRT8 6.4", prefix="hemi300_", startup=1.8, bands=bands(750,1800,3975,5550), level=.96,
        exhausts={[0x779E60EF]="sport", [0x21A8361C]="sport"}},
    [modelKey("paragon")] = {pilotDefault=160, pilotTips={}, label="Continental GT W12", prefix="w12_", startup=1.8, bands=bands(700,1950,3900,5650), level=.96,
        exhausts={[0x7EC20ACA]="sport", [0x881E1B3E]="sport", [0x07919A27]="street"}},
    [modelKey("cavalcade3")] = {pilotDefault=76, pilotTips={}, label="Escalade ESV", prefix="esv_", startup=1.8, bands=bands(750,2100,3975,5550), level=.96,
        exhausts={[0xF30CD728]="sport", [0x3068D0FF]="sport", [0x2E29CEC1]="street"}},
    [modelKey("caracara4x4")] = {pilotDefault=74, pilotTips={}, label="F150 Raptor 3.5", prefix="raptor_", startup=1.8, bands=bands(800,2500,4100,5600), level=.96,
        exhausts={[0xDEF7BA65]="sport", [0xB51766A5]="sport", [0x24E74617]="street", [0x466887FD]="street", [0x875109D1]="street"}},
    [modelKey("infernus2")] = {pilotDefault=52, pilotTips={}, label="Diablo SV", prefix="diablo_", startup=1.8, bands=bands(1000,2400,4400,6900), level=.96,
        exhausts={[0xE3527878]="sport", [0x118152F1]="sport", [0x5E9EEE0F]="street"}},
    [modelKey("cheetah2")] = {pilotDefault=33, pilotTips={[0x0A88A01B]=33,[0x0BFF9FA1]=33}, label="F512 M", prefix="f512m_", startup=2.0, bands=bands(950,2400,4200,6500), level=.96,
        exhausts={[0x0A88A01B]="sport", [0x63B45061]="sport", [0x0BFF9FA1]="street"}},
    [modelKey("emerus")] = {pilotDefault=38, pilotTips={}, label="McLaren Senna", prefix="senna_", startup=1.8, bands=bands(900,2550,4800,7575), level=.96,
        exhausts={[0x2D8AA6DA]="sport", [0xDB918529]="sport", [0x32F73513]="street"}},
    [modelKey("italirsx")] = {pilotDefault=18, pilotTips={[0x428AF46A]=18,[0x3E5C6F51]=18}, label="SF90 Stradale", prefix="sf90_", startup=1.8, bands=bands(900,2475,4500,6600), level=.96,
        exhausts={[0x428AF46A]="sport", [0x21673437]="sport", [0x3E5C6F51]="street"}},
    [modelKey("coquette")] = {pilotDefault=36, pilotTips={}, label="C7 Stingray", prefix="c7_", startup=1.8, bands=bands(750,2175,4350,6150), level=.96,
        exhausts={[0x306FE740]="sport", [0x87AA94B0]="sport", [0x974133DD]="street"}},
    [modelKey("dominator7")] = {pilotDefault=60, pilotTips={}, label="SVT Cobra R 5.4", prefix="cobrar_", startup=1.8, bands=bands(900,2325,4275,6150), level=.96,
        exhausts={[0x8F978932]="sport", [0xD91B1B50]="sport", [0x7E0A028F]="sport", [0xD73D34F4]="sport", [0xCC6F1F58]="street"}},
    [modelKey("schafter3")] = {pilotDefault=46, pilotTips={}, label="M5 E60 V10", prefix="w212_", startup=1.8, bands=bands(900,2325,4200,6150), level=.96,
        exhausts={[0xCB0F8735]="sport", [0xCD2907C4]="sport", [0xAFFE4D73]="street"}},
    [modelKey("dubsta")] = {pilotDefault=28, pilotTips={[0xC0B88D8C]=28,[0xE7A2655B]=28}, label="G63 AMG", prefix="g63_", startup=1.8, bands=bands(900,2475,4125,6000), level=.96,
        exhausts={[0xC0B88D8C]="sport", [0x4DD6A586]="sport", [0xE7A2655B]="street"}},
    [modelKey("astron")] = {pilotDefault=62, pilotTips={}, label="Macan Turbo 2.9", prefix="macan_", startup=1.8, bands=bands(800,2300,4100,6500), level=.96,
        exhausts={[0xD4FFFC15]="sport", [0x43CBD763]="sport", [0x5619FBFF]="street"}},
    [modelKey("sultan")] = {pilotDefault=56, pilotTips={}, label="IS300 2JZ GE", prefix="is300_", startup=1.8, bands=bands(700,2600,4200,6300), level=.96,
        exhausts={[0xF849CE16]="sport", [0x450F1938]="sport", [0x50973278]="street"}},
    [modelKey("sentinelclassic2")] = {pilotDefault=32, pilotTips={[0xA6D500E0]=32,[0xE6EB834C]=32}, label="M3 E30 S14", prefix="e30_", startup=1.8, bands=bands(900,2400,4050,6450), level=.96,
        exhausts={[0xA6D500E0]="sport", [0xB1471B64]="sport", [0xE6EB834C]="street"}},
    [modelKey("futo")] = {pilotDefault=50, pilotTips={}, label="AE86 4A-GE", prefix="ae86_", startup=1.8, bands=bands(900,2850,3900,7350), level=.96,
        exhausts={[0xCA817DD4]="sport", [0x89A5741D]="sport", [0xFFF1EEF1]="street"}},
    [modelKey("tailgater2")] = {pilotDefault=19, pilotTips={[0x19674A2B]=19,[0xC0169B37]=19}, label="RS3", prefix="rs3_", startup=1.8, bands=bands(840,2280,4320,6480), level=.96,
        exhausts={[0x19674A2B]="sport", [0x01320FB1]="sport", [0xC0169B37]="street"}},
    [modelKey("drafter")] = {pilotDefault=51, pilotTips={}, label="RS5 B9", prefix="rs5_", startup=1.6, bands=bands(800,2100,4300,6600), level=.96,
        exhausts={[0xE119469D]="sport", [0x21CF4808]="sport", [0x9FC8C311]="street"}},
    [modelKey("vstr")] = {pilotDefault=25, pilotTips={[0x585F8F4A]=25,[0xA043E9F6]=25}, label="CTS-V", prefix="ctsv_", startup=1.8, bands=bands(750,2175,4425,6150), level=.96,
        exhausts={[0x585F8F4A]="sport", [0xD2F45072]="sport", [0xA043E9F6]="street"}},
    [modelKey("jugular")] = {pilotDefault=41, pilotTips={}, label="XE SV Project 8", prefix="project8_", startup=1.8, bands=bands(900,1875,4200,6450), level=.96,
        exhausts={[0xA5C11E66]="sport", [0x46F2524A]="sport", [0x5D677F34]="street"}},
    [modelKey("growler")] = {pilotDefault=12, pilotTips={}, label="718 GT4", prefix="cayman_", startup=1.8, bands=bands(900,2700,4350,6600), level=.96,
        exhausts={[0xB613C3D8]="sport", [0x34CEB1BC]="sport", [0x50E6F638]="street"}},
    [modelKey("carbonizzare")] = {pilotDefault=43, pilotTips={}, label="California 4.3", prefix="california_", startup=1.8, bands=bands(825,2100,4050,7500), level=.96,
        exhausts={[0x1366CCEC]="sport", [0xF107A16A]="sport", [0xE79D8E96]="street"}},
    [modelKey("elegy")] = {pilotDefault=11, pilotTips={}, label="Skyline GT-R R32 V-Spec II / KCMIR0 RB26", prefix="rb26_", fittedOnly=true, startup=1.8, bands=bands(950,2100,4700,7100), level=.96,
        exhausts={[0xBE21DA9C]="sport", [0xA2B823CD]="sport", [0x11B61978]="street"}},
    [modelKey("sugoi")] = {pilotDefault=24, pilotTips={[0x0A11ABB8]=24,[0x9B71CC4A]=24}, label="Civic Type R", prefix="fk8_", startup=1.6, bands=bands(900,2700,3900,6300), level=.96,
        exhausts={[0x0A11ABB8]="sport", [0xF9E68A3E]="sport", [0x9B71CC4A]="street"}},
    [modelKey("schafters")] = {pilotDefault=22, pilotTips={[0xA6B0504B]=22,[0x91F6A7EC]=22}, label="RV C63 temporary", prefix="e63_", startup=1.9, bands=bands(900,2550,3825,6300), level=.96,
        exhausts={[0xA6B0504B]="sport", [0xAC0E5D3B]="sport", [0x91F6A7EC]="street"}},
    [modelKey("reblagts")] = {pilotDefault=21, pilotTips={[0xE3014FE5]=21,[0x87AD9847]=21}, label="X5 M", prefix="x5m_", startup=2.0, bands=bands(750,2100,4425,6450), level=.96,
        exhausts={[0xE3014FE5]="sport", [0x2D6D65BC]="sport", [0x87AD9847]="street"}},
    [modelKey("banshee")] = {pilotDefault=26, pilotTips={[0x5D4A0421]=26,[0x2D0DAF2D]=26}, label="Viper", prefix="viper_", startup=1.8, bands=bands(780,1800,4200,6540), level=.96,
        exhausts={[0x5D4A0421]="sport", [0x9353FBB8]="sport", [0x2D0DAF2D]="street"}},
    [modelKey("vitello")] = {label="Aventador SV", prefix="aventador_", pilotDefault=10, pilotTips={[0xA8E77D6B]=10,[0x18AE793F]=10}, startup=2.2, bands=bands(1000,2300,4200,6850), level=.96,
        exhausts={[0xA8E77D6B]="sport", [0xCE0547AA]="sport", [0x18AE793F]="street"}},
    [modelKey("cypher")] = {pilotDefault=20, pilotTips={[0x8338A1AF]=20,[0xB47B81B0]=20}, label="M2", prefix="m2_", startup=2.0, bands=bands(900,2400,3900,6400), level=.96,
        exhausts={[0x8338A1AF]="sport", [0x376A0877]="sport", [0xB47B81B0]="street"}},
    [modelKey("vectre")] = {pilotDefault=55, pilotTips={}, label="RC F 5.0", prefix="rcf_", startup=1.6, bands=bands(750,2175,3975,6900), level=.96,
        exhausts={[0x20E6FB6D]="sport", [0x47C0491F]="sport", [0x6C66158A]="street"}},
    [modelKey("tempesta")] = {label="Huracan", prefix="huracan_", pilotDefault=9, pilotTips={[0x02B4739E]=9,[0x148AAC1E]=9}, startup=2.1, bands=bands(900,2400,3960,7860), level=.96,
        exhausts={[0x02B4739E]="sport", [0x064D0FA3]="sport", [0x148AAC1E]="street"}},
    [modelKey("toros")] = {pilotDefault=37, pilotTips={}, label="Urus", prefix="urus_", startup=2.2, bands=bands(900,1950,3825,6000), level=.96,
        exhausts={[0x01E6A3BF]="sport", [0x347C86D6]="sport", [0x66C2EB62]="street"}},
    [modelKey("buffalo6")] = {pilotDefault=45, pilotTips={}, label="RV Charger Hellcat", prefix="charger_", startup=1.8, bands=bands(825,1950,3900,5400), level=.96,
        exhausts={[0xBDBABCBD]="sport", [0xB7DCB88D]="street"}},
    [modelKey("comet7")] = {label="Carrera S", startup=1.9, prefix="carrera_", pilotDefault=12, pilotTips={[0xCD4DC89F]=12,[0x4B78B8B3]=12}, bands=bands(850,2300,4200,6600), level=.96,
        exhausts={[0xCD4DC89F]="sport", [0xF2618D5E]="sport", [0x4B78B8B3]="street"}},
    [modelKey("dominator9")] = {pilotDefault=15, pilotTips={[0x0E19A2D6]=15,[0x78C1A42B]=15}, label="Mustang GT", startup=1.8, prefix="gt_", bands=bands(870,2175,3900,6000), level=.96,
        exhausts={[0x66D9D9B5]="sport",[0x2B9E09E1]="sport",[0x78C1A42B]="street",[0xBB9829D7]="street"}},
    [modelKey("coquette4")] = {pilotDefault=35, pilotTips={}, label="C8", startup=2.0, prefix="c8_", bands=bands(810,1800,3600,5400), level=.96,
        exhausts={[0x36E47B47]="sport",[0x357E30D2]="street"}},
    [modelKey("fr36")] = {pilotDefault=17, pilotTips={[0x5B52408D]=17,[0xA88C59EC]=17}, label="FR36", startup=1.8, prefix="", bands=BANDS, exhausts=EXHAUST, level=1},
    [modelKey("gauntlet4")] = {label="Demon", startup=2.0, prefix="demon_", pilotDefault=13, pilotTips={[0xE6345A8E]=14,[0x24C64F26]=13}, bands=bands(750,2100,3900,5400), level=.96,
        exhausts={[0x82409184]="sport",[0xE6345A8E]="sport",[0x13A1ACA5]="sport",
            [0xFDCA80F7]="sport",[0x24C64F26]="street"}},
    [modelKey("vigero3")] = {pilotDefault=16, pilotTips={[0x445A0F31]=16,[0x60793F79]=16}, label="ZL1", startup=2.0, prefix="zl1_", camStage=3, camRPM=885, bands=bands(660,2100,3780,5700), level=.96,
        exhausts={[0x176E367A]="sport",[0x445A0F31]="sport",[0x214B411A]="sport",
            [0x37116CA6]="sport",[0x60793F79]="street"}},
}
local bindId, activeCar, activeSignature = nil, nil, nil
local candidateSignature, candidateSince = nil, 0
local currentCar, vehicle = nil, nil
-- Keep at most the last car actually driven. Never search the traffic pool.
local driverPed, outsideIdle = nil, false
local now, scanAt, partsAt, retryAt, lastGameTime, timerAt = 0, 0, 0, 0, nil, 0
local profile, failed = nil, 0
local cabinAt, doorOpen, seenGlass, glassGap = 0, false, false, false
local activeInside = nil
local function log(message)
    pcall(vise.log, "[EngineTone] " .. message)
end
local function read(name, sig, ...)
    local ok, a, b, c = pcall(native.call, name, sig, ...)
    if ok then return a, b, c end
    return nil
end
local function valid(h)
    return type(h) == "string" and native.handle_valid(h) == true
end
local input = vise.input
local audioClock = vise.time and vise.time.clock
-- The original binding stays live. At most one quiet,
-- unpitched engine transient can follow the player at a time.
-- Cache RPM gates on vehicle entry. Keep the four approved profiles unchanged.
local approved = {demon_=true,zl1_=true,gt_=true,c8_=true}
local floorRPM, ceilingRPM, liftRPM, shiftRPM, pickupRPM, accentPrefix
local function setupDelivery()
    local bands = vehicle.bands
    local idle, high = bands[1].rpm, bands[4].rpm
    accentPrefix = vehicle.prefix == "" and "fr36_" or vehicle.prefix
    local scale = approved[vehicle.prefix] and 1 or math.clamp(high / 5600, .45, 2.2)
    floorRPM = math.max(idle + 285,1600*scale)
    ceilingRPM = math.max(9000,high*1.48)
    liftRPM = math.max(idle+540,2750*scale)
    shiftRPM = math.max(liftRPM+300,3600*scale)
    pickupRPM = math.max(25,45*scale)
end
local edge, edgeEnd, edgeReady, lastMS = nil,0,0,0
local peak, peakAt, trough, loadAt, loadRPM = 0,0,0,nil,0
local troughAt=0
local slowUntil, strikes, worst, plays = 0,0,0,0
local warmIndex = {["mercflat_"]=0,["deuce_"]=1,["comet6_"]=2,["windsor_"]=3,["h1diesel_"]=4,["baja_"]=5,["regal_"]=6,["estate_"]=7,["stratus_"]=8,["trades_"]=9,["maxi_"]=10,["cougar_"]=11,["medium67_"]=12,["sd67_"]=13,["crew_"]=14,["transit37_"]=15,["dune_"]=16,["baja289_"]=17,["southwind_"]=18,["sonic_"]=19,["jetta_"]=20,["caravan_"]=21,["skylark_"]=22,["imp80_"]=23,["cj8_"]=24,["cr59_"]=25,["s10_"]=26,["econoline_"]=27,["van60_"]=28,["transit_"]=29,["rnine_"]=30,["cam30_"]=31,["mk8_"]=32,["reatta_"]=33,["sts_"]=34,["ranchero_"]=35,["f250_"]=36,["ranger_"]=37,["eldo59_"]=38,["eldo77_"]=39,["ht41_"]=40,["malibu_"]=41,["express_"]=42,["crx_"]=43,["ram12_"]=44,["ta77_"]=45,["ta82_"]=46,["chevelle_"]=47,["elcam_"]=48,["cutlass_"]=49,["amc_"]=50,["riv_"]=51,["lincoln_"]=52,["k10_"]=53,["hilux_"]=54,["q45_"]=55,["e4_"]=56,["patrol_"]=57,["f100_"]=58,["pani_"]=59,["zx10_"]=60,["roadking_"]=61,["yz_"]=62,["raptor700_"]=63,["wr_"]=64,["cummins_"]=65,["powerstroke_"]=66,["exped_"]=67,["taur_"]=68,["expl_"]=69,["trac_"]=70,["cv98_"]=71,["nova_"]=72,["c10_"]=73,["ram95_"]=74,["c20_"]=75,["xlt_"]=76,["cv55_"]=77,["divo_"]=78,["dawn_"]=79,["gls_"]=80,["rrs_"]=81,["ss95_"]=82,["pony_"]=83,["c2_"]=84,["chall_"]=85,["j35_"]=86,["bronco_"]=87,["vic_"]=88,["magnum_"]=89,["rav_"]=90,["daytona_"]=91,["zero_"]=92,["p530_"]=93,["nav_"]=94,["sub_"]=95,["ltz_"]=96,["tundra_"]=97,["silver_"]=98,["ram_"]=99,["jk_"]=100,["rt_"]=101,["gst_"]=102,["aristo_"]=103,["s197_"]=104,["air911_"]=105,["cullinan_"]=106,["a7_"]=107,["m6_"]=108,["durango_"]=109,["hemi300_"]=110,["w12_"]=111,["esv_"]=112,["raptor_"]=113,["diablo_"]=114,["f512m_"]=115,["senna_"]=116,["sf90_"]=117,["c7_"]=118,["cobrar_"]=119,["w212_"]=120,["g63_"]=121,["macan_"]=122,["is300_"]=123,["e30_"]=124,["ae86_"]=125,["rs3_"]=126,["rs5_"]=127,["ctsv_"]=128,["project8_"]=129,["cayman_"]=130,["california_"]=131,["rb26_"]=132,["fk8_"]=133,["e63_"]=134,["x5m_"]=135,["viper_"]=136,["aventador_"]=137,["m2_"]=138,["rcf_"]=139,["huracan_"]=140,["urus_"]=141,["charger_"]=142,["carrera_"]=143,["gt_"]=144,["c8_"]=145,[""]=146,["demon_"]=147,["zl1_"]=148}
-- The EV bus follows road speed even when the host reports zero engine RPM.
local electric = {
    [modelKey("raiden")]=1,[modelKey("neon")]=2,[modelKey("vivanite")]=3,
    [modelKey("caddy")]=4,[modelKey("caddy2")]=5,[modelKey("mobilityscooter")]=6,
    [modelKey("eboost")]=7,[modelKey("erode")]=8,
}
local ev, moving = nil,false
-- Rebuilt vehicles use their confirmed bank at every stage, with explicit tip overrides.
-- Wait for the bank on a missing device. GTA continues playing in the meantime.
local rst={formats={[123]="T%d %d %d %d %d 123",[124]="T%d %d %d %d %d 124",[125]="T%d %d %d %d %d 125",[126]="T%d %d %d %d %d 126",[127]="T%d %d %d %d %d 127",[128]="T%d %d %d %d %d 128",[129]="T%d %d %d %d %d 129",[130]="T%d %d %d %d %d 130",[131]="T%d %d %d %d %d 131",[132]="T%d %d %d %d %d 132",[133]="T%d %d %d %d %d 133",[134]="T%d %d %d %d %d 134",[135]="T%d %d %d %d %d 135",[136]="T%d %d %d %d %d 136",[137]="T%d %d %d %d %d 137",[138]="T%d %d %d %d %d 138",[139]="T%d %d %d %d %d 139",[140]="T%d %d %d %d %d 140",[141]="T%d %d %d %d %d 141",[142]="T%d %d %d %d %d 142",[143]="T%d %d %d %d %d 143",[144]="T%d %d %d %d %d 144",[145]="T%d %d %d %d %d 145",[146]="T%d %d %d %d %d 146",[147]="T%d %d %d %d %d 147",[148]="T%d %d %d %d %d 148",[149]="T%d %d %d %d %d 149",[150]="T%d %d %d %d %d 150",[151]="T%d %d %d %d %d 151",[152]="T%d %d %d %d %d 152",[153]="T%d %d %d %d %d 153",[154]="T%d %d %d %d %d 154",[155]="T%d %d %d %d %d 155",[156]="T%d %d %d %d %d 156",[157]="T%d %d %d %d %d 157",[158]="T%d %d %d %d %d 158",[159]="T%d %d %d %d %d 159",[160]="T%d %d %d %d %d 160",[109]="T%d %d %d %d %d 109",[110]="T%d %d %d %d %d 110",[111]="T%d %d %d %d %d 111",[112]="T%d %d %d %d %d 112",[113]="T%d %d %d %d %d 113",[114]="T%d %d %d %d %d 114",[115]="T%d %d %d %d %d 115",[116]="T%d %d %d %d %d 116",[117]="T%d %d %d %d %d 117",[118]="T%d %d %d %d %d 118",[119]="T%d %d %d %d %d 119",[120]="T%d %d %d %d %d 120",[121]="T%d %d %d %d %d 121",[122]="T%d %d %d %d %d 122",[95]="T%d %d %d %d %d 95",[96]="T%d %d %d %d %d 96",[97]="T%d %d %d %d %d 97",[98]="T%d %d %d %d %d 98",[99]="T%d %d %d %d %d 99",[100]="T%d %d %d %d %d 100",[101]="T%d %d %d %d %d 101",[102]="T%d %d %d %d %d 102",[103]="T%d %d %d %d %d 103",[104]="T%d %d %d %d %d 104",[105]="T%d %d %d %d %d 105",[106]="T%d %d %d %d %d 106",[107]="T%d %d %d %d %d 107",[108]="T%d %d %d %d %d 108",[85]="T%d %d %d %d %d 85",[86]="T%d %d %d %d %d 86",[87]="T%d %d %d %d %d 87",[88]="T%d %d %d %d %d 88",[89]="T%d %d %d %d %d 89",[90]="T%d %d %d %d %d 90",[91]="T%d %d %d %d %d 91",[92]="T%d %d %d %d %d 92",[93]="T%d %d %d %d %d 93",[94]="T%d %d %d %d %d 94",[75]="T%d %d %d %d %d 75",[76]="T%d %d %d %d %d 76",[77]="T%d %d %d %d %d 77",[78]="T%d %d %d %d %d 78",[79]="T%d %d %d %d %d 79",[80]="T%d %d %d %d %d 80",[81]="T%d %d %d %d %d 81",[82]="T%d %d %d %d %d 82",[83]="T%d %d %d %d %d 83",[84]="T%d %d %d %d %d 84",[65]="T%d %d %d %d %d 65",[66]="T%d %d %d %d %d 66",[67]="T%d %d %d %d %d 67",[68]="T%d %d %d %d %d 68",[69]="T%d %d %d %d %d 69",[70]="T%d %d %d %d %d 70",[71]="T%d %d %d %d %d 71",[72]="T%d %d %d %d %d 72",[73]="T%d %d %d %d %d 73",[74]="T%d %d %d %d %d 74",[55]="T%d %d %d %d %d 55",[56]="T%d %d %d %d %d 56",[57]="T%d %d %d %d %d 57",[58]="T%d %d %d %d %d 58",[59]="T%d %d %d %d %d 59",[60]="T%d %d %d %d %d 60",[61]="T%d %d %d %d %d 61",[62]="T%d %d %d %d %d 62",[63]="T%d %d %d %d %d 63",[64]="T%d %d %d %d %d 64",[46]="T%d %d %d %d %d 46",[47]="T%d %d %d %d %d 47",[48]="T%d %d %d %d %d 48",[49]="T%d %d %d %d %d 49",[50]="T%d %d %d %d %d 50",[51]="T%d %d %d %d %d 51",[52]="T%d %d %d %d %d 52",[53]="T%d %d %d %d %d 53",[54]="T%d %d %d %d %d 54",[45]="T%d %d %d %d %d 45",[35]="T%d %d %d %d %d 35",[36]="T%d %d %d %d %d 36",[37]="T%d %d %d %d %d 37",[38]="T%d %d %d %d %d 38",[39]="T%d %d %d %d %d 39",[40]="T%d %d %d %d %d 40",[41]="T%d %d %d %d %d 41",[42]="T%d %d %d %d %d 42",[43]="T%d %d %d %d %d 43",[44]="T%d %d %d %d %d 44",[25]="T%d %d %d %d %d 25",[26]="T%d %d %d %d %d 26",[27]="T%d %d %d %d %d 27",[28]="T%d %d %d %d %d 28",[29]="T%d %d %d %d %d 29",[30]="T%d %d %d %d %d 30",[31]="T%d %d %d %d %d 31",[32]="T%d %d %d %d %d 32",[33]="T%d %d %d %d %d 33",[34]="T%d %d %d %d %d 34",[15]="T%d %d %d %d %d 15",[16]="T%d %d %d %d %d 16",[17]="T%d %d %d %d %d 17",[18]="T%d %d %d %d %d 18",[19]="T%d %d %d %d %d 19",[20]="T%d %d %d %d %d 20",[21]="T%d %d %d %d %d 21",[22]="T%d %d %d %d %d 22",[23]="T%d %d %d %d %d 23",[24]="T%d %d %d %d %d 24"},
    [15]="dominator9 NH Mustang V8 active, 12 pull / 11 coast",
    [16]="vigero3 Muscle_4 active, 11 pull / 9 coast",
    [17]="fr36 VQ35DE active, 15 pull / 10 coast",
    [18]="italirsx F154F active, 13 pull / 14 coast",
    [19]="tailgater2 EA855 active, 14 pull / 17 coast",
    [20]="cypher S55 active, 14 pull / 17 coast",
    [21]="reblagts S63 active, 14 pull / 15 coast",
    [22]="Schafter S temporary RV C63 active, 12 pull / 16 coast",
    [23]="zion2 NH S85 active, 13 pull / 6 coast",
    [25]="vstr ctsv active, 9 pull / 10 coast",
    [26]="banshee viper active, 13 pull / 12 coast",
    [27]="toros urus active, 8 pull / 13 coast",
    [28]="dubsta g63 active, 12 pull / 10 coast",
    [29]="yosemite1500 silver active, 15 pull / 14 coast",
    [30]="schafter3 w212 active, 13 pull / 15 coast",
    [31]="penumbraff gst active, 13 pull / 13 coast",
    [32]="sentinelclassic2 e30 active, 9 pull / 7 coast",
    [33]="cheetah2 f512m active, 12 pull / 11 coast",
    [35]="coquette4 c8 active, 14 pull / 13 coast",
    [36]="coquette c7 active, 12 pull / 14 coast",
    [37]="toros urus active, 9 pull / 9 coast",
    [38]="emerus senna active, 17 pull / 17 coast",
    [39]="zorrusso zero active, 16 pull / 17 coast",
    [40]="blista2 crx active, 14 pull / 15 coast",
    [41]="jugular project8 active, 8 pull / 10 coast",
    [42]="granger3600lx ltz active, 11 pull / 9 coast",
    [43]="carbonizzare california active, 15 pull / 15 coast",
    [44]="bison1800 ram active, 12 pull / 12 coast",
    [34]="stanierg2 vic active, 6 pull / 6 coast",
    [24]="sugoi K20 active, 11 pull / 9 coast",
    huracan_=9,aventador_=10,rb26_=11,carrera_=12,demon_=13,ready=0,probe=0,
    [9]="Tempesta RST active, 16 pull / 17 coast",
    [10]="Vitello SVJ 63 active, 15 pull / 15 coast / 15 part",
    [11]="Elegy KCMIR0 RB26 active, 26 pull / 26 coast per view",
    [12]="992 GT3 RS flat-six bank active, 15 pull / 13 coast",
    [46]="schafter3 e60 active, 15 pull / 6 coast",
    [47]="animus rs7 active, 9 pull / 11 coast",
    [48]="buffalo srt8 active, 12 pull / 12 coast",
    [49]="lasso mx5 active, 14 pull / 14 coast",
    [50]="futo levin active, 16 pull / 16 coast",
    [51]="drafter b9 active, 14 pull / 15 coast",
    [52]="infernus2 sv57 active, 16 pull / 16 coast",
    [53]="cometretro 930 active, 14 pull / 15 coast",
    [54]="thrax chiron active, 6 pull / 5 coast",
    [55]="vectre rcf active, 7 pull / 8 coast",
    [56]="sultan is300 active, 13 pull / 14 coast",
    [57]="feroci gs300 active, 13 pull / 14 coast",
    [58]="pmp700 srt300 active, 11 pull / 13 coast",
    [59]="dominator s197 active, 6 pull / 7 coast",
    [60]="dominator7 cobrar active, 6 pull / 7 coast",
    [61]="chavosxs accord20 active, 7 pull / 4 coast",
    [62]="astron macan active, 14 pull / 15 coast",
    [63]="impaler5 lt1ss active, 11 pull / 10 coast",
    [64]="baller8 p530 active, 13 pull / 15 coast",
    [65]="lowline taur active, 14 pull / 14 coast",
    [66]="reclaimer ranger active, 7 pull / 4 coast",
    [67]="xls gls active, 11 pull / 13 coast",
    [68]="montagne expl active, 12 pull / 13 coast",
    [69]="baller2 rrs active, 10 pull / 8 coast",
    [70]="granger sub active, 8 pull / 8 coast",
    [71]="yosemite1500 silver active, 8 pull / 8 coast",
    [72]="contender tundra active, 8 pull / 8 coast",
    [73]="landstalker2 nav active, 13 pull / 14 coast",
    [74]="caracara4x4 raptor active, 14 pull / 15 coast",
    [75]="gresleyxt durango active, 9 pull / 9 coast",
    [76]="cavalcade3 esv active, 13 pull / 12 coast",
    [77]="allander rav active, 13 pull / 13 coast",
    [78]="riata bronco active, 14 pull / 15 coast",
    [79]="mesa jk active, 13 pull / 13 coast",
    [80]="montagnepu trac active, 8 pull / 7 coast",
    [81]="montagnexl xlt active, 12 pull / 11 coast",
    [82]="asterope2 cam30 active, 13 pull / 13 coast",
    [83]="primo sts active, 9 pull / 9 coast",
    [84]="arcturus mk8 active, 12 pull / 13 coast",
    [85]="tulip2 malibu active, 6 pull / 7 coast",
    [86]="phoenix ta77 active, 7 pull / 8 coast",
    [87]="ruiner ta82 active, 10 pull / 10 coast",
    [88]="tulip chevelle active, 7 pull / 8 coast",
    [89]="picador elcam active, 11 pull / 10 coast",
    [90]="stallion cutlass active, 13 pull / 12 coast",
    [91]="deviant amc active, 8 pull / 7 coast",
    [92]="vamos nova active, 7 pull / 8 coast",
    [93]="coquette2 c2 active, 8 pull / 7 coast",
    [94]="yosemite c10 active, 8 pull / 7 coast",
    [95]="ganado ranchero active, 8 pull / 7 coast",
    [96]="reclaimerclassic f250 active, 6 pull / 7 coast",
    [97]="devanity eldo59 active, 10 pull / 10 coast",
    [98]="manana eldo77 active, 6 pull / 7 coast",
    [99]="emperor ht41 active, 10 pull / 9 coast",
    [100]="buccaneer riv active, 7 pull / 8 coast",
    [101]="chino lincoln active, 10 pull / 9 coast",
    [102]="rancher k10 active, 7 pull / 8 coast",
    [103]="slamvan f100 active, 11 pull / 11 coast",
    [104]="bison900 ram95 active, 11 pull / 10 coast",
    [105]="bobcatxl c20 active, 10 pull / 9 coast",
    [106]="stanier55 cv55 active, 10 pull / 10 coast",
    [107]="dorado magnum active, 10 pull / 10 coast",
    [108]="mambagt daytona active, 9 pull / 9 coast",
    [109]="riataclassic windsor active, 8 pull / 7 coast",
    [110]="parkland estate active, 10 pull / 10 coast",
    [111]="youga2 trades active, 9 pull / 8 coast",
    [112]="yougaxl maxi active, 10 pull / 10 coast",
    [113]="transgressor cougar active, 11 pull / 10 coast",
    [114]="dominatorbuggy baja289 active, 7 pull / 8 coast",
    [115]="moocher southwind active, 9 pull / 9 coast",
    [116]="impaler6 imp80 active, 10 pull / 9 coast",
    [117]="rumpo econoline active, 11 pull / 10 coast",
    [118]="speedo van60 active, 13 pull / 12 coast",
    [119]="burrito express active, 11 pull / 10 coast",
    [120]="stanier cv98 active, 7 pull / 8 coast",
    [121]="dominatorclassic pony active, 11 pull / 10 coast",
    [122]="gauntlet5 chall active, 7 pull / 8 coast",
    [123]="hermes mercflat active, 4 pull / 5 coast",
    [124]="hustler deuce active, 4 pull / 5 coast",
    [125]="sungrazer comet6 active, 6 pull / 8 coast",
    [126]="patriot3 h1diesel active, 4 pull / 4 coast",
    [127]="bfinjection4 baja active, 5 pull / 6 coast",
    [128]="willard regal active, 13 pull / 13 coast",
    [129]="bogan stratus active, 12 pull / 12 coast",
    [130]="guardiantx2 medium67 active, 4 pull / 4 coast",
    [131]="sandking_4dr sd67 active, 4 pull / 4 coast",
    [132]="kamacho crew active, 14 pull / 15 coast",
    [133]="shuttle transit37 active, 11 pull / 12 coast",
    [134]="bandito dune active, 5 pull / 6 coast",
    [135]="akane sonic active, 7 pull / 4 coast",
    [136]="greta jetta active, 7 pull / 4 coast",
    [137]="minivan caravan active, 13 pull / 12 coast",
    [138]="grouse skylark active, 9 pull / 9 coast",
    [139]="crawler cj8 active, 7 pull / 8 coast",
    [140]="bison cr59 active, 4 pull / 4 coast",
    [141]="walton s10 active, 10 pull / 11 coast",
    [142]="shifter transit active, 13 pull / 14 coast",
    [143]="fcr rnine active, 4 pull / 4 coast",
    [144]="bison4 ram12 active, 4 pull / 4 coast",
    [145]="rebel hilux active, 7 pull / 4 coast",
    [146]="intruder q45 active, 11 pull / 10 coast",
    [147]="penumbra e4 active, 13 pull / 13 coast",
    [148]="hellion patrol active, 6 pull / 8 coast",
    [149]="alvinov1 pani active, 4 pull / 4 coast",
    [150]="carbonrs zx10 active, 4 pull / 4 coast",
    [151]="sovereign107 roadking active, 4 pull / 4 coast",
    [152]="sanchez yz active, 4 pull / 4 coast",
    [153]="blazer4 raptor700 active, 4 pull / 4 coast",
    [154]="manchez wr active, 4 pull / 4 coast",
    [155]="bison3800 cummins active, 4 pull / 4 coast",
    [156]="sandkingxt powerstroke active, 4 pull / 4 coast",
    [157]="aleutian exped active, 12 pull / 13 coast",
    [158]="windsor2 dawn active, 11 pull / 12 coast",
    [159]="jubilee cullinan active, 9 pull / 10 coast",
    [160]="paragon w12 active, 12 pull / 13 coast",
    [45]="Charger RV SOUND active, 11 pull / 12 coast",
    [14]="Gauntlet Hellfire Demon Sash FH6 active, 8 pull / 7 coast",
    [13]="Gauntlet Hellfire Demon RST active, 11 pull / 14 coast"}
local raceLive,raceUntil,raceProbe,raceNext = false,-1,0,0
local raceLevel,raceCabin,racePan = 0,0,0
if vise.events and vise.events.on and audioClock then
    vise.events.on("enginetone.rst4",function(ok)
        if ok==true then rst.ready=9 raceUntil=audioClock()+.65 end
    end)
    vise.events.on("enginetone.rstpair",function(id)
        if type(id)=="number" and id>=10 and id<=160 and rst[id] then rst.ready=id raceUntil=audioClock()+.65 end
    end)
end
local function motion(msg)
    if vise.events and vise.events.emit then
        pcall(vise.events.emit,"enginetone.motion",msg)
    end
end
local ROOM_REFLECTIONS=true
local room={car=nil,at=0,last=0,hit=buffer.create(32),point=buffer.create(32),normal=buffer.create(32),entity=buffer.create(32)}
function room.reset(car,route)
    room.car,room.route,room.at,room.last=car,route,0,0
    room.pending,room.phase,room.candidate,room.unknown=nil,0,nil,nil
    room.retry,room.axis,room.first,room.method,room.failures=0,0,true,"sweep",0
    motion("Q0")
end
function room.sample(tier,why)
    -- Confirm both entry and exit, including a genuinely clear roof after a tunnel.
    if tier==nil then
        room.unknown=room.unknown or now
        room.candidate=nil
        if now-room.unknown<.7 then return end
        tier=0
    else
        room.unknown=nil
        if tier~=room.last and tier~=room.candidate then
            room.candidate=tier
            return
        end
    end
    room.candidate=nil
    local changed=room.last~=tier
    if changed then
        room.last=tier
        motion(tier==0 and "Q0" or "Q"..room.route..":"..tier)
    end
    if changed or room.first or (why=="unavailable" and now>=(room.diag or 0)) then
        room.first=false
        room.diag=now+30
        log("room reflections route="..room.route.." tier="..tier.." area="..why.." method="..room.method)
    end
end
function room.result(hit,reason)
    local phase=room.phase
    room.phase=0
    if hit~=nil then room.failures=0 end
    if hit==nil then
        room.failures+=1
        if room.failures==1 or now>=(room.badLog or 0) then
            log("room probe "..room.method.." failed="..tostring(reason).." phase="..phase)
            room.badLog=now+30
        end
        room.method=room.method=="sweep" and "line" or "sweep"
        room.at=math.max(room.at,now+.17)
        if room.failures>=2 then
            room.retry=now+3
            room.sample(room.exterior and 0 or nil,"unavailable")
        end
    elseif phase==0 then
        if hit then
            room.sample(2,"roof")
            if room.last==2 then room.at=now+.25 end
        elseif room.last==2 or room.candidate==2 then
            room.sample(0,"open roof")
        else
            room.phase=1
        end
    elseif phase==1 and hit then
        room.phase=2
    else
        local pair=phase==2 and hit
        room.sample(pair and 1 or 0,pair and "facing walls" or "open")
        -- Try the perpendicular axis on the next miss. Keep a successful axis.
        if not pair and room.last==0 then room.axis=1-room.axis end
    end
end
-- Collect on the next game tick, independent of the 100 ms vehicle scan.
function room.collect()
    buffer.fill(room.hit,0,0)
    local state=read("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",
        room.pending,room.hit,room.point,room.normal,room.entity,false)
    if state==1 and now<room.deadline then return end
    room.pending=nil
    room.at=math.max(now,room.nextCast)
    if state==2 and now<=room.deadline then
        room.result(buffer.readu8(room.hit,0)~=0)
    else
        room.result(nil,now>room.deadline and "timeout" or "status="..tostring(state))
    end
end
local function updateRoom(car,route)
    if not ROOM_REFLECTIONS then return end
    if room.car~=car or room.route~=route then room.reset(car,route) end
    if now<room.at then return end
    if room.pending then return end
    room.at=now+.25
    if room.phase==0 then
        local id=read("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",car)
        if type(id)=="number" and id>0 then room.sample(2,"interior") return end
    end
    local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
    if type(x)~="number" or type(y)~="number" or type(z)~="number"
        or not (math.abs(x)<50000 and math.abs(y)<50000 and math.abs(z)<5000) or (x==0 and y==0) then
        room.phase=0
        room.sample(nil,"position unavailable")
        return
    end
    local dx,dy,dz=0,0,12
    if room.phase==0 then
        local outside=read("INTERIOR::IS_COLLISION_MARKED_OUTSIDE","v3->b",x,y,z)
        if outside==false then room.sample(2,"covered") return end
        room.exterior=outside==true
        if now<room.retry then room.sample(room.exterior and 0 or nil,"unavailable") return end
    else
        dz=0
        if room.phase==1 then
            local yaw=read("ENTITY::GET_ENTITY_HEADING","h->f32",car)
            if type(yaw)~="number" or not (math.abs(yaw)<10000) then yaw=0 end
            local angle=yaw+room.axis*math.pi*.5
            room.dx,room.dy=10*math.cos(angle),10*math.sin(angle)
            room.x,room.y,room.z,room.stamp=x,y,z,now
            dx,dy=room.dx,room.dy
        else
            if now-room.stamp>.42 or (x-room.x)^2+(y-room.y)^2+(z-room.z)^2>25 then
                room.phase=0
                room.sample(0,"moving clear")
                return
            end
            dx,dy=-room.dx,-room.dy
        end
    end
    -- Static world only. At most one asynchronous query and six starts per second.
    local probe
    if room.method=="sweep" then
        probe=read("SHAPETEST::START_SHAPE_TEST_SWEPT_SPHERE","v3,v3,f32,i32,h,i32->i32",
            x,y,z+.7,x+dx,y+dy,z+.7+dz,.075,1,car,7)
    else
        probe=read("SHAPETEST::START_SHAPE_TEST_LOS_PROBE","v3,v3,i32,h,i32->i32",
            x,y,z+.7,x+dx,y+dy,z+.7+dz,1,car,7)
    end
    if type(probe)~="number" or probe<=0 then room.result(nil,"start="..tostring(probe)) return end
    room.pending,room.deadline,room.at,room.nextCast=probe,now+.38,now+.025,now+.17
end
-- No player pad query. Zero from the vehicle is a real release.
local drive={slot=buffer.create(16),gas="0x00000000EA0151DC",brake="0x000000000E83633C",primary={}} -- vise-validate: ignore (vehicle gas and brake input IDs passed as u64 data, not native calls)
function drive.axis(car,key)
    buffer.writef32(drive.slot,0,-1)
    if read("VEHICLE::_TRY_GET_VEHICLE_CONTROL_INPUT_VALUE","h,u64,buf->b",car,key,drive.slot)==true then
        local v=buffer.readf32(drive.slot,0)
        if v>=0 and v<=1.001 then return math.min(1,v) end
    end
end
function drive.sample(s,car,rpm,speed,empty)
    if s.car~=car then s.car,s.at,s.load=car,nil,0 end
    if s.at==now then return s.load end
    local gas=empty and 0 or drive.axis(car,drive.gas)
    if not speed and gas==nil then speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",car) end
    local dt=s.at and now-s.at or 0
    if gas~=nil then s.load=gas
    elseif dt>0 and dt<.35 and s.v and speed and speed>=0 and speed<=300 then
        local acc=(speed-s.v)/dt
        local rise=(rpm-s.rpm)/dt
        local target=math.clamp(math.max(.16*acc,.00014*rise),0,1)
        if speed>4 and acc>=-.18 and rise>-180 then target=math.max(.13,target) end
        if speed>3 and acc<.08 and rpm>s.rpm*1.15 then target=0 end
        if speed<1 and rpm>1700 and rise>=-160 then target=math.max(target,math.min(.75,(rpm-1200)/4800)) end
        s.load+=(target-s.load)*math.min(1,dt*10)
    else s.load=0 end
    s.at,s.rpm,s.v,s.estimated=now,rpm,speed,gas==nil
    return s.load
end

local waves={
["a7_sport_in"]=100,
["a7_sport_out"]=101,
["a7_stock_in"]=102,
["a7_stock_out"]=103,
["a7_street_in"]=104,
["a7_street_out"]=105,
["ae86_sport_in"]=106,
["ae86_sport_out"]=107,
["ae86_stock_in"]=108,
["ae86_stock_out"]=109,
["ae86_street_in"]=110,
["ae86_street_out"]=111,
["air911_sport_in"]=112,
["air911_sport_out"]=113,
["air911_stock_in"]=114,
["air911_stock_out"]=115,
["air911_street_in"]=116,
["air911_street_out"]=117,
["amc_sport_in"]=118,
["amc_sport_out"]=119,
["amc_stock_in"]=120,
["amc_stock_out"]=121,
["amc_street_in"]=122,
["amc_street_out"]=123,
["aristo_sport_in"]=124,
["aristo_sport_out"]=125,
["aristo_stock_in"]=126,
["aristo_stock_out"]=127,
["aristo_street_in"]=128,
["aristo_street_out"]=129,
["baja289_sport_in"]=130,
["baja289_sport_out"]=131,
["baja289_stock_in"]=132,
["baja289_stock_out"]=133,
["baja289_street_in"]=134,
["baja289_street_out"]=135,
["baja_stock_in"]=136,
["baja_stock_out"]=137,
["bronco_sport_in"]=138,
["bronco_sport_out"]=139,
["bronco_stock_in"]=140,
["bronco_stock_out"]=141,
["bronco_street_in"]=142,
["bronco_street_out"]=143,
["c10_sport_in"]=144,
["c10_sport_out"]=145,
["c10_stock_in"]=146,
["c10_stock_out"]=147,
["c10_street_in"]=148,
["c10_street_out"]=149,
["c20_sport_in"]=150,
["c20_sport_out"]=151,
["c20_stock_in"]=152,
["c20_stock_out"]=153,
["c20_street_in"]=154,
["c20_street_out"]=155,
["c2_sport_in"]=156,
["c2_sport_out"]=157,
["c2_stock_in"]=158,
["c2_stock_out"]=159,
["c2_street_in"]=160,
["c2_street_out"]=161,
["cam30_sport_in"]=162,
["cam30_sport_out"]=163,
["cam30_stock_in"]=164,
["cam30_stock_out"]=165,
["cam30_street_in"]=166,
["cam30_street_out"]=167,
["caravan_stock_in"]=168,
["caravan_stock_out"]=169,
["cayman_sport_in"]=170,
["cayman_sport_out"]=171,
["cayman_stock_in"]=172,
["cayman_stock_out"]=173,
["cayman_street_in"]=174,
["cayman_street_out"]=175,
["chall_sport_in"]=176,
["chall_sport_out"]=177,
["chall_stock_in"]=178,
["chall_stock_out"]=179,
["chall_street_in"]=180,
["chall_street_out"]=181,
["chevelle_sport_in"]=182,
["chevelle_sport_out"]=183,
["chevelle_stock_in"]=184,
["chevelle_stock_out"]=185,
["chevelle_street_in"]=186,
["chevelle_street_out"]=187,
["cj8_sport_in"]=188,
["cj8_sport_out"]=189,
["cj8_stock_in"]=190,
["cj8_stock_out"]=191,
["cj8_street_in"]=192,
["cj8_street_out"]=193,
["cobrar_sport_in"]=194,
["cobrar_sport_out"]=195,
["cobrar_stock_in"]=196,
["cobrar_stock_out"]=197,
["cobrar_street_in"]=198,
["cobrar_street_out"]=199,
["comet6_sport_in"]=200,
["comet6_sport_out"]=201,
["comet6_stock_in"]=202,
["comet6_stock_out"]=203,
["comet6_street_in"]=204,
["comet6_street_out"]=205,
["cougar_sport_in"]=206,
["cougar_sport_out"]=207,
["cougar_stock_in"]=208,
["cougar_stock_out"]=209,
["cougar_street_in"]=210,
["cougar_street_out"]=211,
["cr59_sport_in"]=212,
["cr59_sport_out"]=213,
["cr59_stock_in"]=214,
["cr59_stock_out"]=215,
["cr59_street_in"]=216,
["cr59_street_out"]=217,
["crew_sport_in"]=218,
["crew_sport_out"]=219,
["crew_stock_in"]=220,
["crew_stock_out"]=221,
["crew_street_in"]=222,
["crew_street_out"]=223,
["cullinan_sport_in"]=224,
["cullinan_sport_out"]=225,
["cullinan_stock_in"]=226,
["cullinan_stock_out"]=227,
["cullinan_street_in"]=228,
["cullinan_street_out"]=229,
["cummins_sport_in"]=230,
["cummins_sport_out"]=231,
["cummins_stock_in"]=232,
["cummins_stock_out"]=233,
["cummins_street_in"]=234,
["cummins_street_out"]=235,
["cutlass_sport_in"]=236,
["cutlass_sport_out"]=237,
["cutlass_stock_in"]=238,
["cutlass_stock_out"]=239,
["cutlass_street_in"]=240,
["cutlass_street_out"]=241,
["cv55_sport_in"]=242,
["cv55_sport_out"]=243,
["cv55_stock_in"]=244,
["cv55_stock_out"]=245,
["cv55_street_in"]=246,
["cv55_street_out"]=247,
["cv98_sport_in"]=248,
["cv98_sport_out"]=249,
["cv98_stock_in"]=250,
["cv98_stock_out"]=251,
["dawn_sport_in"]=252,
["dawn_sport_out"]=253,
["dawn_stock_in"]=254,
["dawn_stock_out"]=255,
["dawn_street_in"]=256,
["dawn_street_out"]=257,
["daytona_sport_in"]=258,
["daytona_sport_out"]=259,
["daytona_stock_in"]=260,
["daytona_stock_out"]=261,
["daytona_street_in"]=262,
["daytona_street_out"]=263,
["deuce_sport_in"]=264,
["deuce_sport_out"]=265,
["deuce_stock_in"]=266,
["deuce_stock_out"]=267,
["deuce_street_in"]=268,
["deuce_street_out"]=269,
["diablo_sport_in"]=270,
["diablo_sport_out"]=271,
["diablo_stock_in"]=272,
["diablo_stock_out"]=273,
["diablo_street_in"]=274,
["diablo_street_out"]=275,
["divo_sport_in"]=276,
["divo_sport_out"]=277,
["divo_stock_in"]=278,
["divo_stock_out"]=279,
["dune_stock_in"]=280,
["dune_stock_out"]=281,
["durango_sport_in"]=282,
["durango_sport_out"]=283,
["durango_stock_in"]=284,
["durango_stock_out"]=285,
["e4_sport_in"]=286,
["e4_sport_out"]=287,
["e4_stock_in"]=288,
["e4_stock_out"]=289,
["e4_street_in"]=290,
["e4_street_out"]=291,
["econoline_stock_in"]=292,
["econoline_stock_out"]=293,
["elcam_sport_in"]=294,
["elcam_sport_out"]=295,
["elcam_stock_in"]=296,
["elcam_stock_out"]=297,
["elcam_street_in"]=298,
["elcam_street_out"]=299,
["eldo59_sport_in"]=300,
["eldo59_sport_out"]=301,
["eldo59_stock_in"]=302,
["eldo59_stock_out"]=303,
["eldo59_street_in"]=304,
["eldo59_street_out"]=305,
["eldo77_sport_in"]=306,
["eldo77_sport_out"]=307,
["eldo77_stock_in"]=308,
["eldo77_stock_out"]=309,
["eldo77_street_in"]=310,
["eldo77_street_out"]=311,
["estate_sport_in"]=312,
["estate_sport_out"]=313,
["estate_stock_in"]=314,
["estate_stock_out"]=315,
["estate_street_in"]=316,
["estate_street_out"]=317,
["esv_sport_in"]=318,
["esv_sport_out"]=319,
["esv_stock_in"]=320,
["esv_stock_out"]=321,
["esv_street_in"]=322,
["esv_street_out"]=323,
["exped_sport_in"]=324,
["exped_sport_out"]=325,
["exped_stock_in"]=326,
["exped_stock_out"]=327,
["expl_sport_in"]=328,
["expl_sport_out"]=329,
["expl_stock_in"]=330,
["expl_stock_out"]=331,
["expl_street_in"]=332,
["expl_street_out"]=333,
["express_stock_in"]=334,
["express_stock_out"]=335,
["f100_sport_in"]=336,
["f100_sport_out"]=337,
["f100_stock_in"]=338,
["f100_stock_out"]=339,
["f100_street_in"]=340,
["f100_street_out"]=341,
["f250_sport_in"]=342,
["f250_sport_out"]=343,
["f250_stock_in"]=344,
["f250_stock_out"]=345,
["f250_street_in"]=346,
["f250_street_out"]=347,
["gls_sport_in"]=348,
["gls_sport_out"]=349,
["gls_stock_in"]=350,
["gls_stock_out"]=351,
["gls_street_in"]=352,
["gls_street_out"]=353,
["h1diesel_stock_in"]=354,
["h1diesel_stock_out"]=355,
["hemi300_sport_in"]=356,
["hemi300_sport_out"]=357,
["hemi300_stock_in"]=358,
["hemi300_stock_out"]=359,
["hilux_sport_in"]=360,
["hilux_sport_out"]=361,
["hilux_stock_in"]=362,
["hilux_stock_out"]=363,
["hilux_street_in"]=364,
["hilux_street_out"]=365,
["ht41_sport_in"]=366,
["ht41_sport_out"]=367,
["ht41_stock_in"]=368,
["ht41_stock_out"]=369,
["ht41_street_in"]=370,
["ht41_street_out"]=371,
["imp80_sport_in"]=372,
["imp80_sport_out"]=373,
["imp80_stock_in"]=374,
["imp80_stock_out"]=375,
["imp80_street_in"]=376,
["imp80_street_out"]=377,
["is300_sport_in"]=378,
["is300_sport_out"]=379,
["is300_stock_in"]=380,
["is300_stock_out"]=381,
["is300_street_in"]=382,
["is300_street_out"]=383,
["j35_sport_in"]=384,
["j35_sport_out"]=385,
["j35_stock_in"]=386,
["j35_stock_out"]=387,
["j35_street_in"]=388,
["j35_street_out"]=389,
["jetta_sport_in"]=390,
["jetta_sport_out"]=391,
["jetta_stock_in"]=392,
["jetta_stock_out"]=393,
["jetta_street_in"]=394,
["jetta_street_out"]=395,
["jk_sport_in"]=396,
["jk_sport_out"]=397,
["jk_stock_in"]=398,
["jk_stock_out"]=399,
["jk_street_in"]=400,
["jk_street_out"]=401,
["k10_sport_in"]=402,
["k10_sport_out"]=403,
["k10_stock_in"]=404,
["k10_stock_out"]=405,
["k10_street_in"]=406,
["k10_street_out"]=407,
["lincoln_sport_in"]=408,
["lincoln_sport_out"]=409,
["lincoln_stock_in"]=410,
["lincoln_stock_out"]=411,
["lincoln_street_in"]=412,
["lincoln_street_out"]=413,
["macan_sport_in"]=414,
["macan_sport_out"]=415,
["macan_stock_in"]=416,
["macan_stock_out"]=417,
["macan_street_in"]=418,
["macan_street_out"]=419,
["magnum_sport_in"]=420,
["magnum_sport_out"]=421,
["magnum_stock_in"]=422,
["magnum_stock_out"]=423,
["magnum_street_in"]=424,
["magnum_street_out"]=425,
["malibu_sport_in"]=426,
["malibu_sport_out"]=427,
["malibu_stock_in"]=428,
["malibu_stock_out"]=429,
["malibu_street_in"]=430,
["malibu_street_out"]=431,
["maxi_stock_in"]=432,
["maxi_stock_out"]=433,
["medium67_stock_in"]=434,
["medium67_stock_out"]=435,
["mercflat_sport_in"]=436,
["mercflat_sport_out"]=437,
["mercflat_stock_in"]=438,
["mercflat_stock_out"]=439,
["mercflat_street_in"]=440,
["mercflat_street_out"]=441,
["mk8_sport_in"]=442,
["mk8_sport_out"]=443,
["mk8_stock_in"]=444,
["mk8_stock_out"]=445,
["mk8_street_in"]=446,
["mk8_street_out"]=447,
["nav_sport_in"]=448,
["nav_sport_out"]=449,
["nav_stock_in"]=450,
["nav_stock_out"]=451,
["nav_street_in"]=452,
["nav_street_out"]=453,
["nova_sport_in"]=454,
["nova_sport_out"]=455,
["nova_stock_in"]=456,
["nova_stock_out"]=457,
["nova_street_in"]=458,
["nova_street_out"]=459,
["p530_sport_in"]=460,
["p530_sport_out"]=461,
["p530_stock_in"]=462,
["p530_stock_out"]=463,
["p530_street_in"]=464,
["p530_street_out"]=465,
["pani_sport_in"]=466,
["pani_sport_out"]=467,
["pani_stock_in"]=468,
["pani_stock_out"]=469,
["pani_street_in"]=470,
["pani_street_out"]=471,
["patrol_sport_in"]=472,
["patrol_sport_out"]=473,
["patrol_stock_in"]=474,
["patrol_stock_out"]=475,
["patrol_street_in"]=476,
["patrol_street_out"]=477,
["pony_sport_in"]=478,
["pony_sport_out"]=479,
["pony_stock_in"]=480,
["pony_stock_out"]=481,
["pony_street_in"]=482,
["pony_street_out"]=483,
["powerstroke_sport_in"]=484,
["powerstroke_sport_out"]=485,
["powerstroke_stock_in"]=486,
["powerstroke_stock_out"]=487,
["powerstroke_street_in"]=488,
["powerstroke_street_out"]=489,
["q45_sport_in"]=490,
["q45_sport_out"]=491,
["q45_stock_in"]=492,
["q45_stock_out"]=493,
["q45_street_in"]=494,
["q45_street_out"]=495,
["ram12_stock_in"]=496,
["ram12_stock_out"]=497,
["ram95_sport_in"]=498,
["ram95_sport_out"]=499,
["ram95_stock_in"]=500,
["ram95_stock_out"]=501,
["ram95_street_in"]=502,
["ram95_street_out"]=503,
["ranchero_sport_in"]=504,
["ranchero_sport_out"]=505,
["ranchero_stock_in"]=506,
["ranchero_stock_out"]=507,
["ranchero_street_in"]=508,
["ranchero_street_out"]=509,
["ranger_sport_in"]=510,
["ranger_sport_out"]=511,
["ranger_stock_in"]=512,
["ranger_stock_out"]=513,
["ranger_street_in"]=514,
["ranger_street_out"]=515,
["raptor700_sport_in"]=516,
["raptor700_sport_out"]=517,
["raptor700_stock_in"]=518,
["raptor700_stock_out"]=519,
["raptor700_street_in"]=520,
["raptor700_street_out"]=521,
["raptor_sport_in"]=522,
["raptor_sport_out"]=523,
["raptor_stock_in"]=524,
["raptor_stock_out"]=525,
["raptor_street_in"]=526,
["raptor_street_out"]=527,
["rav_sport_in"]=528,
["rav_sport_out"]=529,
["rav_stock_in"]=530,
["rav_stock_out"]=531,
["rav_street_in"]=532,
["rav_street_out"]=533,
["rcf_sport_in"]=534,
["rcf_sport_out"]=535,
["rcf_stock_in"]=536,
["rcf_stock_out"]=537,
["rcf_street_in"]=538,
["rcf_street_out"]=539,
["reatta_sport_in"]=540,
["reatta_sport_out"]=541,
["reatta_stock_in"]=542,
["reatta_stock_out"]=543,
["reatta_street_in"]=544,
["reatta_street_out"]=545,
["regal_sport_in"]=546,
["regal_sport_out"]=547,
["regal_stock_in"]=548,
["regal_stock_out"]=549,
["regal_street_in"]=550,
["regal_street_out"]=551,
["riv_sport_in"]=552,
["riv_sport_out"]=553,
["riv_stock_in"]=554,
["riv_stock_out"]=555,
["riv_street_in"]=556,
["riv_street_out"]=557,
["rnine_sport_in"]=558,
["rnine_sport_out"]=559,
["rnine_stock_in"]=560,
["rnine_stock_out"]=561,
["rnine_street_in"]=562,
["rnine_street_out"]=563,
["roadking_sport_in"]=564,
["roadking_sport_out"]=565,
["roadking_stock_in"]=566,
["roadking_stock_out"]=567,
["roadking_street_in"]=568,
["roadking_street_out"]=569,
["rrs_sport_in"]=570,
["rrs_sport_out"]=571,
["rrs_stock_in"]=572,
["rrs_stock_out"]=573,
["rrs_street_in"]=574,
["rrs_street_out"]=575,
["rs5_sport_in"]=576,
["rs5_sport_out"]=577,
["rs5_stock_in"]=578,
["rs5_stock_out"]=579,
["rs5_street_in"]=580,
["rs5_street_out"]=581,
["rt_sport_in"]=582,
["rt_sport_out"]=583,
["rt_stock_in"]=584,
["rt_stock_out"]=585,
["rt_street_in"]=586,
["rt_street_out"]=587,
["s10_sport_in"]=588,
["s10_sport_out"]=589,
["s10_stock_in"]=590,
["s10_stock_out"]=591,
["s10_street_in"]=592,
["s10_street_out"]=593,
["s197_sport_in"]=594,
["s197_sport_out"]=595,
["s197_stock_in"]=596,
["s197_stock_out"]=597,
["s197_street_in"]=598,
["s197_street_out"]=599,
["sd67_sport_in"]=600,
["sd67_sport_out"]=601,
["sd67_stock_in"]=602,
["sd67_stock_out"]=603,
["sd67_street_in"]=604,
["sd67_street_out"]=605,
["silver_sport_in"]=606,
["silver_sport_out"]=607,
["silver_stock_in"]=608,
["silver_stock_out"]=609,
["silver_street_in"]=610,
["silver_street_out"]=611,
["skylark_sport_in"]=612,
["skylark_sport_out"]=613,
["skylark_stock_in"]=614,
["skylark_stock_out"]=615,
["skylark_street_in"]=616,
["skylark_street_out"]=617,
["sonic_sport_in"]=618,
["sonic_sport_out"]=619,
["sonic_stock_in"]=620,
["sonic_stock_out"]=621,
["sonic_street_in"]=622,
["sonic_street_out"]=623,
["southwind_stock_in"]=624,
["southwind_stock_out"]=625,
["ss95_sport_in"]=626,
["ss95_sport_out"]=627,
["ss95_stock_in"]=628,
["ss95_stock_out"]=629,
["ss95_street_in"]=630,
["ss95_street_out"]=631,
["stratus_sport_in"]=632,
["stratus_sport_out"]=633,
["stratus_stock_in"]=634,
["stratus_stock_out"]=635,
["stratus_street_in"]=636,
["stratus_street_out"]=637,
["sts_sport_in"]=638,
["sts_sport_out"]=639,
["sts_stock_in"]=640,
["sts_stock_out"]=641,
["sts_street_in"]=642,
["sts_street_out"]=643,
["sub_sport_in"]=644,
["sub_sport_out"]=645,
["sub_stock_in"]=646,
["sub_stock_out"]=647,
["sub_street_in"]=648,
["sub_street_out"]=649,
["ta77_sport_in"]=650,
["ta77_sport_out"]=651,
["ta77_stock_in"]=652,
["ta77_stock_out"]=653,
["ta77_street_in"]=654,
["ta77_street_out"]=655,
["ta82_sport_in"]=656,
["ta82_sport_out"]=657,
["ta82_stock_in"]=658,
["ta82_stock_out"]=659,
["ta82_street_in"]=660,
["ta82_street_out"]=661,
["taur_sport_in"]=662,
["taur_sport_out"]=663,
["taur_stock_in"]=664,
["taur_stock_out"]=665,
["taur_street_in"]=666,
["taur_street_out"]=667,
["trac_sport_in"]=668,
["trac_sport_out"]=669,
["trac_stock_in"]=670,
["trac_stock_out"]=671,
["trac_street_in"]=672,
["trac_street_out"]=673,
["trades_stock_in"]=674,
["trades_stock_out"]=675,
["transit37_stock_in"]=676,
["transit37_stock_out"]=677,
["transit_stock_in"]=678,
["transit_stock_out"]=679,
["tundra_sport_in"]=680,
["tundra_sport_out"]=681,
["tundra_stock_in"]=682,
["tundra_stock_out"]=683,
["tundra_street_in"]=684,
["tundra_street_out"]=685,
["van60_stock_in"]=686,
["van60_stock_out"]=687,
["w12_sport_in"]=688,
["w12_sport_out"]=689,
["w12_stock_in"]=690,
["w12_stock_out"]=691,
["w12_street_in"]=692,
["w12_street_out"]=693,
["w212_sport_in"]=694,
["w212_sport_out"]=695,
["w212_stock_in"]=696,
["w212_stock_out"]=697,
["w212_street_in"]=698,
["w212_street_out"]=699,
["windsor_sport_in"]=700,
["windsor_sport_out"]=701,
["windsor_stock_in"]=702,
["windsor_stock_out"]=703,
["windsor_street_in"]=704,
["windsor_street_out"]=705,
["wr_sport_in"]=706,
["wr_sport_out"]=707,
["wr_stock_in"]=708,
["wr_stock_out"]=709,
["wr_street_in"]=710,
["wr_street_out"]=711,
["xlt_sport_in"]=712,
["xlt_sport_out"]=713,
["xlt_stock_in"]=714,
["xlt_stock_out"]=715,
["xlt_street_in"]=716,
["xlt_street_out"]=717,
["yz_sport_in"]=718,
["yz_sport_out"]=719,
["yz_stock_in"]=720,
["yz_stock_out"]=721,
["yz_street_in"]=722,
["yz_street_out"]=723,
["zx10_sport_in"]=724,
["zx10_sport_out"]=725,
["zx10_stock_in"]=726,
["zx10_stock_out"]=727,
["zx10_street_in"]=728,
["zx10_street_out"]=729,
}
function drive.wave(v,p,cabin)
    local cam=v.camStage and p.stage>=v.camStage
    return waves[v.prefix..p.exhaust..(cabin and "_in" or "_out")..(cam and "_cam" or "")]
end
-- Restrain the middle of the pull on ordinary trims. Preserve the recorded
-- idle, coast and full-pedal timbre. Never change measured RPM or event input.
function drive.roadMix(gas,level,soft)
    local strength=soft*gas
    return gas-strength*(1-gas), level*(1-strength*.60)
end
local function raceUpdate(rpm)
    if type(rpm)~="number" or rpm~=rpm or rpm<150 or rpm>12000 then
        motion("S")
        raceUntil=-1
        return
    end
    local gas=drive.sample(drive.primary,currentCar,rpm,nil,drive.empty)
    local measured=gas
    local level=raceLevel
    if profile and profile.softness and raceLive==profile.pilot then
        gas,level=drive.roadMix(gas,level,profile.softness)
        level=math.floor(level+.5)
    end
    if drive.character==2 then gas+=.28*gas*(1-gas) end
    local fmt=rst.formats[raceLive] or raceLive==14 and "T%d %d %d %d %d 14" or raceLive==13 and "T%d %d %d %d %d 13" or raceLive==12 and "T%d %d %d %d %d 12" or raceLive==10 and "T%d %d %d %d %d 10" or raceLive==11 and "T%d %d %d %d %d 11" or "T%d %d %d %d %d"
    motion(string.format(fmt,math.floor(rpm+.5),math.floor(math.clamp(gas,0,1)*100+.5),level,raceCabin,racePan))
    raceNext=now+.028
    return measured
end
local function stopMotor()
    if moving then motion("S") moving=false end
end
local function motor(car)
    local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",car)
    if type(speed)~="number" or speed~=speed or speed<=.12 or speed>160 then stopMotor() return end
    if ev<=3 and read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==false then stopMotor() return end
    local gas=drive.sample(drive.primary,car,speed*50,speed,false)
    local brake=drive.axis(car,drive.brake) or 0
    local cabin=ev<=3 and read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b")==true
    motion(string.format("E%d %d %d %d %d",ev,math.floor(speed*50+.5),
        math.floor(math.clamp(gas,0,1)*100+.5),math.floor(math.clamp(brake,0,1)*100+.5),cabin and 1 or 0))
    moving=true
end

-- Resolve bones once per vehicle/part. Average their world positions,
-- so camera rotation, suspension travel and asymmetric tips are respected.
local function atBones(car,ids,x,y,z)
    if not ids or not ids[1] or type(x)~="number" or type(y)~="number" or type(z)~="number" then return x,y,z end
    local a,b,c,n=0,0,0,0
    for i=1,math.min(4,#ids) do
        local u,v,w=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",car,ids[i])
        if type(u)=="number" and type(v)=="number" and type(w)=="number"
            and (u~=0 or v~=0 or w~=0) and (u-x)^2+(v-y)^2+(w-z)^2<100 then
            a+=u b+=v c+=w n+=1
        end
    end
    if n>0 then return a/n,b/n,c/n end
    return x,y,z
end

local function acousticPoint(car,info,motor)
    local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
    local key=motor and "engineAnchor" or "pipeAnchors"
    if not info[key] then
        local found={}
        for _,hash in (motor and {0x1324C9DA,0x79625EC4} or {0x80116E55,0xA3779B7D,0xB5A13FD0,0xFEE4D256,0x111776BB}) do
            local idx=read("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME","h,u32->i32",car,hash)
            if type(idx)=="number" and idx>0 and not table.find(found,idx) then
                table.insert(found,idx)
                if motor then break end
            end
        end
        info[key]=found
    end
    return atBones(car,info[key],x,y,z)
end
local function resetDelivery()
    if edge then pcall(audio.stop,edge) end
    edge, loadAt, peak, lastMS = nil,nil,0,0
end
local function delivery(car, rpm, ms, info, sig)
    if (info.pilot and info.pilot>=35) or (info.pilot==12 and vehicle and vehicle.prefix=="cayman_") or info.pilot==11 or info.pilot==22 then return end -- Keep donor-only running routes free of earlier synthetic accents.
    if edge and now >= edgeEnd then edge = nil end
    if type(ms) ~= "number" or ms <= lastMS or ms-lastMS > 250 then resetDelivery() end
    if type(ms) ~= "number" then return end
    lastMS = ms
    if edge and audio.move then
        local x,y,z=acousticPoint(car,info,false)
        if type(x)=="number" then pcall(audio.move,edge,x,y,z) end
    end
    if now < slowUntil or rpm < floorRPM or rpm > ceilingRPM then loadAt,peak=nil,0 return end
    local gas = drive.sample(drive.primary,car,rpm,nil,drive.empty)
    if type(gas) ~= "number" then loadAt,peak=nil,0 return end
    local kind
    if gas >= .46 then
        if not loadAt then loadAt,loadRPM=ms,rpm end
        if peak == 0 or rpm >= peak or ms-peakAt > 740 then
            peak,peakAt,trough,troughAt=rpm,ms,rpm,ms
        elseif rpm < trough then
            trough,troughAt=rpm,ms
        elseif rpm >= trough+pickupRPM then
            if peak>=shiftRPM and trough>=peak*.45 and trough<=peak*.88 and ms-loadAt>=220
                and ms-troughAt<=300 and rpm<peak*.96 then kind="catch" end
            peak,peakAt,trough,troughAt=rpm,ms,rpm,ms
        end
        loadRPM=rpm
    elseif gas>.15 and loadAt and ms-peakAt<=250 then
        peak=0
    else
        if gas<=.15 and loadAt and ms-loadAt>=240 and ms-peakAt<=480
            and loadRPM>=liftRPM and rpm<=loadRPM+pickupRPM and rpm>=loadRPM*.76 then kind="lift" end
        loadAt,peak=nil,0
    end
    if not kind or edge or now<edgeReady then return end
    local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",car)
    if type(speed)~="number" or speed<9 or read("PAD::IS_CONTROL_PRESSED","i32,u32->b",0,0x65D24C98)~=false then return end
    local x,y,z=acousticPoint(car,info,false)
    if type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
    local open=sig==info.doorKey
    local view=activeInside and not open and "in" or "out"
    local gain=info.gain*(open and .84 or sig==info.glassKey and .82 or activeInside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    local path="EngineToneAudio/"..accentPrefix..view.."_"..kind..".wav"
    local began=audioClock()
    if info.pilot then path="EngineToneAudio/five_"..(info.pilot==14 and "demonb_" or accentPrefix)..view.."_"..kind..".wav" end
    local ok,id=pcall(audio.play_at,path,x,y,z,{volume=CONFIG.suiteGain*gain*(kind=="lift" and .56 or .46),near=CONFIG.near,far=CONFIG.far})
    local cost=(audioClock()-began)*1000
    if ok and type(id)=="number" then
        edge,edgeEnd,edgeReady=id,now+(kind=="lift" and .44 or .22),now+(kind=="lift" and .66 or .38)
        plays+=1
        if plays<=3 or cost>worst+.5 then
            log(string.format("%s %s at %.0f rpm, play %.3f ms",vehicle.label,kind,rpm,cost))
        end
        worst=math.max(cost,worst)
    end
    if not edge or cost>3 then
        strikes=math.min(4,strikes+1)
        local delay=math.min(60,5*2^(strikes-1))
        slowUntil=now+delay
        log(string.format("%s %s cooling down %.0f s, %.3f ms",vehicle.label,kind,delay,cost))
    elseif strikes>0 then
        strikes=0
        log("Delivery accents recovered")
    end
end
-- Keep ownership until the host acknowledges removal. No second engine
-- bind while a stop is outstanding, even across pause or vehicle changes.
local pendingStop,stopAttempts,stopAt,stopWarn=nil,0,0,false
local function releaseLoop(id)
    local ok,removed=pcall(audio.engine_unbind,id)
    if ok and removed~=false then
        pendingStop,stopAttempts,stopAt=nil,0,0
        return
    end
    pendingStop=id
    stopAttempts+=1
    stopAt=(audioClock and audioClock() or now)+(stopAttempts<3 and .08 or 2)
    if stopAttempts==1 or stopAttempts==3 then stopWarn=true end
end
local function unbind()
    resetDelivery()
    if raceLive then
        motion("S")
        room.car,room.pending=nil,nil
        raceLive,raceUntil,raceProbe=false,-1,0
    end
    if drive.legacy then motion("L0") drive.legacy=nil end
    if bindId ~= nil then releaseLoop(bindId) end
    bindId, activeCar, activeSignature, activeInside = nil, nil, nil, nil
end
-- Startup is profile-specific. Only arm on a confirmed engine-off sample.
-- Keep its single short voice separate from recurring RPM and camera binds.
local armed, startVoice, startEnd, startLock = false, nil, 0, 0
local function cancelStart()
    if startVoice then pcall(audio.stop, startVoice) end
    armed, startVoice = false, nil
end
-- A recent run on the same handle is a proxy, not an engine temperature reading.
local recentPilot = {car=nil, since=0, last=0}
local function playStart(car, info, inside, sig)
    if (info.pilot and info.pilot>=35) or (info.pilot==12 and vehicle and vehicle.prefix=="cayman_") or info.pilot==11 or info.pilot==22 then return end -- Keep donor-only running routes free of earlier synthetic accents.
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", car)
    if type(speed) ~= "number" or speed < 0 or speed > 1.5 then return end
    local x,y,z = acousticPoint(car,info,true)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return end
    local open = sig == info.doorKey
    local view = inside and not open and "in" or "out"
    local gain = info.gain * (open and .84 or sig == info.glassKey and .82 or inside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    if info.pilot and info.pilot==recentPilot.route and recentPilot.car==car
        and now-recentPilot.last<120 and recentPilot.last-recentPilot.since>=25 then
        gain *= .80
        log(vehicle.label.." recent restart, reduced startup gain")
    end
    local path = "EngineToneAudio/" .. vehicle.prefix .. info.exhaust .. "_" .. view .. "_start.wav"
    local began = audioClock and audioClock()
    if info.pilot then path="EngineToneAudio/five_"..(info.pilot==14 and "demonb_" or vehicle.prefix=="" and "fr36_" or vehicle.prefix)..view.."_start.wav" end
    local ok,id = pcall(audio.play_at, path, x,y,z, {volume=CONFIG.suiteGain*gain, near=CONFIG.near, far=CONFIG.far})
    if ok and type(id) == "number" then
        startVoice, startEnd, startLock = id, now + vehicle.startup, now + vehicle.startup + .5
        local ms = began and (audioClock() - began) * 1000 or nil
        log("startup " .. vehicle.label .. " " .. view .. " " .. info.exhaust .. (ms and string.format(", play %.3f ms", ms) or ""))
    else
        log("startup playback unavailable")
    end
end
local function clear()
    stopMotor()
    ev=nil
    slowUntil,strikes=0,0
    cancelStart()
    startLock = 0
    unbind()
    edgeReady = 0
    driverPed, outsideIdle = nil, false
    drive.primary={} drive.empty=false
    currentCar, vehicle, profile = nil, nil, nil
    cabinAt, doorOpen, seenGlass, glassGap = 0, false, false, false
    candidateSignature = nil
    scanAt, partsAt, retryAt, failed = 0, 0, 0, 0
end
local function item(car, slot)
    local v = read("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)
    return type(v) == "number" and v or 0, type(v)=="number"
end
-- Exact spawn IDs only. Never infer a powertrain from class, pitch or handling slot.
-- Reuse the approved engine profile object, preserving pilot/door/start/parked routes.
drive.aliases={}
for spawn,base in {
    skyline_r32="elegy",cmc_skyline_r32_vspecii="elegy",bnr32="elegy",
    huracan_lp610="tempesta",aventador_svj="vitello",lamborghini_urus="toros",
    camry_xv30="asterope2",charger_hellcat="buffalo6",challenger_demon="gauntlet4",
    mustang_gt_2024="dominator9",audi_rs3_8y="tailgater2",civic_typer_fk8="sugoi",
} do
    local key=modelKey(spawn)
    if not models[key] and not electric[key] and models[modelKey(base)] then
        drive.aliases[key]=models[modelKey(base)]
    end
end
drive.match=true
drive.character=0
function drive.resolve(key)
    return models[key] or (drive.match and drive.aliases[key] or nil)
end
local function parts(car,other)
    local vehicle=other or vehicle
    local engine,engineKnown = item(car, 0x1324C9DA)
    local body = item(car, 0x80116E55)
    local performance = item(car, 0x3850B474)
    local induction = item(car, 0xDA2AA669)
    local intake = item(car, 0xBA5DEDEE)
    local tune = item(car, 0xFB1F80FF)
    local stage = ENGINE_STAGE[engine] or 0
    local exhaust = vehicle.exhausts[body] or "stock"
    -- Unknown functional exhaust, tune and intake IDs remain neutral.
    -- Spool owns turbo/supercharger tones. Avoid stepping on its layer.
    local gain = CONFIG.volume * CONFIG.stageGain[stage + 1] * CONFIG.exhaustGain[exhaust] * vehicle.level
    if vehicle.pilotTips and vehicle.pilotTips[body]==14 then gain *= CONFIG.exhaustGain.street/CONFIG.exhaustGain.sport end
    if induction == 0x03B0DBD7 then gain *= 0.92 end
    local tag = string.format("%08X/%08X/%08X/%08X/%08X/%08X", engine, body, performance, induction, intake, tune)
    if not other and profile and profile.tag == tag and profile.character==drive.character then return profile end
    if not vehicle.pilotDefault and not vehicle.fittedOnly and vehicle.prefix ~= "" and stage >= 3 and exhaust == "stock" then
        exhaust = "sport"
        gain *= CONFIG.exhaustGain.sport
    end
    if not other then log(string.format("%s parts %s | stage %d, tone %s",vehicle.label,tag,stage,exhaust)) end
    -- An intake, tune or tip change that leaves the same audio should not restart the loops.
    -- Cache only positive part matches. Preserve unknown installs and all higher upgrades.
    local soft=engineKnown and vehicle.streetSoftness
    if soft then
        if ENGINE_STAGE[engine]==1 then soft*=.55
        elseif engine~=0 then soft=nil end
        if soft and exhaust~="stock" then soft*=.55 end
    end
    -- Same bank, different part-throttle response. Preserve coast, idle, redline and measured throttle.
    if drive.character==1 then soft=math.max(.22,soft or 0) end
    local mix = string.format("%s/%d/%.6f",exhaust,stage,gain)
    return {exhaust = exhaust, gain = gain, tag = tag, stage = stage, character=drive.character, softness=soft,
        pilot = vehicle.pilotTips and (vehicle.pilotTips[body] or vehicle.pilotDefault),
        insideKey = mix .. "/inside", outsideKey = mix .. "/outside",
        doorKey = mix .. "/door", glassKey = mix .. "/glass"}
end
local function cabinKey(car, info)
    if vehicle.openAir then return info.insideKey end
    if now >= cabinAt then
        cabinAt = now + 0.25
        -- The supported models have two front doors. Use separate open and
        -- close thresholds so movement around a single angle cannot chatter.
        local left = read("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO","h,i32->f32",car,0)
        local right = read("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO","h,i32->f32",car,1)
        if type(left) == "number" and type(right) == "number" then
            local angle = math.max(left, right)
            if angle >= 0.28 and angle <= 1.01 then doorOpen = true
            elseif angle <= 0.08 then doorOpen = false end
        end
        -- A convertible or a model without glass can report false from entry.
        -- Only respond to a confirmed transition on this vehicle.
        local intact = read("VEHICLE::ARE_ALL_VEHICLE_WINDOWS_INTACT","h->b",car)
        if intact == true then seenGlass, glassGap = true, false
        elseif intact == false and seenGlass then glassGap = true end
    end
    if doorOpen then return info.doorKey end
    return glassGap and info.glassKey or info.insideKey
end
-- Legacy WAVs use the original band references and VISE throttle law.
-- Native VISE engine_bind only offers a player control ID for the entire voice.
function drive.classic(car,rpm,info,inside,sig,x,y,z,yaw)
    local open=sig==info.doorKey
    local key=drive.wave(vehicle,info,inside and not open)
    if not key then unbind() return end
    local dir,fade=0,1
    if not inside then
        if not (x and y and z) then unbind() return end
        local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        if not (a and b and c) then unbind() return end
        local d=math.sqrt((a-x)^2+(b-y)^2+(c-z)^2)
        fade=math.clamp((CONFIG.far-d)/(CONFIG.far-CONFIG.near),0,1)
        dir=math.clamp(((a-x)*math.cos(yaw or 0)+(b-y)*math.sin(yaw or 0))/math.max(1,d),-1,1)
    end
    local gain=info.gain*(open and .84 or sig==info.glassKey and .82 or inside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    local gas=drive.sample(drive.primary,car,rpm,nil,drive.empty)
    motion(string.format("L%d %d %d %d %d 0",key,math.floor(math.min(12000,rpm)+.5),math.floor(100*gas+.5),math.floor(1000*math.clamp(gain*fade,0,.72)+.5),math.floor(dir*72+.5)))
    if not drive.legacy then log("vehicle WAV "..vehicle.label) end
    drive.legacy,activeCar,activeInside,activeSignature=true,car,inside,sig
end
if not CONFIG.enabled or type(audio) ~= "table" or not vise.events or not vise.events.emit then
    log("disabled or VISE engine audio unavailable")
    return
end
-- VISE measures the script itself. Mixer and GPU time are outside this counter.
local reportAt = nil
local function reportCost()
    local snap = (vise :: any).perf.stats()
    for _, entry in snap.scripts do
        if type(entry) == "table" and string.find(tostring(entry.name), "EngineTone", 1, true) then
            local avg, peak = tonumber(entry.avg_ms), tonumber(entry.max_ms)
            if avg and peak then
                log(string.format("script cost %.4f ms average, %.3f ms worst", avg, peak))
                return
            end
        end
    end
end
local suiteIce,suiteStart,suiteEdge,suiteEv=true,true,true,true
local near={out=buffer.create(16),scan=0,next=0,at=0,stop=0,slot={},check=0}
function near.point(h,x,y,z)
    local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    if not (a and b and c) then return math.huge end
    return (a-x)^2+(b-y)^2+(c-z)^2,a-x,b-y
end
function near.range(h)
    local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    if not (a and b and c) then return math.huge end
    local dCam=(a-near.x)^2+(b-near.y)^2+(c-near.z)^2
    local dUse=dCam
    if near.px and near.py and near.pz then
        local dPlayer=(a-near.px)^2+(b-near.py)^2+(c-near.pz)^2
        if dPlayer>dUse then dUse=dPlayer end
    end
    return dUse,a-near.x,b-near.y,dCam
end
function near.cancel()
    near.rev=nil
    if near.live then
        motion("N0")
        if vise.events and vise.events.emit then pcall(vise.events.emit,"redline.boost","J0") end
        if vise.events and vise.events.emit then pcall(vise.events.emit,"redline.near","") end
    end
    near.live,near.car,near.best,near.list,near.stop=nil,nil,nil,nil,0
end
function near.set(h,kind)
    if near.car==h then return end
    near.cancel()
    if not h then return end
    near.car,near.kind,near.parts,near.next=h,kind,0,now
    near.ratio,near.lastGood,near.boost=nil,nil,nil
    near.live=true
    near.hex=#h==16 and (h:gsub(".",function(a)return string.format("%02X",string.byte(a))end)) or nil
    log("nearby "..(type(kind)=="table" and kind.label or "EV").." selected")
end
function near.open(ped)
    near.scan=now+.6
    if CONFIG.trafficVolume<=0 then return end
    buffer.fill(near.out,0,0)
    local ok=pcall(native.call,"PED::GET_PED_NEARBY_VEHICLES","h,buf->",ped,near.out)
    if not ok then return end
    local addr=buffer.readu32(near.out,0)+4294967296*buffer.readu32(near.out,4)
    if addr<65536 or addr>=140737488355328 then return end
    local success,list=pcall(vise.memory.read,addr,0x28+32*16)
    if not success or typeof(list)~="buffer" or buffer.len(list)<552 or buffer.readu32(list,16)~=16 then return end
    local scanR=CONFIG.trafficRadius
    near.list,near.index,near.count=list,0,math.min(32,buffer.readu32(list,8))
    near.best,near.dist=nil,scanR*scanR
end
function near.pick(ped,car)
    if CONFIG.trafficVolume<=0 then
        near.pending,near.list,near.best=nil,nil,nil return
    end
    local q=near.pending
    if q and (car~=q.own or not near.responses or not suiteIce or CONFIG.suiteGain<=0) then
        near.pending,near.list=nil,nil return
    end
    if not near.list and now>=near.scan then
        if q then
            if #q.choices>0 then return end
            q.x,q.y,q.z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
            if not (q.x and q.y and q.z) then near.pending=nil return end
        end
        near.open(ped)
    end
    if not near.list then return end
    for _=1,2 do
        if near.index>=near.count then
            near.list=nil
            if not q and near.best and near.best~=car then near.set(near.best,near.candidate) end
            return
        end
        local h=buffer.readstring(near.list,40+near.index*16,16)
        near.index+=1
        if h==car or h==currentCar or not valid(h) or read("ENTITY::DOES_ENTITY_EXIST","h->b",h)~=true then continue end
        local d
        if q then
            if q.rejected[h] then continue end
            d=near.point(h,q.x,q.y,q.z)
            if d>18*18 or (#q.choices>=4 and d>=q.choices[4].d) then continue end
        else
            d=near.range(h)
            if h==near.car then d*=.75 end
            if d>=near.dist then continue end
        end
        local key=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        local kind=type(key)=="string" and (drive.resolve(string.upper(key)) or electric[string.upper(key)])
        if not kind or (type(kind)=="number" and not suiteEv) or (type(kind)=="table" and not (suiteIce or near.fx)) then continue end
        if not valid(read(SEAT,"h,i32->h",h,-1)) or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",h)~=true then continue end
        if q then
            if type(kind)~="table" then continue end
            local pace=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
            if not (pace and pace>=0 and pace<=5.5) then continue end
            local list=q.choices
            local pos=#list+1
            while pos>1 and list[pos-1].d>d do pos-=1 end
            if #list>=4 then list[4]=nil end
            table.insert(list,pos,{h=h,d=d,k=kind,key=key})
            continue
        end
        near.best,near.dist,near.candidate=h,d,kind
    end
end
-- A single reply borrows the existing closest-car voice. Keep the actual
-- driving telemetry for induction and exhaust. Only the motor packet changes.
function near.replyRequest(msg)
    if not near.responses or not suiteIce or CONFIG.suiteGain<=0 or near.rev or now<(near.cool or 0)
        or type(msg)~="string" or (#msg~=34 and #msg~=35) or not near.ride or #near.ride~=16 then return end
    local effort=tonumber(msg:sub(33))
    if not effort or not (effort>=25 and effort<=100) then return end
    local id=near.ride:gsub(".",function(c)return string.format("%02X",string.byte(c))end)
    if id~=msg:sub(1,32) then return end
    if near.pending then return end
    near.pending={own=near.ride,at=now+.24,firstCheck=now+.24,expires=now+1.75,effort=effort*.01,choices={},rejected={},checked=0}
    near.list,near.best=nil,nil
    near.scan=math.min(near.scan,now+.06)
end
function near.respond(h,k,d,v,driver)
    local q=near.pending
    if not q or now<q.at then return end
    if now>q.expires or near.ride~=q.own or not near.responses or not suiteIce or CONFIG.suiteGain<=0 then
        near.pending=nil return
    end
    if type(k)~="table" or v>5.5 or d>24 or not valid(driver) or driver==near.ped or now<(q.retry or 0) then return end
    q.retry=now+.075
    local own=q.own
    if not valid(own) or read(SEAT,"h,i32->h",own,-1)~=near.ped
        or read("VISE::_IS_MISSION_ACTIVE","->b")~=false
        or read("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")~=false
        or read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",near.ped)~=0
        or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",own)~=true then near.pending=nil return end
    local pace=read("ENTITY::GET_ENTITY_SPEED","h->f32",own)
    if not pace or pace>2.5 then near.pending=nil return end
    local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",own,true)
    local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    if not (a and b and c and x and y and z) or math.abs(c-z)>2 or (x-a)^2+(y-b)^2>18^2 then return end
    if read("PED::IS_PED_HUMAN","h->b",driver)~=true or read("PED::IS_PED_A_PLAYER","h->b",driver)~=false
        or read("PED::_IS_PED_A_COP","h->b",driver)~=false or read("PLAYER::_GET_PARTNER_PED","->h")==driver
        or read("PED::IS_PED_DEAD_OR_DYING","h,b->b",driver,true)~=false
        or read("PED::IS_PED_FLEEING","h->b",driver)~=false
        or read("PED::IS_PED_IN_COMBAT","h,h->b",driver,near.ped)~=false
        or read("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",driver)~=false
        or read("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
        or read("ENTITY::_ENTITY_IS_IN_ANY_SCRIPTED_SCENE","h->b",driver)~=false
        or read("ENTITY::_ENTITY_IS_IN_ANY_SCRIPTED_SCENE","h->b",h)~=false
        or read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,own,false,true)~=true then return end
    near.pending=nil
    near.set(h,k)
    near.list,near.best=nil,nil
    near.next=now
    q.choices,q.rejected=nil,nil
    q.driver,q.start=driver,now
    q.span=.94+.34*q.effort
    q.top=math.min(k.bands[4].rpm*(.59+.27*q.effort),9000)
    near.rev,near.cool=q,now+6
    log(string.format("rev reply %s requested %.1fm target=%.0f",k.label,d,q.top))
end
-- One final validation per interval. Do not switch the single traffic voice on a failed match.
function near.tryReply()
    local q=near.pending
    if not q or now<q.at or now<(q.retry or 0) or #q.choices==0 then return end
    if near.list and now<q.firstCheck+.16 then return end
    local candidate=table.remove(q.choices,1)
    local h=candidate.h
    q.at=now+.075
    if q.rejected[h] then return end
    q.checked+=1
    q.rejected[h]=true
    if h==currentCar or h==near.ride or read("ENTITY::DOES_ENTITY_EXIST","h->b",h)~=true
        or read("ENTITY::IS_ENTITY_DEAD","h->b",h)~=false
        or read("ENTITY::GET_ENTITY_MODEL","h->u64",h)~=candidate.key
        or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",h)~=true then return end
    local v=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
    if not (v and v>=0 and v<=5.5) then return end
    local driver=read(SEAT,"h,i32->h",h,-1)
    local d=math.sqrt(near.point(h,near.x,near.y,near.z))
    q.at=now
    near.respond(h,candidate.k,d,v,driver)
    if near.pending then q.at=now+.075 end
end
function near.replyMix(rpm,gas,level,driver,v,d)
    local q=near.rev
    if not q then return rpm,gas,level end
    local t=(now-q.start)/q.span
    if t>=1 or not near.responses or driver~=q.driver or near.ride~=q.own or d>29 or v>9 or CONFIG.suiteGain<=0 then
        near.rev=nil return rpm,gas,level
    end
    local w=math.clamp(t<.37 and t/.37 or (1-t)/.63,0,1)
    w=w*w*(3-2*w)
    local pull=math.clamp(t<.12 and t/.12 or (.49-t)/.24,0,1)
    local output=math.max(rpm,rpm+(q.top-rpm)*w)
    if not q.peak and t>=.35 then
        q.peak=true log(string.format("rev reply route=%d rpm=%.0f gain=%.3f",near.id,output,math.min(.70,level*(1+1.1*w))))
    end
    return output,math.max(gas,pull*(.60+.32*q.effort)),math.min(.70,level*(1+1.1*w))
end
function near.tick()
    if CONFIG.trafficVolume<=0 then
        near.pending=nil near.cancel() return
    end
    if near.pending and now>near.pending.expires then
        log("rev reply skipped: no eligible nearby engine, finalists="..near.pending.checked)
        near.pending,near.list=nil,nil
    end
    if not vise.memory or not vise.memory.read or not (suiteIce or suiteEv or near.fx) then near.cancel() return end
    if now>=near.check then
        near.check=now+.064
        local tick=read(TIMER,"->i32")
        if tick and near.time~=tick then near.time,near.changed=tick,now end
        local flags=read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        near.ped=read("PLAYER::PLAYER_PED_ID","->h")
        if not valid(near.ped) or not flags or bit32.band(flags,3)~=0 or read(FADED,"->b")==true or not near.changed or now-near.changed>.18 then
            near.ped,near.pending=nil,nil near.cancel() return
        end
        near.ride=read("PED::GET_VEHICLE_PED_IS_USING","h,b->h",near.ped,false)
        near.x,near.y,near.z=read(CAM_POS,"->v3")
        if not (near.x and near.y and near.z) then near.ped,near.pending=nil,nil near.cancel() return end
        local anchor=valid(near.ride) and near.ride or near.ped
        near.px,near.py,near.pz=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",anchor,true)
        near.firstPerson=valid(near.ride) and read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b")==true or false
    end
    if not near.ped then return end
    if not near.rev then
        near.pick(near.ped,near.ride)
        if near.pending then near.tryReply() end
    end
    local h=near.car
    if not h then return end
    if h==currentCar or h==near.ride then near.cancel() return end
    if now<near.next then return end
    near.next=now+.062
    local k=near.kind
    local evMode=type(k)=="number"
    if (evMode and not suiteEv) or (not evMode and not (suiteIce or near.fx))
        or read("ENTITY::DOES_ENTITY_EXIST","h->b",h)~=true or read("ENTITY::IS_ENTITY_DEAD","h->b",h)==true
        or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",h)~=true then near.cancel() return end
    local key=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    if type(key)~="string" or (drive.resolve(string.upper(key)) or electric[string.upper(key)])~=k then near.cancel() return end
    local keepR=CONFIG.trafficKeepRadius
    local dSq,a,b,dCamSq=near.range(h)
    if not (dSq<keepR*keepR) then near.cancel() return end
    local d=math.sqrt(dSq)
    local dCam=math.sqrt(dCamSq)
    local _,_,yaw=read(CAM_ROT,"i32->v3",2)
    local side=math.clamp((a*math.cos(yaw or 0)+b*math.sin(yaw or 0))/math.max(1,dCam),-1,1)
    local v=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
    if not (v and v>=0 and v<160) then near.cancel() return end
    local driver=read(SEAT,"h,i32->h",h,-1)
    local empty=not valid(driver)
    local rpm=evMode and v*50 or read("VEHICLE::GET_VEHICLE_ENVEFF_SCALE","h->f32",h)
    if not evMode then
        if rpm and rpm>=150 and rpm<=12000 then
            if v>4 then near.ratio,near.lastGood=rpm/v,now end
        elseif v<1.5 or (near.rev and v<=5.5) then
            rpm=k.bands[1].rpm
        elseif v>3 and near.lastGood and now-near.lastGood<=.32 then
            rpm=math.clamp(v*near.ratio,k.bands[1].rpm,math.max(k.bands[4].rpm,6500))
        else rpm=nil end
    end
    if not (rpm and rpm>=0 and rpm<=12000) then near.cancel() return end
    local gas=drive.sample(near.slot,h,rpm,v,empty)
    if now>=near.parts then
        near.parts=now+1
        if near.hex and vise.events and vise.events.emit then pcall(vise.events.emit,"redline.near",near.hex) end
        near.extended=false
        near.softness=nil
        near.minSoftness=nil
        if evMode then near.id,near.volume,near.cam=k,1,0
        else
            local p=parts(h,k)
            near.softness=p.softness
            near.minSoftness=(p.stage==0 and p.exhaust=="stock") and CONFIG.trafficMinSoftnessStock or CONFIG.trafficMinSoftnessTuned
            near.id=p.pilot or drive.wave(k,p,false)
            near.extended=p.pilot and p.pilot>=100
            near.boost=key:match("^0[xX](%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x)$")
            if near.boost then near.boost="J"..near.boost:upper()..p.tag:sub(28,35)..p.tag:sub(37,44)..tostring(p.stage) end
            near.volume,near.cam=p.gain*CONFIG.outsideGain,p.pilot==16 and p.stage>=3 and 1 or 0
        end
        if not near.id then near.cancel() return end
        if now>=near.at then
            log(string.format("traffic %s %.1fm rpm %.0f load %.2f %s route=%d speed=%.1fm/s",evMode and "EV" or k.label,d,rpm,gas,near.slot.estimated and "estimated" or "vehicle",near.id,v))
            near.at=now+15
        end
    end
    local rolloff=math.clamp((keepR-d)/math.max(1,keepR-4),0,1)^CONFIG.trafficRolloffPower
    if near.boost and vise.events and vise.events.emit then
        pcall(vise.events.emit,"redline.boost",near.boost..string.format("%04X%02X%03X%02X%X",math.floor(rpm+.5),math.floor(gas*100+.5),math.floor(v*10+.5),math.floor(80.5+72*side),math.floor(15*rolloff+.5)))
    end
    if CONFIG.suiteGain<=0 or (not evMode and not suiteIce) then
        if near.audible then motion("N0") near.audible=false end
        return
    end
    near.audible=true
    local cabin=1
    if valid(near.ride) then
        cabin=near.firstPerson and CONFIG.trafficCabinFirst or CONFIG.trafficCabinThird
    end
    local level=near.volume*CONFIG.trafficVolume*cabin*rolloff
    local soft=near.softness
    if not near.rev and near.minSoftness then
        soft=math.max(soft or 0,near.minSoftness)
    end
    if soft and soft>0 then gas,level=drive.roadMix(gas,level,soft) end
    if drive.character==2 then gas+=.28*gas*(1-gas) end
    if near.rev then rpm,gas,level=near.replyMix(rpm,gas,level,driver,v,d) end
    motion(string.format(near.extended and "M%d %d %d %d %d %d" or "N%d %d %d %d %d %d",near.id,math.floor(rpm+.5),math.floor(100*gas+.5),math.floor(1000*level+.5),math.floor(72*side+.5),near.cam))
end

if vise.events and vise.events.on and vise.events.emit then
    vise.events.on("redline.reply",near.replyRequest)
    local function updateVolume()
        local value=CONFIG.masterGain*CONFIG.partGain
        if CONFIG.suiteGain==value then return end
        CONFIG.suiteGain=value
        if value==0 then near.rev,near.pending=nil,nil end
        -- The continuous Motion renderer glides independently, even through mute.
        -- Legacy VISE voices only accept gain on bind. Coalesce while scrubbing.
        CONFIG.settleAt=now+.30
        if value==0 then
            if bindId or drive.legacy then unbind() end
            cancelStart()
            resetDelivery()
        end
    end
    vise.events.on("redline.level",function(v)
        if type(v)~="string" or not v:match("^[0-9A]$") then return end
        CONFIG.masterGain=tonumber(v,16)/10
        updateVolume()
    end)
    vise.events.on("redline.mix",function(v)
        if type(v)~="string" or #v~=8 or not v:match("^[01][01][0-9A]+$") then return end
        CONFIG.partGain=tonumber(v:sub(3,3),16)/10
        updateVolume()
    end)
    vise.events.on("redline.style",function(v)
        if type(v)~="string" or #v~=12 or not v:match("^[0-3][0-6][0-3][0-2][01]+$") then return end
        near.responses=v:sub(1,1)=="3" and v:sub(8,8)=="1"
        if not near.responses then near.pending,near.rev=nil,nil end
        local match=v:sub(12)=="1"
        local reflect=v:sub(11,11)=="1"
        if reflect~=ROOM_REFLECTIONS then
            ROOM_REFLECTIONS=reflect
            room.reset(nil,nil)
        end
        local ch=tonumber(v:sub(4,4))
        if match~=drive.match then
            drive.match=match
            if currentCar then
                local m=read("ENTITY::GET_ENTITY_MODEL","h->u64",currentCar)
                if type(m)=="string" and drive.aliases[string.upper(m)] then clear() end
            end
            near.cancel()
        end
        if drive.character~=ch then drive.character=ch partsAt=0 near.parts=0 end
    end)
    vise.events.on("redline.options",function(bits)
        if type(bits)~="string" or #bits~=17 or bits:find("[^01]") then return end
        local function enabled(i) return bits:sub(i,i)=="1" end
        near.fx=enabled(3)
        suiteIce,suiteStart,suiteEdge,suiteEv=enabled(6),enabled(7),enabled(8),enabled(9)
        if not suiteIce and vehicle then unbind() end
        if not suiteIce then near.rev,near.pending=nil,nil end
        if not suiteIce or not suiteEv then near.cancel() end
        if not suiteStart then cancelStart() end
        if not suiteEdge then resetDelivery() end
        if not suiteEv then stopMotor() end
    end)
    vise.events.on("redline.traffic",function(raw)
        if type(raw)~="string" then return end
        local vals={}
        for tok in string.gmatch(raw,"([^,]+)") do
            local n=tonumber(tok)
            if not n or n~=n or n==math.huge or n==-math.huge then return end
            table.insert(vals,n)
        end
        if #vals~=8 then return end
        local vol=math.clamp(vals[1],0,1)
        local c3=math.clamp(vals[2],0.05,1.5)
        local c1=math.clamp(vals[3],0.05,1.5)
        local rad=math.clamp(vals[4],8,60)
        local keep=math.max(rad+1,math.clamp(vals[5],10,64))
        local pwr=math.clamp(vals[6],0.5,5.0)
        local softStock=math.clamp(vals[7],0,1)
        local softTuned=math.clamp(vals[8],0,1)
        CONFIG.trafficVolume=vol
        CONFIG.trafficCabinThird=c3
        CONFIG.trafficCabinFirst=c1
        CONFIG.trafficRadius=rad
        CONFIG.trafficKeepRadius=keep
        CONFIG.trafficRolloffPower=pwr
        CONFIG.trafficMinSoftnessStock=softStock
        CONFIG.trafficMinSoftnessTuned=softTuned
        near.parts=0
        if vol<=0 then
            near.pending=nil
            near.cancel()
            near.audible=false
        end
    end)
    pcall(vise.events.emit,"redline.request",true)
end
vise.on_unload(function()
    near.cancel()
    clear()
    if pendingStop then releaseLoop(pendingStop) end
end)
-- Catch the pause input before the host suspends ticks. Never consume it.
local function pauseEdge()
    return (input.just_pressed and input.just_pressed("ESCAPE"))
        or (input.pad_just_pressed and input.pad_just_pressed("START"))
end
local function suspend()
    near.pending=nil
    near.cancel()
    stopMotor()
    cancelStart()
    unbind()
    candidateSignature = nil
    scanAt = now
end
local pausedBySuite=false
local resumeSignature,resumeCar=nil,nil
if vise.events and vise.events.on then
    vise.events.on("redline.pause",function(value)
        if type(value)~="boolean" or value==pausedBySuite then return end
        pausedBySuite=value
        if value then
            resumeSignature,resumeCar=activeSignature,currentCar
            suspend()
        else
            lastGameTime=nil
            scanAt=now
        end
    end)
end
-- On some map screens the script clock stops before an input edge arrives.
-- Only release this script's VISE audio handles here. No game natives,
-- settings, event dispatch or rebinding on the HUD callback.
local heartbeat,stalled=nil,false
if audioClock and vise.ui and vise.ui.on_hud then
    pcall(vise.ui.on_hud,function()
        if not heartbeat or not (pendingStop or bindId or startVoice or edge) then return end
        local stamp=audioClock()
        if stamp-heartbeat < .40 then return end
        if pendingStop and stamp>=stopAt then releaseLoop(pendingStop) end
        if stalled or pausedBySuite then return end
        stalled=true
        if bindId then
            resumeSignature,resumeCar=activeSignature,currentCar
            releaseLoop(bindId)
            bindId=nil
        end
        if startVoice then
            local ok,removed=pcall(audio.stop,startVoice)
            if ok and removed~=false then startVoice=nil end
        end
        if edge then
            local ok,removed=pcall(audio.stop,edge)
            if ok and removed~=false then edge=nil end
        end
    end)
end
-- Keep ignition authoritative. A spooled-up loop, a held trigger or the
-- last known RPM alone can never establish an unattended engine.
local function canHearIdle(ped,car)
    if not vehicle or ev or ped~=driverPed or not valid(car)
        or read("ENTITY::DOES_ENTITY_EXIST","h->b",car)~=true then return false end
    local m=read("ENTITY::GET_ENTITY_MODEL","h->u64",car)
    if type(m)~="string" or drive.resolve(string.upper(m))~=vehicle then return false end
    if read("ENTITY::IS_ENTITY_DEAD","h->b",car)==true then return false end
    local running=read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)
    if running==false then return false end
    drive.empty=not valid(read(SEAT,"h,i32->h",car,-1))
    return true
end
vise.on_tick(function(dt)
    local stamp=audioClock and audioClock()
    if pendingStop and (stamp or now)>=stopAt then releaseLoop(pendingStop) end
    heartbeat=stamp
    if stopWarn then
        stopWarn=false
        log(pendingStop and "VISE engine_unbind failed; holding new loops until release" or "VISE engine_unbind recovered after retry")
    end
    if stalled then
        stalled=false
        suspend()
        lastGameTime=nil
    end
    if pausedBySuite then return end
    if type(dt) ~= "number" or dt <= 0 then suspend() return end
    if (drive.legacy or near.live or bindId ~= nil or startVoice or armed or moving or raceLive) and input then
        local ok, pressed = pcall(pauseEdge)
        if ok and pressed then suspend() return end
    end
    if not (suiteIce or suiteStart or suiteEv or near.fx) then near.cancel() return end
    now += math.min(dt, 1)
    if not native.available() then near.cancel() suspend() return end
    if dt > 0.50 then suspend() lastGameTime=nil return end
    if room.pending and room.car and room.car==activeCar and raceLive==room.route and ROOM_REFLECTIONS then room.collect() end
    near.tick()
    local sentRoute=nil
    if now < scanAt then
        if not outsideIdle and raceLive and raceLive==rst.ready and now>=raceNext and stamp and stamp<raceUntil then
            local value=read("VEHICLE::GET_VEHICLE_ENVEFF_SCALE","h->f32",currentCar)
            local pedal=raceUpdate(value)
            -- A short dip can disappear between the normal 100 ms vehicle checks.
            -- Reuse the motion sample. Only bring the full safety scan forward on recovery.
            if suiteEdge and CONFIG.suiteGain>0 and pedal and pedal>=.46 and loadAt and not startVoice and not edge
                and now>=edgeReady and now>=slowUntil and activeCar==currentCar and peak>=shiftRPM then
                if value<trough then
                    trough,troughAt=value,lastMS
                elseif trough>=peak*.45 and trough<=peak*.88 and value>=trough+pickupRPM
                    and value<peak*.96 and lastMS-loadAt>=220 then
                    sentRoute=raceLive
                    scanAt=now
                end
            end
        end
        if now<scanAt then return end
    end
    scanAt = now + 0.10
    local ped = read("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then if currentCar ~= nil then clear() end return end
    local car = read("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    local using=valid(car)
    if not using then
        if not currentCar then return end
        if (using and car~=currentCar) or not suiteIce or not canHearIdle(ped,currentCar) then
            if outsideIdle then log("parked idle released "..vehicle.label) end
            clear()
            return
        end
        car=currentCar
        if not outsideIdle then
            cancelStart()
            resetDelivery()
            outsideIdle=true
            cabinAt,doorOpen,seenGlass,glassGap=0,false,false,false
            candidateSignature=nil
            log("parked idle retained "..vehicle.label)
        end
        -- Refresh location and ignition at the normal scan rate. No fast pedal polling.
    else
        if outsideIdle then
            if currentCar==car then
                local m=read("ENTITY::GET_ENTITY_MODEL","h->u64",car)
                if type(m)~="string" or drive.resolve(string.upper(m))~=vehicle then
                    clear()
                else
                    log("parked idle resumed driving "..vehicle.label)
                end
            end
            outsideIdle=false
            partsAt=0
        end
    end
    if car ~= currentCar then
        clear()
        currentCar = car
        local model = read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
        vehicle = type(model) == "string" and drive.resolve(string.upper(model)) or nil
        ev=type(model)=="string" and electric[string.upper(model)] or nil
        if vehicle then
            if not models[string.upper(model)] then log("Add-on engine alias "..model.." -> "..vehicle.label) end
            setupDelivery()
            if not vehicle.pilotDefault then motion("W"..tostring(warmIndex[vehicle.prefix])) end
        elseif ev then
            log("electric route "..tostring(ev).." selected")
        end
        partsAt = 0
    end
    if not outsideIdle then
        driverPed=ped
        drive.empty=not valid(read(SEAT,"h,i32->h",car,-1))
    end
    if near.car==car then near.cancel() end
    if not vehicle and not ev then return end
    if ev and not suiteEv then return end
    if vehicle and (not suiteIce and not suiteStart) then return end
    -- Verified MISC pause-state query, same bits as the installed Ober utility.
    local flags = read("MISC::_GET_PAUSE_STATE_FLAGS", "->i32")
    if type(flags) == "number" and bit32.band(flags,3) ~= 0 then suspend() return end
    local rpm = not ev and read("VEHICLE::GET_VEHICLE_ENVEFF_SCALE", "h->f32", car)
    local gameTime = read(TIMER, "->i32")
    if gameTime ~= lastGameTime or gameTime == nil then
        lastGameTime, timerAt = gameTime, now
    end
    local faded = read(FADED, "->b")
    if ev then
        if faded==true or now-timerAt>=.10 then stopMotor() else motor(car) end
        return
    end
    if not outsideIdle and (read("ENTITY::IS_ENTITY_DEAD","h->b",car)==true or
        (not (vehicle.startup and suiteStart) and read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==false)) then suspend() return end
    if outsideIdle and (faded==true or now-timerAt>=.10) then suspend() return end
    if outsideIdle and (type(rpm)~="number" or not (rpm>=150 and rpm<=12000)) then
        if (read("ENTITY::GET_ENTITY_SPEED","h->f32",car) or 0)>1.5 then suspend() return end
        -- Unoccupied vehicles can lose their RPM telemetry. Never reuse a
        -- throttle sample. The engine-running, seat and distance gates passed.
        rpm=vehicle.bands[1].rpm
    end
    if type(rpm) ~= "number" or not (rpm>=0 and rpm<=20000) or faded == true or now - timerAt >= 0.10 then
        cancelStart()
        unbind()
        candidateSignature = nil
        return
    end
    local ignition = false
    if not outsideIdle and vehicle.startup and suiteStart then
        if startVoice then
            if now >= startEnd then
                startVoice = nil
            elseif audio.move then
                local x,y,z = acousticPoint(car,profile,true)
                if type(x) == "number" then pcall(audio.move, startVoice, x,y,z) end
            end
        end
        -- An already-running car, a camera change or a script reload is not a start.
        local running = read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", car)
        if running == false then
            if not armed then log("startup armed " .. vehicle.label) end
            cancelStart()
            armed = true
            unbind()
            candidateSignature = nil
            return
        elseif running == nil then
            armed = false
        elseif running == true and armed then
            if rpm < 400 then return end
            armed = false
            ignition = now >= startLock and rpm <= 2600
        end
    end
    if rpm < 150 and read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==true and (read("ENTITY::GET_ENTITY_SPEED","h->f32",car) or 0)<1.5 then rpm=vehicle.bands[1].rpm end
    if rpm < 150 then
        cancelStart()
        unbind()
        candidateSignature = nil
        return
    end
    -- Same camera coordinates / heading as Overrun. The player remains the only listener.
    local x,y,z = read(CAM_POS,"->v3")
    local _,_,yaw = read(CAM_ROT,"i32->v3",2)
    if type(x) == "number" and type(yaw) == "number" then pcall(audio.listener,x,y,z,yaw) end
    if ignition or now >= partsAt or profile == nil then
        profile = parts(car)
        partsAt = now + 1.0
    end
    local inside = not outsideIdle and read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b") == true
    if not inside then cabinAt = 0 end
    local sig = inside and cabinKey(car, profile) or profile.outsideKey
    if ignition and CONFIG.suiteGain>0 and not pendingStop then playStart(car, profile, inside, sig) end
    if profile.pilot then
        if recentPilot.car~=car or recentPilot.route~=profile.pilot or now-recentPilot.last>=120 then
            recentPilot.route=profile.pilot
            recentPilot.car,recentPilot.since=car,now
        end
        recentPilot.last=now
    end
    if not suiteIce then return end
    if outsideIdle and (not x or not y or not z) then suspend() return end
    if outsideIdle and near.point(car,x,y,z)>(CONFIG.far+3)^2 then
        if raceLive or drive.legacy then unbind() end
        return
    end
    local race=stamp and profile.pilot
    if race and race==rst.ready and stamp<raceUntil and rpm==rpm and rpm<=12000 then
        if bindId or drive.legacy then unbind() end
        if pendingStop then return end
        local open=sig==profile.doorKey
        local perspective=open and .84 or sig==profile.glassKey and .82 or inside and CONFIG.insideGain or CONFIG.outsideGain
        local attenuation=1
        racePan=0
        if not inside and type(x)=="number" and type(y)=="number" and type(z)=="number" then
            local cx,cy,cz=acousticPoint(car,profile,false)
            if type(cx)=="number" and type(cy)=="number" and type(cz)=="number" then
                local distance=math.sqrt((x-cx)^2+(y-cy)^2+(z-cz)^2)
                if type(yaw)=="number" and distance>.5 then
                    local a=yaw
                    local side=((cx-x)*math.cos(a)+(cy-y)*math.sin(a))/distance
                    racePan=math.floor(math.clamp(side,-1,1)*45+.5)
                end
                attenuation=math.clamp((CONFIG.far-distance)/(CONFIG.far-CONFIG.near),0,1)
            end
        end
        raceCabin=inside and not open and 1 or 0
        do
            if sig==profile.glassKey then raceCabin=2 end
            if race==16 and profile.stage>=3 then raceCabin+=4 end
            -- Make room for the existing start bark and ease back to full gain.
            if startVoice then perspective *= 1-.22*math.clamp((startEnd-now-.40)/.75,0,1) end
        end
        raceLevel=math.floor(math.clamp(profile.gain*perspective*attenuation,0,.72)*1000+.5)
        if raceLive~=race then log(rst[race].." | "..profile.tag) end
        updateRoom(car,race)
        raceLive,activeCar,activeSignature,activeInside=race,car,sig,inside
        candidateSignature=nil
        if sentRoute~=race then raceUpdate(rpm) end
        if not outsideIdle and suiteEdge and CONFIG.suiteGain>0 and not startVoice and (now>=slowUntil or edge) then delivery(car,rpm,gameTime,profile,sig) end
        if not reportAt then reportAt=now+15 elseif now>=reportAt then reportAt=now+60 pcall(reportCost) end
        return
    end
    if raceLive then
        unbind()
        log("Motion bank released, waiting for readiness")
    end
    if race and (race~=rst.probe or now>=raceProbe) then
        rst.probe=race
        motion(race>=15 and ("R"..race) or race==9 and "R" or race==10 and "R10" or race==12 and "R12" or race==14 and "R14" or race==13 and "R13" or "R11")
        raceProbe=now+5
    end
    if profile.pilot then
        if drive.legacy then unbind() end
        return
    end
    if CONFIG.suiteGain==0 then return end
    drive.classic(car,rpm,profile,inside,sig,x,y,z,yaw)
    if not outsideIdle and suiteEdge and audioClock and not startVoice and (now>=slowUntil or edge) then
        delivery(car,rpm,gameTime,profile,sig)
    end
    if not reportAt then reportAt=now+15
    elseif now>=reportAt then reportAt=now+60 pcall(reportCost) end
end)
log("0.37-road.10 ready; 149 combustion, 8 electric routes; FR36, Demon, ZL1, Mustang GT, C8, Charger 392, Carrera S, M2, RC F, Huracan, Urus, R32 GT-R, Civic Type R, E63 S, X5 M, Viper, Aventador SV, RS3, RS5, CTS-V, Project 8, Cayman S, California, W212 E63, G63, Macan Turbo, IS300, E30 M3, AE86, Diablo, F512 M, Senna, SF90, C7, Cobra R, M6, Durango, 300C, Continental GT, Escalade ESV, Raptor, Eclipse, Aristo, S197, Carrera 3.2, Cullinan, A7, Zerouno, P530, Navigator L, Suburban, LTZ, Tundra, Silverado, Ram 1500, Wrangler JK, Charger RT, Divo W16, Dawn V12, GLS 550, Range Rover Sport 5.0, Impala SS LT1, Mustang 289, Sting Ray 327, Challenger 440, Accord J35, Bronco 2.7, Crown Victoria 4.6, Durango 5.9, RAV4 2.5, Daytona Coupe 289, Expedition 3.5, Taurus 3.5, Explorer Sport 3.5, Sport Trac 4.6, Crown Victoria 98, Nova 350, C10 350, Ram 5.9, C20 454, Explorer XLT 4.0, Crown Victoria 272, Panigale V4, Ninja ZX10R, Road King 107, YZ450F, Raptor 700, WR450F, Cummins 6.7, Power Stroke 6.7, Firebird 400, Trans Am 305, Chevelle 350, El Camino 350, 442 400, Javelin 401, Riviera 425, Continental 430, K10 350, Hilux 22R, Q45 VK45DE, Eclipse GT 6G75, Patrol TB42, F100 Y-block 272, Camry 3.0 1MZ-FE, Mark VIII 4.6, Reatta 3800, Seville STS 4.6, Ranchero 351C, F250 390 FE, Ranger 2.3, Eldorado 390, Eldorado 425, Fleetwood HT4100, Malibu 305, Express 5.7, CRX Si 1.5, Ram 5.9 12V, Sonic 1.4T, Jetta 1.4 TSI, Caravan 3.6, Skylark 3300, Impala 305, Scrambler 258, Cummins 5.9 CR, S10 2.8, Econoline 5.4, Express 6.0, Transit 3.5 EB, R nineT boxer, Mercury flathead, Deuce flathead, Comet 170, Bronco 302, H1 6.2 diesel, Baja 1600, Regal 2.0T, Kingswood 400, Stratus 2.7, Tradesman 318, Maxi 360, Cougar 289, F650 6.7, F250 6.7, Crew Chief 3.6, Transit 3.7, Buggy 1600, Mustang Baja 289, Southwind 454")
