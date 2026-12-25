-- Redline Automotive Overhaul 1.0.4 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline suite 1.0.1 only
-- EngineTone 0.24.0: Hermes, Hustler, Sungrazer, Riata Classic, Patriot, Injection, Transient, Parkland, Bogan, Youga, Youga XL, Transgressor, Guardian TX2, Sandking XL, Kamacho, Shuttle, Bandito, Dominator Buggy, Moocher, Akane, Greta, Sojourn, Grouse, Impaler 80, Crawler, Bison 04, Walton, Rumpo, Speedo, Shifter, FCR 1000, Arcturus, Lasso, Primo, Ganado, Reclaimer (both), Devanity, Manana, Emperor, Tulip M-100, Burrito, Blista, Bison, Phoenix, Ruiner, Tulip, Picador, Stallion, Deviant, Buccaneer, Chino, Rancher, Rebel, Intruder, Penumbra, Hellion, Slamvan, Alvino V1, Carbon RS, Sovereign 107, Sanchez, Street Blazer, Manchez, Bison 3800, Sandking XT, Aleutian, Lowline, Montagne, Montagne Pickup, Stanier, Vamos, Yosemite, Bison 900, Bobcat XL, Montagne XL, Stanier 55, Thrax, Windsor Drop, XLS, Baller, Impaler SZ, Dominator Classic, Coquette Classic, Gauntlet Custom, Chavos XS, Asterope GZ, Riata, Stanier G2, Dorado, Allander, Mamba GT, Zorrusso, Baller ST-D, Landstalker XL, Granger, Granger 3600LX, Contender, Yosemite 1500, Bison 1800, Mesa, Buffalo, Penumbra FF, Feroci, Dominator, Comet, Jubilee, Animus, APOC, Gresley XT, PMP 700, Paragon, Cavalcade XL, Caracara 4x4, Infernus, Cheetah, Emerus, Itali RSX, Coquette, Dominator ASP, Schafter V12, Dubsta, Astron, Sultan, Sentinel Classic 2, Futo, Tailgater S, Drafter, V-STR, Jugular, Growler, Carbonizzare, Elegy, Sugoi, Schafter S, Rebla GTS, Banshee, Vitello, Cypher, Vectre, Tempesta, Toros, Buffalo (2019), Comet S2, FR36, Gauntlet Hellfire, Vigero ZX Convertible, Dominator GT and Coquette D10. Additive engine loop layer using VISE.
-- Does not change game audio, Overrun, or Spool. No traffic scanning.
local native = vise.native
local audio = vise.audio
local Helpers = require("vise_helpers")
local function modelKey(name) return string.upper(Helpers.model_hash64(name)) end
local GAS_CONTROL = 0x5B9FD4E2
local CAM_POS, CAM_ROT = "0xF467A691A6ACDFDF", "0xA7D6A859FDAD2D4A"
local SEAT, TIMER, FADED = "0x8F49AC9944BF22DD", "0x582C0998B0981713", "0x20D007B80AB8D37F"
local CONFIG = {
    enabled = true,
    volume = 0.40, -- additive gain for EngineTone only
    insideGain = 0.76,
    outsideGain = 1.12201845, -- +1 dB, only in third person
    near = 5, far = 35,
    stageGain = {1, 1.04, 1.08, 1.13, 1.18},
    exhaustGain = {stock = 1, small = 1.01, bolted = 1.04, sport = 1.04, street = 1.08},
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
    [modelKey("hermes")] = {label="Mercury flathead", prefix="mercflat_", startup=1.8, bands=bands(825,1350,2175,3525), level=.96, fittedOnly=true,
        exhausts={[0xDB976875]="sport", [0x06AE3DB6]="sport", [0xCE364C93]="sport", [0xCCBF4AFD]="street", [0xFF78AF03]="street"}},
    [modelKey("hustler")] = {label="Deuce flathead", prefix="deuce_", startup=1.8, bands=bands(825,1725,2175,3525), level=.96, fittedOnly=true,
        exhausts={[0xA1CCC29E]="sport", [0xEE385B84]="sport", [0xFAA5745E]="sport", [0xB5BE6A91]="sport", [0xA0925EBC]="sport", [0x976B2DEB]="street", [0x56ECCB6A]="street"}},
    [modelKey("sungrazer")] = {label="Comet 170", prefix="comet6_", startup=1.8, bands=bands(800,1300,2500,4100), level=.96, fittedOnly=true,
        exhausts={[0xDBBD50C0]="sport", [0xDF74583E]="street"}},
    [modelKey("riataclassic")] = {label="Bronco 302", prefix="windsor_", startup=1.8, bands=bands(600,1950,2700,4575), level=.96, fittedOnly=true,
        exhausts={[0x2DF44793]="sport", [0xD6439833]="street"}},
    [modelKey("patriot3")] = {label="H1 6.2 diesel", prefix="h1diesel_", startup=1.8, bands=bands(825,1425,1950,2850), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("bfinjection4")] = {label="Baja 1600", prefix="baja_", startup=1.8, bands=bands(750,1650,3150,3750), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("willard")] = {label="Regal 2.0T", prefix="regal_", startup=1.8, bands=bands(900,1950,4050,5850), level=.96, fittedOnly=true,
        exhausts={[0xCBFD9647]="sport", [0x6DB7D8DD]="street"}},
    [modelKey("parkland")] = {label="Kingswood 400", prefix="estate_", startup=1.8, bands=bands(900,1500,3375,4425), level=.96, fittedOnly=true,
        exhausts={[0x123287FD]="sport", [0xFC1D5AA3]="sport", [0x2B7A3964]="sport", [0xD25F8850]="street", [0xE4C4ABF2]="street"}},
    [modelKey("bogan")] = {label="Stratus 2.7", prefix="stratus_", startup=1.8, bands=bands(700,2300,3800,5800), level=.96, fittedOnly=true,
        exhausts={[0x8E010D93]="sport", [0x1AA5D771]="street", [0xA96BC468]="street"}},
    [modelKey("youga2")] = {label="Tradesman 318", prefix="trades_", startup=1.8, bands=bands(825,1500,2850,3825), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("yougaxl")] = {label="Maxi 360", prefix="maxi_", startup=1.8, bands=bands(750,1575,2700,4050), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("transgressor")] = {label="Cougar 289", prefix="cougar_", startup=1.8, bands=bands(600,1650,3675,4200), level=.96, fittedOnly=true,
        exhausts={[0xE93F81FD]="sport", [0xEA02046A]="sport", [0xE03F7131]="sport", [0x322313C3]="street", [0x9995E3DF]="street"}},
    [modelKey("guardiantx2")] = {label="F650 6.7", prefix="medium67_", startup=1.8, bands=bands(600,1200,1800,2775), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("sandking_4dr")] = {label="F250 6.7", prefix="sd67_", startup=1.8, bands=bands(600,1200,1800,2775), level=.96, fittedOnly=true,
        exhausts={[0x27F39A8F]="sport", [0x90D0EC48]="sport", [0x74EBB47E]="sport", [0xC439D30D]="street", [0x30CAD5A6]="street"}},
    [modelKey("kamacho")] = {label="Crew Chief 3.6", prefix="crew_", startup=1.8, bands=bands(700,2600,4200,6200), level=.96, fittedOnly=true,
        exhausts={[0xE821D57A]="sport", [0x869C1270]="sport", [0x69D9D8EC]="sport", [0x4F97A468]="street", [0xE9491739]="street"}},
    [modelKey("shuttle")] = {label="Transit 3.7", prefix="transit37_", startup=1.8, bands=bands(700,2200,4400,5100), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("bandito")] = {label="Buggy 1600", prefix="dune_", startup=1.8, bands=bands(750,1650,2700,3750), level=.96, fittedOnly=true, openAir=true,
        exhausts={}},
    [modelKey("dominatorbuggy")] = {label="Mustang Baja 289", prefix="baja289_", startup=1.8, bands=bands(600,1650,3675,4200), level=.96, fittedOnly=true,
        exhausts={[0xC88CAC7A]="sport", [0xA04E5BFE]="sport", [0x4CD5C4DE]="sport", [0xB14531BC]="sport", [0x3FAE4E9C]="sport", [0x246818F0]="sport", [0xAC1FF3A9]="street", [0x4D60EA01]="street", [0x1101F220]="street"}},
    [modelKey("moocher")] = {label="Southwind 454", prefix="southwind_", startup=1.8, bands=bands(825,1800,2400,3450), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("akane")] = {label="Sonic 1.4T", prefix="sonic_", startup=1.8, bands=bands(750,2550,4200,5250), level=.96, fittedOnly=true,
        exhausts={[0xEC02A235]="sport", [0xA92DB504]="street", [0x5778F91C]="street"}},
    [modelKey("greta")] = {label="Jetta 1.4 TSI", prefix="jetta_", startup=1.8, bands=bands(750,1950,4500,5550), level=.96, fittedOnly=true,
        exhausts={[0x447C89D8]="sport", [0xF8B9712B]="street", [0x27474F6E]="street"}},
    [modelKey("minivan")] = {label="Caravan 3.6", prefix="caravan_", startup=1.8, bands=bands(700,2700,3500,5900), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("grouse")] = {label="Skylark 3300", prefix="skylark_", startup=1.8, bands=bands(700,1900,3300,4300), level=.96, fittedOnly=true,
        exhausts={[0xE99871FE]="sport", [0x946EC7AC]="street"}},
    [modelKey("impaler6")] = {label="Impala 305", prefix="imp80_", startup=1.8, bands=bands(825,1650,3075,4275), level=.96, fittedOnly=true,
        exhausts={[0x5AAF9803]="sport", [0x7228CA5D]="street"}},
    [modelKey("crawler")] = {label="Scrambler 258", prefix="cj8_", startup=1.8, bands=bands(700,1700,2800,4400), level=.96, fittedOnly=true,
        exhausts={[0x5FB6099E]="sport", [0xB6BCB656]="street", [0x1555F4DF]="street"}},
    [modelKey("bison")] = {label="Cummins 5.9 CR", prefix="cr59_", startup=1.8, bands=bands(800,1400,2200,2900), level=.96, fittedOnly=true,
        exhausts={[0xB859A634]="sport", [0xFDBDB0FF]="sport", [0x4D5DD03E]="sport", [0x5F697455]="street", [0x2C6A0D8B]="street"}},
    [modelKey("walton")] = {label="S10 2.8", prefix="s10_", startup=1.8, bands=bands(800,2100,3400,4900), level=.96, fittedOnly=true,
        exhausts={[0xF4F31AB6]="sport", [0x021D350A]="sport", [0x40BF3159]="sport", [0xF7991FFA]="street", [0x2D960B07]="street"}},
    [modelKey("rumpo")] = {label="Econoline 5.4", prefix="econoline_", startup=1.8, bands=bands(750,2025,3300,4575), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("speedo")] = {label="Express 6.0", prefix="van60_", startup=1.8, bands=bands(825,2175,3825,5475), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("shifter")] = {label="Transit 3.5 EB", prefix="transit_", startup=1.8, bands=bands(800,2000,3600,5700), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("fcr")] = {label="R nineT boxer", prefix="rnine_", startup=1.8, bands=bands(1200,3300,5100,7500), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x76B018D6]="sport", [0xD32251B9]="sport", [0x1705A513]="street"}},
    [modelKey("asterope2")] = {label="Camry 3.0 1MZ-FE", prefix="cam30_", startup=1.8, bands=bands(800,2300,4500,5500), level=.96, fittedOnly=true,
        exhausts={[0x2D801946]="sport", [0x66B58BB0]="street"}},
    [modelKey("arcturus")] = {label="Mark VIII 4.6", prefix="mk8_", startup=1.8, bands=bands(975,2025,3450,5400), level=.96, fittedOnly=true,
        exhausts={[0xFEFB8404]="sport", [0x6391CD2F]="street"}},
    [modelKey("lasso")] = {label="Reatta 3800", prefix="reatta_", startup=1.8, bands=bands(700,1900,3300,4500), level=.96, fittedOnly=true,
        exhausts={[0x0C8E03E9]="sport", [0xC7AA7903]="street"}},
    [modelKey("primo")] = {label="Seville STS 4.6", prefix="sts_", startup=1.8, bands=bands(675,1950,4200,5400), level=.96, fittedOnly=true,
        exhausts={[0xD6665D2F]="sport", [0x89054272]="street"}},
    [modelKey("ganado")] = {label="Ranchero 351C", prefix="ranchero_", startup=1.8, bands=bands(675,2400,3525,5325), level=.96, fittedOnly=true,
        exhausts={[0x3A2C5E4F]="sport", [0xD6B81768]="sport", [0xE4CEB395]="sport", [0x9BE721C3]="sport", [0x4CBA0316]="sport", [0xC187ECB0]="sport", [0x960395A8]="sport", [0xE73E3820]="sport", [0x3F1FE7E2]="street", [0xD888195C]="street"}},
    [modelKey("reclaimerclassic")] = {label="F250 390 FE", prefix="f250_", startup=1.8, bands=bands(750,1725,3150,3900), level=.96, fittedOnly=true,
        exhausts={[0x28C193AA]="sport", [0x7E1D3E60]="sport", [0x6D151BF8]="sport", [0x28C596D6]="sport", [0xF475AE37]="street"}},
    [modelKey("reclaimer")] = {label="Ranger 2.3", prefix="ranger_", startup=1.8, bands=bands(900,2100,4200,5850), level=.96, fittedOnly=true,
        exhausts={[0xACB62873]="sport", [0x9F7B8DFE]="sport", [0xBB214549]="sport", [0xD1B0F264]="sport", [0x87D15D8A]="street"}},
    [modelKey("devanity")] = {label="Eldorado 390", prefix="eldo59_", startup=1.8, bands=bands(900,1500,2925,3750), level=.96, fittedOnly=true,
        exhausts={[0x5E9CA59A]="sport", [0xC8FB7A5A]="street"}},
    [modelKey("manana")] = {label="Eldorado 425", prefix="eldo77_", startup=1.8, bands=bands(750,1800,2700,4275), level=.96, fittedOnly=true,
        exhausts={[0x86C8E5FD]="sport", [0x2B352EFF]="street"}},
    [modelKey("emperor")] = {label="Fleetwood HT4100", prefix="ht41_", startup=1.8, bands=bands(975,1575,2550,3750), level=.96, fittedOnly=true,
        exhausts={[0x7D7623E2]="sport", [0x6EE186B9]="street"}},
    [modelKey("tulip2")] = {label="Malibu 305", prefix="malibu_", startup=1.8, bands=bands(825,1950,2925,4200), level=.96, fittedOnly=true,
        exhausts={[0xBE14EE60]="sport", [0x649F3B76]="sport", [0x9B162983]="sport", [0x76986088]="sport", [0x46B280BD]="street"}},
    [modelKey("burrito")] = {label="Express 5.7", prefix="express_", startup=1.8, bands=bands(825,1500,2850,4425), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("blista2")] = {label="CRX Si 1.5", prefix="crx_", startup=1.8, bands=bands(750,2700,4650,6000), level=.96, fittedOnly=true,
        exhausts={[0xA205D912]="sport", [0xD2803DE6]="sport", [0xA385D9AE]="street"}},
    [modelKey("bison4")] = {label="Ram 5.9 12V", prefix="ram12_", startup=1.8, bands=bands(600,1200,1900,2500), level=.96, fittedOnly=true,
        exhausts={}},
    [modelKey("phoenix")] = {label="Firebird 400", prefix="ta77_", startup=1.8, bands=bands(750,2250,3525,4500), level=.96, fittedOnly=true,
        exhausts={[0x1358B68F]="sport", [0xEFE46F97]="sport", [0x100925E0]="sport", [0x1466AE97]="sport", [0xCCFC9FC4]="street"}},
    [modelKey("ruiner")] = {label="Trans Am 305", prefix="ta82_", startup=1.8, bands=bands(750,1875,3375,3900), level=.96, fittedOnly=true,
        exhausts={[0xE847235D]="sport", [0x0244DF78]="sport", [0xE4EFA4CE]="sport", [0x126F7FD5]="sport", [0x4946ED83]="street"}},
    [modelKey("tulip")] = {label="Chevelle 350", prefix="chevelle_", startup=1.8, bands=bands(750,1800,3150,4725), level=.96, fittedOnly=true,
        exhausts={[0xBC2BF35F]="sport", [0x50E11CC7]="sport", [0x5F2AB95A]="sport", [0xDD74B5F0]="sport", [0xBBC873F8]="sport", [0x48980D95]="sport", [0x64AEC5C2]="sport", [0x11329ECB]="sport", [0x3FDC7C1E]="street", [0x2DB7D675]="street"}},
    [modelKey("picador")] = {label="El Camino 350", prefix="elcam_", startup=1.8, bands=bands(675,2400,3750,5250), level=.96, fittedOnly=true,
        exhausts={[0x7A3C06C0]="sport", [0xC13794B6]="sport", [0x86C1C7A8]="sport", [0x68AF8B9C]="sport", [0xC66FC71B]="street"}},
    [modelKey("stallion")] = {label="442 400", prefix="cutlass_", startup=1.8, bands=bands(825,2250,3525,5100), level=.96, fittedOnly=true,
        exhausts={[0x786B36A2]="sport", [0xFD3EC047]="sport", [0xBFAB4429]="sport", [0x43E54C9B]="sport", [0x23780BC1]="street"}},
    [modelKey("deviant")] = {label="Javelin 401", prefix="amc_", startup=1.8, bands=bands(750,1725,3300,4500), level=.96, fittedOnly=true,
        exhausts={[0x4CFE5338]="sport", [0x67A1887E]="sport", [0xA20EFC30]="sport", [0xC928CA63]="sport", [0xEC191043]="street"}},
    [modelKey("buccaneer")] = {label="Riviera 425", prefix="riv_", startup=1.8, bands=bands(825,1875,2925,4950), level=.96, fittedOnly=true,
        exhausts={[0xEDFF3906]="sport", [0x28732DED]="sport", [0x25A4A9A4]="sport", [0x5362051E]="sport", [0x0025DEA7]="street"}},
    [modelKey("chino")] = {label="Continental 430", prefix="lincoln_", startup=1.8, bands=bands(750,1425,3000,3975), level=.96, fittedOnly=true,
        exhausts={[0x031A6654]="sport", [0x384850AF]="street"}},
    [modelKey("rancher")] = {label="K10 350", prefix="k10_", startup=1.8, bands=bands(750,1800,2700,4575), level=.96, fittedOnly=true,
        exhausts={[0x66D9D17A]="sport", [0x94832CCC]="sport", [0x2FBC6340]="sport", [0x10A02654]="sport", [0x55BE308F]="street"}},
    [modelKey("rebel")] = {label="Hilux 22R", prefix="hilux_", startup=1.8, bands=bands(750,2100,3150,4950), level=.96, fittedOnly=true,
        exhausts={[0xF3A6DFCE]="sport", [0xE0A239C5]="sport", [0x253042E0]="sport", [0x979E28CE]="sport", [0xC69706BF]="street"}},
    [modelKey("intruder")] = {label="Q45 VK45DE", prefix="q45_", startup=1.8, bands=bands(675,2100,4050,5625), level=.96, fittedOnly=true,
        exhausts={[0x5D589B43]="sport", [0x89F6720A]="sport", [0x6E99BB51]="street"}},
    [modelKey("penumbra")] = {label="Eclipse GT 6G75", prefix="e4_", startup=1.8, bands=bands(600,2400,3800,6000), level=.96, fittedOnly=true,
        exhausts={[0xAE4FA98B]="sport", [0x1F378D9D]="sport", [0x0171520D]="street"}},
    [modelKey("hellion")] = {label="Patrol TB42", prefix="patrol_", startup=1.8, bands=bands(900,1500,3100,3800), level=.96, fittedOnly=true,
        exhausts={[0x266C5A1A]="sport", [0x2A216184]="street"}},
    [modelKey("slamvan")] = {label="F100 Y-block 272", prefix="f100_", startup=1.8, bands=bands(825,1800,2550,4725), level=.96, fittedOnly=true,
        exhausts={[0xE20403BE]="sport", [0xF7DEAF73]="sport", [0x1B50F723]="sport", [0xF869B155]="sport", [0xD2F6E6C4]="street"}},
    [modelKey("alvinov1")] = {label="Panigale V4", prefix="pani_", startup=1.8, bands=bands(1350,5400,7800,11400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x51718FFA]="sport", [0xA3BC348E]="sport", [0x917E9013]="street"}},
    [modelKey("carbonrs")] = {label="Ninja ZX10R", prefix="zx10_", startup=1.8, bands=bands(1200,4650,9000,11400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x29D08FED]="sport", [0x60B47DB8]="sport", [0xDE89F961]="street"}},
    [modelKey("sovereign107")] = {label="Road King 107", prefix="roadking_", startup=1.8, bands=bands(1100,1650,3750,5400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x93A9C3FA]="sport", [0xDA45D131]="street"}},
    [modelKey("sanchez")] = {label="YZ450F", prefix="yz_", startup=1.8, bands=bands(2000,4200,6600,10200), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0xC1B52560]="sport", [0xDC2FDA51]="sport", [0x365095FF]="street"}},
    [modelKey("blazer4")] = {label="Raptor 700", prefix="raptor700_", startup=1.8, bands=bands(1600,3300,4800,8400), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x2EE0FF64]="sport", [0x6F778090]="sport", [0x6638EE13]="street"}},
    [modelKey("manchez")] = {label="WR450F", prefix="wr_", startup=1.8, bands=bands(2000,4200,7800,9900), level=.96, fittedOnly=true, openAir=true,
        exhausts={[0x2FA1E535]="sport", [0xC70193F6]="sport", [0xA38CA005]="street"}},
    [modelKey("bison3800")] = {label="Cummins 6.7", prefix="cummins_", startup=1.8, bands=bands(800,1300,1700,2900), level=.96, fittedOnly=true,
        exhausts={[0xD452D12A]="sport", [0x576457C3]="sport", [0x37FE98F8]="sport", [0xA8C6FA13]="sport", [0xAD3B0967]="street"}},
    [modelKey("sandkingxt")] = {label="Power Stroke 6.7", prefix="powerstroke_", startup=1.8, bands=bands(675,1425,1875,2850), level=.96, fittedOnly=true,
        exhausts={[0x05432983]="sport", [0x005F9FBC]="sport", [0xDBFAD6F3]="sport", [0xC9BB3274]="sport", [0xD9EAD213]="street"}},
    [modelKey("aleutian")] = {label="Expedition 3.5", prefix="exped_", startup=1.8, bands=bands(800,2400,3300,5400), level=.96,
        exhausts={}},
    [modelKey("lowline")] = {label="Taurus 3.5", prefix="taur_", startup=1.8, bands=bands(800,2400,3800,5400), level=.96,
        exhausts={[0x9F077CA9]="sport", [0xDE0B7CEC]="sport", [0xB26FA5B5]="street"}},
    [modelKey("montagne")] = {label="Explorer Sport 3.5", prefix="expl_", startup=1.8, bands=bands(700,2600,3800,6400), level=.96,
        exhausts={[0xE54FCD92]="sport", [0xE656D30C]="sport", [0xC9CC19F7]="street"}},
    [modelKey("montagnepu")] = {label="Sport Trac 4.6", prefix="trac_", startup=1.8, bands=bands(675,2175,4350,4800), level=.96,
        exhausts={[0x79F1ACBF]="sport", [0x50C6DA6A]="sport", [0x252D0337]="sport", [0x676B08D2]="sport", [0x591DEC38]="street"}},
    [modelKey("stanier")] = {label="Crown Victoria 98", prefix="cv98_", startup=1.8, bands=bands(600,2250,3150,4875), level=.96,
        exhausts={}},
    [modelKey("vamos")] = {label="Nova 350", prefix="nova_", startup=1.8, bands=bands(825,1875,3150,4950), level=.96,
        exhausts={[0x1631C664]="sport", [0x4BAC3160]="sport", [0xF705106C]="sport", [0x2D297CB4]="sport", [0xE554ED10]="street"}},
    [modelKey("yosemite")] = {label="C10 350", prefix="c10_", startup=1.8, bands=bands(825,1875,3375,5550), level=.96,
        exhausts={[0xFE583BF4]="sport", [0xEC629809]="sport", [0xC3BE04A1]="sport", [0xD605292F]="sport", [0x713F5FA5]="street"}},
    [modelKey("bison900")] = {label="Ram 5.9", prefix="ram95_", startup=1.8, bands=bands(825,2175,2850,4050), level=.96,
        exhausts={[0xCB31271A]="sport", [0x77497F48]="sport", [0x82659580]="sport", [0x55873A74]="sport", [0x71F4F34F]="street"}},
    [modelKey("bobcatxl")] = {label="C20 454", prefix="c20_", startup=1.8, bands=bands(750,1725,3225,4200), level=.96,
        exhausts={[0x31B6992A]="sport", [0x184E6652]="sport", [0x5E9372DB]="sport", [0x5C44E896]="sport", [0x0146329A]="street"}},
    [modelKey("montagnexl")] = {label="Explorer XLT 4.0", prefix="xlt_", startup=1.8, bands=bands(900,1900,3300,5200), level=.96,
        exhausts={[0xA5CA20EF]="sport", [0x977A8450]="street"}},
    [modelKey("stanier55")] = {label="Crown Victoria 272", prefix="cv55_", startup=1.8, bands=bands(825,1425,2550,3975), level=.96,
        exhausts={[0x3C436D39]="sport", [0x29C8C844]="street"}},
    [modelKey("thrax")] = {label="Divo W16", prefix="divo_", startup=1.8, bands=bands(638,2138,4275,5438), level=.96,
        exhausts={}},
    [modelKey("windsor2")] = {label="Dawn V12", prefix="dawn_", startup=1.8, bands=bands(650,2050,3600,5250), level=.96,
        exhausts={[0x5DEA7954]="sport", [0x63EA84F4]="sport", [0xC4194C80]="street"}},
    [modelKey("xls")] = {label="GLS 550", prefix="gls_", startup=1.8, bands=bands(675,1650,4275,4875), level=.96,
        exhausts={[0xBBF35672]="sport", [0x20FD9429]="sport", [0x3B21C639]="street"}},
    [modelKey("baller2")] = {label="Range Rover Sport 5.0", prefix="rrs_", startup=1.8, bands=bands(675,1800,3075,5850), level=.96,
        exhausts={[0xFE26AD38]="sport", [0xFA2F2799]="sport", [0xED1E0D77]="street"}},
    [modelKey("impaler5")] = {label="Impala SS LT1", prefix="ss95_", startup=1.8, bands=bands(675,1800,3300,4500), level=.96,
        exhausts={[0x3860B28B]="sport", [0x2B9E9907]="sport", [0x63B88A9A]="sport", [0x94A16C6B]="sport", [0xD399EA0F]="street"}},
    [modelKey("dominatorclassic")] = {label="Mustang 289", prefix="pony_", startup=1.8, bands=bands(750,1875,3450,4725), level=.96,
        exhausts={[0x56EDFF70]="sport", [0x45445C1D]="sport", [0x96FF8C0D]="sport", [0xFD55D8B8]="sport", [0xEE793AFF]="street"}},
    [modelKey("coquette2")] = {label="Sting Ray 327", prefix="c2_", startup=1.8, bands=bands(825,1950,3450,5250), level=.96,
        exhausts={[0xC3B838DD]="sport", [0x98E8E333]="sport", [0xB04692F2]="sport", [0xC28C377D]="sport", [0x9D156C90]="street"}},
    [modelKey("gauntlet5")] = {label="Challenger 440", prefix="chall_", startup=1.8, bands=bands(750,1800,3450,4500), level=.96,
        exhausts={[0x468749DC]="sport", [0x50F9DFA9]="sport", [0x7E8BBACC]="sport", [0x9349E448]="sport", [0x6CCB9738]="street"}},
    [modelKey("chavosxs")] = {label="Accord J35", prefix="j35_", startup=1.8, bands=bands(700,2400,3800,6100), level=.96,
        exhausts={[0xC3C41111]="sport", [0xF3887B25]="street"}},
    [modelKey("riata")] = {label="Bronco 2.7", prefix="bronco_", startup=1.8, bands=bands(700,1800,3800,5300), level=.96,
        exhausts={[0xFE846687]="sport", [0xF8FD5B79]="sport", [0xD69196A2]="sport", [0x8F4721CE]="sport", [0x5A17B730]="street"}},
    [modelKey("stanierg2")] = {label="Crown Victoria 4.6", prefix="vic_", startup=1.8, bands=bands(675,2250,3075,5475), level=.96,
        exhausts={[0xE8CA8EB5]="sport", [0x5D78F810]="sport", [0x79D4AD2F]="sport", [0x836AC05B]="sport", [0x4BE0D174]="street"}},
    [modelKey("dorado")] = {label="Durango 5.9", prefix="magnum_", startup=1.8, bands=bands(600,2100,3225,4050), level=.96,
        exhausts={[0xC0A54C51]="sport", [0x9DFF8706]="street"}},
    [modelKey("allander")] = {label="RAV4 2.5", prefix="rav_", startup=1.8, bands=bands(900,2400,4350,6150), level=.96,
        exhausts={[0x69EBB7F4]="sport", [0x3C265B8A]="sport", [0x53EC88C2]="street"}},
    [modelKey("mambagt")] = {label="Daytona Coupe 289", prefix="daytona_", startup=1.8, bands=bands(900,2850,4275,5700), level=.96,
        exhausts={[0xEBD83D67]="sport", [0x3C9D5EF0]="sport", [0x2CB5BF25]="sport", [0x755B506F]="street"}},
    [modelKey("zorrusso")] = {label="Zerouno V10", prefix="zero_", startup=1.8, bands=bands(960,2580,4980,6000), level=.96,
        exhausts={}},
    [modelKey("baller8")] = {label="Range Rover P530", prefix="p530_", startup=1.8, bands=bands(675,1800,3750,4950), level=.96,
        exhausts={[0x39D8CBC9]="sport", [0xD80805ED]="sport", [0x6DFCB0B8]="street"}},
    [modelKey("landstalker2")] = {label="Navigator L", prefix="nav_", startup=1.8, bands=bands(700,1800,3600,5000), level=.96,
        exhausts={[0x520877B6]="sport", [0x74EEBC4A]="sport", [0x6E38AC9E]="street"}},
    [modelKey("granger")] = {label="Suburban 5.3", prefix="sub_", startup=1.8, bands=bands(675,2175,3900,4650), level=.96,
        exhausts={[0xDA76484B]="sport", [0xB5B47EC8]="street"}},
    [modelKey("granger3600lx")] = {label="Suburban LTZ", prefix="ltz_", startup=1.8, bands=bands(675,1875,4050,4725), level=.96,
        exhausts={[0xCCD4D9B2]="sport", [0xA72E033D]="sport", [0xC0F0200E]="street"}},
    [modelKey("contender")] = {label="Tundra 5.7", prefix="tundra_", startup=1.8, bands=bands(675,1650,3375,5025), level=.96,
        exhausts={[0x400A8411]="sport", [0x5258A8AD]="sport", [0x61A74732]="sport", [0x727E68E0]="sport", [0x35B07019]="street"}},
    [modelKey("yosemite1500")] = {label="Silverado 5.3", prefix="silver_", startup=1.8, bands=bands(600,1725,4125,5625), level=.96,
        exhausts={[0x65BF0987]="sport", [0x57F96DFC]="sport", [0x2E979B39]="sport", [0xBBA73B4A]="sport", [0xC72B5252]="street"}},
    [modelKey("bison1800")] = {label="Ram 1500 HEMI", prefix="ram_", startup=1.8, bands=bands(750,1725,3225,5475), level=.96,
        exhausts={[0xAEAB19BB]="sport", [0x8439C4D9]="sport", [0x31B49FD0]="sport", [0x7751AB09]="sport", [0x8252C247]="street"}},
    [modelKey("mesa")] = {label="Wrangler JK", prefix="jk_", startup=1.8, bands=bands(700,2600,3700,5100), level=.96,
        exhausts={[0x5C66A336]="sport", [0xA7A639B8]="street"}},
    [modelKey("buffalo")] = {label="Charger RT 5.7", prefix="rt_", startup=1.8, bands=bands(675,2175,3450,4575), level=.96,
        exhausts={[0x359FF03F]="sport", [0xBFFD8C5C]="sport", [0xDD534707]="street"}},
    [modelKey("penumbraff")] = {label="Eclipse GS-T", prefix="gst_", startup=1.8, bands=bands(900,2550,3900,6300), level=.96,
        exhausts={[0xFF524019]="sport", [0x4E0CDD8D]="sport", [0x88B0D6E8]="street"}},
    [modelKey("feroci")] = {label="Aristo V300", prefix="aristo_", startup=1.8, bands=bands(800,2100,3500,5700), level=.96,
        exhausts={[0xE3C4A59C]="sport", [0xADC11885]="sport", [0xF8B1AE65]="street"}},
    [modelKey("dominator")] = {label="Mustang GT S197", prefix="s197_", startup=1.8, bands=bands(750,2325,4425,6675), level=.96,
        exhausts={[0x13474892]="sport", [0xEF208045]="sport", [0x373A98FA]="sport", [0x680D7A9F]="sport", [0x53AE51E1]="street"}},
    [modelKey("cometretro")] = {label="Carrera 3.2", prefix="air911_", startup=1.8, bands=bands(900,2400,3900,5900), level=.96,
        exhausts={[0x1D447A70]="sport", [0x3EA93C11]="sport", [0x15090429]="street"}},
    [modelKey("jubilee")] = {label="Cullinan", prefix="cullinan_", startup=1.8, bands=bands(650,1700,3500,4450), level=.96,
        exhausts={[0x1087B4F3]="sport", [0x2B066378]="sport", [0x85B79781]="street"}},
    [modelKey("animus")] = {label="A7 55 TFSI", prefix="a7_", startup=1.8, bands=bands(800,2100,3900,5900), level=.96,
        exhausts={[0xE04C68F4]="sport", [0xD8A07405]="sport", [0x2B8B99DA]="street"}},
    [modelKey("zion2")] = {label="M6 S85", prefix="m6_", startup=1.8, bands=bands(900,2160,4260,7800), level=.96,
        exhausts={[0x8D587899]="sport", [0x73F5C814]="sport", [0x42A1F3E5]="street"}},
    [modelKey("gresleyxt")] = {label="Durango SRT 392", prefix="durango_", startup=1.8, bands=bands(825,2175,3975,6075), level=.96,
        exhausts={}},
    [modelKey("pmp700")] = {label="300C 5.7", prefix="hemi300_", startup=1.8, bands=bands(750,1800,3975,5550), level=.96,
        exhausts={[0x779E60EF]="sport", [0x21A8361C]="sport"}},
    [modelKey("paragon")] = {label="Continental GT W12", prefix="w12_", startup=1.8, bands=bands(700,1950,3900,5650), level=.96,
        exhausts={[0x7EC20ACA]="sport", [0x881E1B3E]="sport", [0x07919A27]="street"}},
    [modelKey("cavalcade3")] = {label="Escalade ESV", prefix="esv_", startup=1.8, bands=bands(750,2100,3975,5550), level=.96,
        exhausts={[0xF30CD728]="sport", [0x3068D0FF]="sport", [0x2E29CEC1]="street"}},
    [modelKey("caracara4x4")] = {label="F150 Raptor 3.5", prefix="raptor_", startup=1.8, bands=bands(800,2500,4100,5600), level=.96,
        exhausts={[0xDEF7BA65]="sport", [0xB51766A5]="sport", [0x24E74617]="street", [0x466887FD]="street", [0x875109D1]="street"}},
    [modelKey("infernus2")] = {label="Diablo 5.7", prefix="diablo_", startup=1.8, bands=bands(1000,2400,4400,6900), level=.96,
        exhausts={[0xE3527878]="sport", [0x118152F1]="sport", [0x5E9EEE0F]="street"}},
    [modelKey("cheetah2")] = {label="F512 M", prefix="f512m_", startup=2.0, bands=bands(950,2400,4200,6500), level=.96,
        exhausts={[0x0A88A01B]="sport", [0x63B45061]="sport", [0x0BFF9FA1]="street"}},
    [modelKey("emerus")] = {label="McLaren Senna", prefix="senna_", startup=1.8, bands=bands(900,2550,4800,7575), level=.96,
        exhausts={[0x2D8AA6DA]="sport", [0xDB918529]="sport", [0x32F73513]="street"}},
    [modelKey("italirsx")] = {label="SF90 Stradale", prefix="sf90_", startup=1.8, bands=bands(900,2475,4500,6600), level=.96,
        exhausts={[0x428AF46A]="sport", [0x21673437]="sport", [0x3E5C6F51]="street"}},
    [modelKey("coquette")] = {label="C7 Stingray", prefix="c7_", startup=1.8, bands=bands(750,2175,4350,6150), level=.96,
        exhausts={[0x306FE740]="sport", [0x87AA94B0]="sport", [0x974133DD]="street"}},
    [modelKey("dominator7")] = {label="SVT Cobra R", prefix="cobrar_", startup=1.8, bands=bands(900,2325,4275,6150), level=.96,
        exhausts={[0x8F978932]="sport", [0xD91B1B50]="sport", [0x7E0A028F]="sport", [0xD73D34F4]="sport", [0xCC6F1F58]="street"}},
    [modelKey("schafter3")] = {label="E63 AMG W212", prefix="w212_", startup=1.8, bands=bands(900,2325,4200,6150), level=.96,
        exhausts={[0xCB0F8735]="sport", [0xCD2907C4]="sport", [0xAFFE4D73]="street"}},
    [modelKey("dubsta")] = {label="G63 AMG", prefix="g63_", startup=1.8, bands=bands(900,2475,4125,6000), level=.96,
        exhausts={[0xC0B88D8C]="sport", [0x4DD6A586]="sport", [0xE7A2655B]="street"}},
    [modelKey("astron")] = {label="Macan Turbo 2.9", prefix="macan_", startup=1.8, bands=bands(800,2300,4100,6500), level=.96,
        exhausts={[0xD4FFFC15]="sport", [0x43CBD763]="sport", [0x5619FBFF]="street"}},
    [modelKey("sultan")] = {label="IS300 2JZ-GE", prefix="is300_", startup=1.8, bands=bands(700,2600,4200,6300), level=.96,
        exhausts={[0xF849CE16]="sport", [0x450F1938]="sport", [0x50973278]="street"}},
    [modelKey("sentinelclassic2")] = {label="M3 E30 S14", prefix="e30_", startup=1.8, bands=bands(900,2400,4050,6450), level=.96,
        exhausts={[0xA6D500E0]="sport", [0xB1471B64]="sport", [0xE6EB834C]="street"}},
    [modelKey("futo")] = {label="AE86 4A-GE", prefix="ae86_", startup=1.8, bands=bands(900,2850,3900,7350), level=.96,
        exhausts={[0xCA817DD4]="sport", [0x89A5741D]="sport", [0xFFF1EEF1]="street"}},
    [modelKey("tailgater2")] = {label="RS3", prefix="rs3_", startup=1.8, bands=bands(840,2280,4320,6480), level=.96,
        exhausts={[0x19674A2B]="sport", [0x01320FB1]="sport", [0xC0169B37]="street"}},
    [modelKey("drafter")] = {label="RS5", prefix="rs5_", startup=1.6, bands=bands(800,2100,4300,6600), level=.96,
        exhausts={[0xE119469D]="sport", [0x21CF4808]="sport", [0x9FC8C311]="street"}},
    [modelKey("vstr")] = {label="CTS-V", prefix="ctsv_", startup=1.8, bands=bands(750,2175,4425,6150), level=.96,
        exhausts={[0x585F8F4A]="sport", [0xD2F45072]="sport", [0xA043E9F6]="street"}},
    [modelKey("jugular")] = {label="XE SV Project 8", prefix="project8_", startup=1.8, bands=bands(900,1875,4200,6450), level=.96,
        exhausts={[0xA5C11E66]="sport", [0x46F2524A]="sport", [0x5D677F34]="street"}},
    [modelKey("growler")] = {label="718 Cayman S", prefix="cayman_", startup=1.8, bands=bands(900,2700,4350,6600), level=.96,
        exhausts={[0xB613C3D8]="sport", [0x34CEB1BC]="sport", [0x50E6F638]="street"}},
    [modelKey("carbonizzare")] = {label="California 4.3", prefix="california_", startup=1.8, bands=bands(825,2100,4050,7500), level=.96,
        exhausts={[0x1366CCEC]="sport", [0xF107A16A]="sport", [0xE79D8E96]="street"}},
    [modelKey("elegy")] = {label="R32 GT-R", prefix="rb26_", fittedOnly=true, startup=1.8, bands=bands(900,2100,4700,7100), level=.96,
        exhausts={[0xBE21DA9C]="sport", [0xA2B823CD]="sport", [0x11B61978]="street"}},
    [modelKey("sugoi")] = {label="Civic Type R", prefix="fk8_", startup=1.6, bands=bands(900,2700,3900,6300), level=.96,
        exhausts={[0x0A11ABB8]="sport", [0xF9E68A3E]="sport", [0x9B71CC4A]="street"}},
    [modelKey("schafters")] = {label="E63 S", prefix="e63_", startup=1.9, bands=bands(900,2550,3825,6300), level=.96,
        exhausts={[0xA6B0504B]="sport", [0xAC0E5D3B]="sport", [0x91F6A7EC]="street"}},
    [modelKey("reblagts")] = {label="X5 M", prefix="x5m_", startup=2.0, bands=bands(750,2100,4425,6450), level=.96,
        exhausts={[0xE3014FE5]="sport", [0x2D6D65BC]="sport", [0x87AD9847]="street"}},
    [modelKey("banshee")] = {label="Viper", prefix="viper_", startup=1.8, bands=bands(780,1800,4200,6540), level=.96,
        exhausts={[0x5D4A0421]="sport", [0x9353FBB8]="sport", [0x2D0DAF2D]="street"}},
    [modelKey("vitello")] = {label="Aventador SV", prefix="aventador_", startup=2.2, bands=bands(1000,2300,4200,6850), level=.96,
        exhausts={[0xA8E77D6B]="sport", [0xCE0547AA]="sport", [0x18AE793F]="street"}},
    [modelKey("cypher")] = {label="M2", prefix="m2_", startup=2.0, bands=bands(900,2400,3900,6400), level=.96,
        exhausts={[0x8338A1AF]="sport", [0x376A0877]="sport", [0xB47B81B0]="street"}},
    [modelKey("vectre")] = {label="RC F", prefix="rcf_", startup=1.6, bands=bands(750,2175,3975,6900), level=.96,
        exhausts={[0x20E6FB6D]="sport", [0x47C0491F]="sport", [0x6C66158A]="street"}},
    [modelKey("tempesta")] = {label="Huracan", prefix="huracan_", startup=2.1, bands=bands(900,2400,3960,7860), level=.96,
        exhausts={[0x02B4739E]="sport", [0x064D0FA3]="sport", [0x148AAC1E]="street"}},
    [modelKey("toros")] = {label="Urus", prefix="urus_", startup=2.2, bands=bands(900,1950,3825,6000), level=.96,
        exhausts={[0x01E6A3BF]="sport", [0x347C86D6]="sport", [0x66C2EB62]="street"}},
    [modelKey("buffalo6")] = {label="Charger 392", prefix="charger_", startup=1.8, bands=bands(825,1950,3900,5400), level=.96,
        exhausts={[0xBDBABCBD]="sport", [0xB7DCB88D]="street"}},
    [modelKey("comet7")] = {label="Carrera S", startup=1.9, prefix="carrera_", bands=bands(850,2300,4200,6600), level=.96,
        exhausts={[0xCD4DC89F]="sport", [0xF2618D5E]="sport", [0x4B78B8B3]="street"}},
    [modelKey("dominator9")] = {label="Mustang GT", startup=1.8, prefix="gt_", bands=bands(870,2175,3900,6000), level=.96,
        exhausts={[0x66D9D9B5]="sport",[0x2B9E09E1]="sport",[0x78C1A42B]="street",[0xBB9829D7]="street"}},
    [modelKey("coquette4")] = {label="C8", startup=2.0, prefix="c8_", bands=bands(810,1800,3600,5400), level=.96,
        exhausts={[0x36E47B47]="sport",[0x357E30D2]="street"}},
    [modelKey("fr36")] = {label="FR36", startup=1.8, prefix="", bands=BANDS, exhausts=EXHAUST, level=1},
    [modelKey("gauntlet4")] = {label="Demon", startup=2.0, prefix="demon_", bands=bands(750,2100,3900,5400), level=.96,
        exhausts={[0x82409184]="sport",[0xE6345A8E]="sport",[0x13A1ACA5]="sport",
            [0xFDCA80F7]="sport",[0x24C64F26]="street"}},
    [modelKey("vigero3")] = {label="ZL1", startup=2.0, prefix="zl1_", camStage=3, camRPM=885, bands=bands(660,2100,3780,5700), level=.96,
        exhausts={[0x176E367A]="sport",[0x445A0F31]="sport",[0x214B411A]="sport",
            [0x37116CA6]="sport",[0x60793F79]="street"}},
}
local bindId, activeCar, activeSignature = nil, nil, nil
local candidateSignature, candidateSince = nil, 0
local currentCar, vehicle = nil, nil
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
local function motion(msg)
    if vise.events and vise.events.emit then
        pcall(vise.events.emit,"enginetone.motion",msg)
    end
end
local function stopMotor()
    if moving then motion("S") moving=false end
end
local function motor(car)
    local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",car)
    if type(speed)~="number" or speed~=speed or speed<=.12 or speed>160 then stopMotor() return end
    if ev<=3 and read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==false then stopMotor() return end
    local gas,brake=0,0
    if input and input.pad_axis then gas=input.pad_axis("RT") or 0 brake=input.pad_axis("LT") or 0 end
    if input and input.is_down then
        if input.is_down("W") then gas=1 end
        if input.is_down("S") then brake=1 end
    end
    local cabin=ev<=3 and read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b")==true
    motion(string.format("E%d %d %d %d %d",ev,math.floor(speed*50+.5),
        math.floor(math.clamp(gas,0,1)*100+.5),math.floor(math.clamp(brake,0,1)*100+.5),cabin and 1 or 0))
    moving=true
end
local function resetDelivery()
    if edge then pcall(audio.stop,edge) end
    edge, loadAt, peak, lastMS = nil,nil,0,0
end
local function delivery(car, rpm, ms, info, sig)
    if edge and now >= edgeEnd then edge = nil end
    if type(ms) ~= "number" or ms <= lastMS or ms-lastMS > 250 then resetDelivery() end
    if type(ms) ~= "number" then return end
    lastMS = ms
    if edge and audio.move then
        local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        if type(x)=="number" then pcall(audio.move,edge,x,y,z) end
    end
    if now < slowUntil or rpm < floorRPM or rpm > ceilingRPM or not input then loadAt,peak=nil,0 return end
    local gas = input.is_down and input.is_down("W") and 1 or (input.pad_axis and input.pad_axis("RT"))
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
    local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
    if type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
    local open=sig==info.doorKey
    local view=activeInside and not open and "in" or "out"
    local gain=info.gain*(open and .84 or sig==info.glassKey and .82 or activeInside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    local path="EngineToneAudio/"..accentPrefix..view.."_"..kind..".wav"
    local began=audioClock()
    local ok,id=pcall(audio.play_at,path,x,y,z,{volume=gain*(kind=="lift" and .56 or .46),near=CONFIG.near,far=CONFIG.far})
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
local function playStart(car, info, inside, sig)
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", car)
    if type(speed) ~= "number" or speed < 0 or speed > 1.5 then return end
    local x,y,z = read("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return end
    local open = sig == info.doorKey
    local view = inside and not open and "in" or "out"
    local gain = info.gain * (open and .84 or sig == info.glassKey and .82 or inside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    local path = "EngineToneAudio/" .. vehicle.prefix .. info.exhaust .. "_" .. view .. "_start.wav"
    local began = audioClock and audioClock()
    local ok,id = pcall(audio.play_at, path, x,y,z, {volume=gain, near=CONFIG.near, far=CONFIG.far})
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
    currentCar, vehicle, profile = nil, nil, nil
    cabinAt, doorOpen, seenGlass, glassGap = 0, false, false, false
    candidateSignature = nil
    scanAt, partsAt, retryAt, failed = 0, 0, 0, 0
end
local function item(car, slot)
    local v = read("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)
    return type(v) == "number" and v or 0
end
local function parts(car)
    local engine = item(car, 0x1324C9DA)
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
    if induction == 0x03B0DBD7 then gain *= 0.92 end
    local tag = string.format("%08X/%08X/%08X/%08X/%08X/%08X", engine, body, performance, induction, intake, tune)
    if profile and profile.tag == tag then return profile end
    if not vehicle.fittedOnly and vehicle.prefix ~= "" and stage >= 3 and exhaust == "stock" then
        exhaust = "sport"
        gain *= CONFIG.exhaustGain.sport
    end
    log(string.format("%s parts %s | stage %d, tone %s",vehicle.label,tag,stage,exhaust))
    -- An intake, tune or tip change that leaves the same audio should not restart the loops.
    local mix = string.format("%s/%d/%.6f",exhaust,stage,gain)
    return {exhaust = exhaust, gain = gain, tag = tag, stage = stage,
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
local function start(car, info, inside, signature)
    local open = signature == info.doorKey
    local glass = signature == info.glassKey
    local perspective = inside and not open and "in" or "out"
    local loops = {}
    -- Only an engine upgrade selects the alternate idle. No extra voices.
    local cammed = vehicle.camStage and info.stage >= vehicle.camStage
    for _, band in ipairs(vehicle.bands) do
        local alternate = cammed and band.name == "idle"
        -- The shift renderer keeps the original mid WAV. Select running
        -- variants only at bind time, with no extra voices or tick callbacks.
        local suffix = alternate and "cam" or band.name
        if vehicle.prefix == "huracan_" or vehicle.prefix == "aventador_" then
            if band.name == "low" then suffix = "road"
            elseif band.name == "mid" then suffix = "load"
            elseif band.name == "high" then suffix = "rev" end
        elseif perspective == "out" and band.name == "mid" then
            suffix = "drive"
        end
        loops[#loops + 1] = {
            path = "EngineToneAudio/" .. vehicle.prefix .. info.exhaust .. "_" .. perspective .. "_" .. suffix .. ".wav",
            rpm = alternate and vehicle.camRPM or band.rpm,
        }
    end
    local gain = info.gain * (open and 0.84 or glass and 0.82 or inside and (vehicle.openAir and .94 or CONFIG.insideGain) or CONFIG.outsideGain)
    unbind()
    if pendingStop then return end
    local began = audioClock and audioClock()
    local ok, id = pcall(audio.engine_bind, car, {
        loops = loops, throttle_control = GAS_CONTROL,
        volume = gain, near = CONFIG.near, far = CONFIG.far,
    })
    if not ok or type(id) ~= "number" then
        failed += 1
        retryAt = now + 3
        log(string.format("engine binding failed for %s %s %s (%d/3). Check full base audio plus updates, including %s. VISE: %s",vehicle.label,perspective,info.exhaust,failed,loops[1].path,tostring(id):sub(1,120)))
        return
    end
    local ms = began and (audioClock() - began) * 1000 or nil
    bindId, activeCar, activeSignature, failed = id, car, signature, 0
    activeInside = inside
    local view = open and "in-door" or glass and "in-glass" or perspective
    log(string.format("bound %s, %s %s, stage %d, gain %.3f%s",vehicle.label,view,info.exhaust,info.stage,gain,cammed and ", cam idle" or "") .. (ms and string.format(", bind %.3f ms", ms) or ""))
end
if not CONFIG.enabled or type(audio) ~= "table" or type(audio.engine_bind) ~= "function" or type(audio.engine_unbind) ~= "function" then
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
if vise.events and vise.events.on and vise.events.emit then
    vise.events.on("redline.options",function(bits)
        if type(bits)~="string" or #bits~=17 or bits:find("[^01]") then return end
        local function enabled(i) return bits:sub(i,i)=="1" end
        suiteIce,suiteStart,suiteEdge,suiteEv=enabled(6),enabled(7),enabled(8),enabled(9)
        if not suiteIce and vehicle then unbind() end
        if not suiteStart then cancelStart() end
        if not suiteEdge then resetDelivery() end
        if not suiteEv then stopMotor() end
    end)
    pcall(vise.events.emit,"redline.request",true)
end
vise.on_unload(function()
    clear()
    if pendingStop then releaseLoop(pendingStop) end
end)
-- Catch the pause input before the host suspends ticks. Never consume it.
local function pauseEdge()
    return (input.just_pressed and input.just_pressed("ESCAPE"))
        or (input.pad_just_pressed and input.pad_just_pressed("START"))
end
local function suspend()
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
    if (bindId ~= nil or startVoice or armed or moving) and input then
        local ok, pressed = pcall(pauseEdge)
        if ok and pressed then suspend() return end
    end
    if not (suiteIce or suiteStart or suiteEv) then return end
    now += math.min(dt, 1)
    if dt > 0.50 or not native.available() then clear() return end
    if now < scanAt then return end
    scanAt = now + 0.10
    local ped = read("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then if currentCar ~= nil then clear() end return end
    local car = read("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not valid(car) or read(SEAT, "h,i32->h", car, -1) ~= ped then
        if currentCar ~= nil then clear() end
        return
    end
    if car ~= currentCar then
        clear()
        currentCar = car
        local model = read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
        vehicle = type(model) == "string" and models[string.upper(model)] or nil
        ev=type(model)=="string" and electric[string.upper(model)] or nil
        if vehicle then
            setupDelivery()
            motion("W"..tostring(warmIndex[vehicle.prefix]))
        elseif ev then
            log("electric route "..tostring(ev).." selected")
        end
        partsAt = 0
    end
    if not vehicle and not ev then return end
    if ev and not suiteEv then return end
    if vehicle and not suiteIce and not suiteStart then return end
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
    if type(rpm) ~= "number" or rpm > 20000 or faded == true or now - timerAt >= 0.10 then
        cancelStart()
        unbind()
        candidateSignature = nil
        return
    end
    local ignition = false
    if vehicle.startup and suiteStart then
        if startVoice then
            if now >= startEnd then
                startVoice = nil
            elseif audio.move then
                local x,y,z = read("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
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
    local inside = read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b") == true
    if not inside then cabinAt = 0 end
    local sig = inside and cabinKey(car, profile) or profile.outsideKey
    if ignition and not pendingStop then playStart(car, profile, inside, sig) end
    if not suiteIce then return end
    if activeCar == car and activeSignature == sig and bindId ~= nil then
        candidateSignature = nil
        if audioClock and not startVoice and (now>=slowUntil or edge) then
            if suiteEdge then delivery(car,rpm,gameTime,profile,sig) end
        end
        if reportAt == nil then
            reportAt = now + 15
        elseif now >= reportAt then
            reportAt = now + 60
            pcall(reportCost)
        end
        return
    end
    if candidateSignature ~= sig then candidateSignature, candidateSince = sig, now end
    -- One confirming scan for the camera. Require a second cabin sample
    -- for doors and glass, without extra voices during either transition.
    local delay = 0.18
    if activeInside ~= nil and inside ~= activeInside then delay = 0.09
    elseif inside and activeInside and (sig == profile.doorKey or sig == profile.glassKey
        or activeSignature == profile.doorKey or activeSignature == profile.glassKey) then delay = 0.30 end
    if resumeSignature then
        if sig==resumeSignature and resumeCar==car then delay=0 end
        resumeSignature=nil
    end
    if now - candidateSince < delay or now < retryAt or failed >= 3 then return end
    start(car, profile, inside, sig)
end)
log("0.24.0-suite.5 ready; 149 combustion, 8 electric routes; FR36, Demon, ZL1, Mustang GT, C8, Charger 392, Carrera S, M2, RC F, Huracan, Urus, R32 GT-R, Civic Type R, E63 S, X5 M, Viper, Aventador SV, RS3, RS5, CTS-V, Project 8, Cayman S, California, W212 E63, G63, Macan Turbo, IS300, E30 M3, AE86, Diablo, F512 M, Senna, SF90, C7, Cobra R, M6, Durango, 300C, Continental GT, Escalade ESV, Raptor, Eclipse, Aristo, S197, Carrera 3.2, Cullinan, A7, Zerouno, P530, Navigator L, Suburban, LTZ, Tundra, Silverado, Ram 1500, Wrangler JK, Charger RT, Divo W16, Dawn V12, GLS 550, Range Rover Sport 5.0, Impala SS LT1, Mustang 289, Sting Ray 327, Challenger 440, Accord J35, Bronco 2.7, Crown Victoria 4.6, Durango 5.9, RAV4 2.5, Daytona Coupe 289, Expedition 3.5, Taurus 3.5, Explorer Sport 3.5, Sport Trac 4.6, Crown Victoria 98, Nova 350, C10 350, Ram 5.9, C20 454, Explorer XLT 4.0, Crown Victoria 272, Panigale V4, Ninja ZX10R, Road King 107, YZ450F, Raptor 700, WR450F, Cummins 6.7, Power Stroke 6.7, Firebird 400, Trans Am 305, Chevelle 350, El Camino 350, 442 400, Javelin 401, Riviera 425, Continental 430, K10 350, Hilux 22R, Q45 VK45DE, Eclipse GT 6G75, Patrol TB42, F100 Y-block 272, Camry 3.0 1MZ-FE, Mark VIII 4.6, Reatta 3800, Seville STS 4.6, Ranchero 351C, F250 390 FE, Ranger 2.3, Eldorado 390, Eldorado 425, Fleetwood HT4100, Malibu 305, Express 5.7, CRX Si 1.5, Ram 5.9 12V, Sonic 1.4T, Jetta 1.4 TSI, Caravan 3.6, Skylark 3300, Impala 305, Scrambler 258, Cummins 5.9 CR, S10 2.8, Econoline 5.4, Express 6.0, Transit 3.5 EB, R nineT boxer, Mercury flathead, Deuce flathead, Comet 170, Bronco 302, H1 6.2 diesel, Baja 1600, Regal 2.0T, Kingswood 400, Stratus 2.7, Tradesman 318, Maxi 360, Cougar 289, F650 6.7, F250 6.7, Crew Chief 3.6, Transit 3.7, Buggy 1600, Mustang Baja 289, Southwind 454")
