-- Redline Automotive Overhaul road.8 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline suite road.8 only
-- Overrun 2.7 | Aggressive downshifts, anti-lag, pops and flames | VISE 0.9.7, game build 1.0.2.1
-- Fit the top exhaust from one of this car's shops and it pops with its own engine: when you lift,
-- on upshifts and downshifts, on the limiter, and with a few stray shots as the revs fall.
-- The engine upgrade sets how hard. Traffic follows the same rules. Saving this file reloads it in game.

---------------------------------------------------------------- settings
-- Spool adds a rev-match blip only while the driver has the same top
-- exhaust required for pops. Engine tone and passive burble stay independent.
local AGGRESSIVE_DOWNSHIFTS = false -- Suite option 5 explicitly arms blips.
local YOUR_VOLUME = 1.0                       -- everything on your car. 0.8 = quieter. Over 1 starts to distort
local TRAFFIC_LEVEL = -8                      -- traffic pops against yours, in dB, at 15 m. -5 = louder, -11 = quieter
local TRAFFIC_FADE = 3.5                      -- dB lost each time the distance doubles. Lower = carries further
local KIND_VOLUME = { s = 0.60, d = 0.75, m = 0.80, l = 0.84, r = 0.72 } -- single, double, burst, big-flame burst, launch run
-- The rare big flame needs high revs and a hot exhaust (a few seconds of hard driving), then a full lift.
local LOUD_AT = 0.70                          -- lower = big flames come easier (0 to 1)
local LOUD_GAP = 14                           -- seconds between big flames at least
local POP_RATE = 1.0                          -- how often it pops. 0.5 = rarer still, 1.5 = busier
local QUIET = 2.2                             -- seconds of silence before a smaller pop can follow another
local MIN_REVS = 0.55                         -- no pops on lifting below this share of the rev range
local PUNCH = { 0.55, 0.65, 0.80, 0.90, 1.0 } -- how hard it pops: stock, stage 1, 2, 3, 4
local LAUNCH_POPS = true                      -- hold brake + handbrake + throttle while stopped for rapid pops
local mine={}
mine.MAP="Street" -- Quiet, Street, Race or Show
mine.MAPS={} -- Optional per-model override keyed by the uppercase model ID in vise.log.
mine.NITROUS=true -- follows Exhaust burble for audio and Exhaust flames for visuals
mine.TIP_FLASH=true
mine.flow=false
mine.lastNOS=0
mine.nosCheck=0
mine.nosAllowed=false
mine.nosSound=true
mine.nosTint={.23,.32,1}
mine.colors={
 [0x5760579B]={.22,.47,1}, [0xAC33F140]={.22,.91,1}, [0x1F7C6F61]={.16,1,.20},
 [0x7DA6AC13]={1,.08,.44}, [0x9C6DDE50]={.56,1,.11}, [0x1B921E98]={1,.40,.63},
 [0x4B04CC43]={.64,.22,1}, [0x8C94AD51]={1,.10,.03}, [0xB7A8AECB]={.45,.19,1},
 [0xD680EFA0]={1,1,1}, [0xF8CCC62D]={1,.84,.06},
}
-- Optional extras. Affect only player flames and the loudest nearby player lift-offs.
mine.CUSTOM_FLAME_TINT = nil -- nil keeps the game colour. Example RGB {1.0, 0.35, 0.12}
mine.PLAYER_FLAME_SIZE = 1.0 -- 0.5 to 1.25, still subject to automatic cost reduction
mine.PARKED_ALARMS = false -- Show only. Audible player pops or sustained loud stationary revs.
local bigFlames=true
local FLAMES = true
local FLAME_SIZE = { 2, 3.5, 7, 10.5, 14 }    -- the rare big flame: stock, stage 1, 2, 3, 4
local FLAME_SHARE = { d = 0.20, m = 0.33, l = 1, r = 0.24 } -- everyday pops only get a small one
local FLAMES_PER = { d = 1, m = 1, l = 2, r = 1 }
local FLAME_COST_LIMIT = 0.12                 -- flames shrink if a big one slows frames by more than 12%
local REV_BATTLES = false -- Show call and response. No contest, UI or traffic tasks.
local TRAFFIC = true
local TRAFFIC_RANGE = 280                     -- metres you can hear a tuned car from
local STREET_CARS = 0                         -- share of sporty traffic that pops without the part. 0 = part only

---------------------------------------------------------------- parts (from the game's part files)
-- The letter is the car's voice: a = turbo four, b = six, c = V8 and trucks. Change one to taste.
-- Exhaust tone only for the six paired bikes/quads and two diesel pickups.
local TOP_EXHAUST = {
    -- Additional end-of-list options for separate shop inventories.
    [0xA92DB504] = "a", -- akane
    [0x69EBB7F4] = "c", -- allander
    [0xE04C68F4] = "b", -- animus
    [0xD4FFFC15] = "c", -- astron
    [0xFE26AD38] = "c", -- baller2
    [0x39D8CBC9] = "c", -- baller8
    [0x5D4A0421] = "c", -- banshee
    [0x5F697455] = "c", -- bison
    [0x31B49FD0] = "c", -- bison1800
    [0x82659580] = "c", -- bison900
    [0xA205D912] = "a", -- blista2
    [0x5E9372DB] = "c", -- bobcatxl
    [0x1AA5D771] = "a", -- bogan
    [0x28732DED] = "c", -- buccaneer
    [0x359FF03F] = "c", -- buffalo
    [0xBDBABCBD] = "c", -- buffalo6
    [0x24E74617] = "c", -- caracara4x4
    [0x1366CCEC] = "c", -- carbonizzare
    [0xF30CD728] = "c", -- cavalcade3
    [0x0A88A01B] = "c", -- cheetah2
    [0xCD4DC89F] = "b", -- comet7
    [0x1D447A70] = "b", -- cometretro
    [0x61A74732] = "c", -- contender
    [0x306FE740] = "c", -- coquette
    [0x98E8E333] = "c", -- coquette2
    [0x36E47B47] = "c", -- coquette4
    [0xB6BCB656] = "c", -- crawler
    [0x8338A1AF] = "b", -- cypher
    [0xBE68C91A] = "c", -- declasse500
    [0x67A1887E] = "c", -- deviant
    [0xEF208045] = "c", -- dominator
    [0xD91B1B50] = "c", -- dominator7
    [0x0E19A2D6] = "c", -- dominator9
    [0x4D60EA01] = "c", -- dominatorbuggy
    [0x45445C1D] = "c", -- dominatorclassic
    [0xE119469D] = "b", -- drafter
    [0xC0B88D8C] = "c", -- dubsta
    [0xA2B823CD] = "b", -- elegy
    [0x2D8AA6DA] = "b", -- emerus
    [0xE3C4A59C] = "a", -- feroci
    [0x5B52408D] = "b", -- fr36
    [0x064F7647] = "b", -- furia
    [0xCA817DD4] = "a", -- futo
    [0xE6345A8E] = "c", -- gauntlet4
    [0x50F9DFA9] = "c", -- gauntlet5
    [0xCCD4D9B2] = "c", -- granger3600lx
    [0xF8B9712B] = "a", -- greta
    [0xB613C3D8] = "b", -- growler
    [0xCCBF4AFD] = "c", -- hermes
    [0x2B9E9907] = "c", -- impaler5
    [0xE3527878] = "c", -- infernus2
    [0x5D589B43] = "a", -- intruder
    [0x428AF46A] = "b", -- italirsx
    [0x1087B4F3] = "c", -- jubilee
    [0xA5C11E66] = "b", -- jugular
    [0x4F97A468] = "c", -- kamacho
    [0x520877B6] = "c", -- landstalker2
    [0x9F077CA9] = "c", -- lowline
    [0xE54FCD92] = "c", -- montagne
    [0x252D0337] = "c", -- montagnepu
    [0x7EC20ACA] = "b", -- paragon
    [0xD25F8850] = "c", -- parkland
    [0xAE4FA98B] = "a", -- penumbra
    [0x4E0CDD8D] = "a", -- penumbraff
    [0xEFE46F97] = "c", -- phoenix
    [0xC13794B6] = "c", -- picador
    [0x2FBC6340] = "c", -- rancher
    [0x253042E0] = "c", -- rebel
    [0xE3014FE5] = "c", -- reblagts
    [0xBB214549] = "c", -- reclaimer
    [0x6D151BF8] = "c", -- reclaimerclassic
    [0xD69196A2] = "c", -- riata
    [0x0244DF78] = "c", -- ruiner
    [0xC439D30D] = "c", -- sandking_4dr
    [0xCB0F8735] = "c", -- schafter3
    [0xA6B0504B] = "b", -- schafters
    [0xA6D500E0] = "b", -- sentinelclassic2
    [0xF7DEAF73] = "c", -- slamvan
    [0xFD3EC047] = "c", -- stallion
    [0x5D78F810] = "c", -- stanierg2
    [0x0A11ABB8] = "a", -- sugoi
    [0xF849CE16] = "a", -- sultan
    [0x19674A2B] = "b", -- tailgater2
    [0x02B4739E] = "c", -- tempesta
    [0x01E6A3BF] = "c", -- toros
    [0x322313C3] = "c", -- transgressor
    [0x649F3B76] = "c", -- tulip2
    [0x4BAC3160] = "c", -- vamos
    [0x47C0491F] = "b", -- vectre
    [0x445A0F31] = "c", -- vigero3
    [0xA8E77D6B] = "c", -- vitello
    [0x585F8F4A] = "b", -- vstr
    [0xF7991FFA] = "c", -- walton
    [0x63EA84F4] = "c", -- windsor2
    [0xBBF35672] = "c", -- xls
    [0xEC629809] = "c", -- yosemite
    [0x2E979B39] = "c", -- yosemite1500
    [0x8D587899] = "b", -- zion2
    [0x5778F91C] = "a", -- Akane: Tuner Exhaust
    [0x53EC88C2] = "c", -- Allander: Large Bore Oval Exhausts
    [0x2B8B99DA] = "b", -- Animus: Dual Exit Tuner Exhaust
    [0xBD66C6A0] = "a", -- Aphid: Short Stub Exhaust
    [0x6391CD2F] = "c", -- '93 Arcturus: Stadium Exit Pipes
    [0x66B58BB0] = "a", -- Asterope GZ: Street Small Bore Exhaust
    [0x5619FBFF] = "c", -- Astron: Perforated Tips
    [0x596714DA] = "a", -- Avarus: Twin Trumpet Chopper Exhausts
    [0xED1E0D77] = "c", -- Baller: Perforated Tips
    [0x6DFCB0B8] = "c", -- Baller ST-D: Carbon Wrapped Double Exit Exhausts
    [0x2D0DAF2D] = "c", -- Banshee: Perforated Tips
    [0x2C6A0D8B] = "c", -- Bison: Large Bore Exhaust
    [0x8252C247] = "c", -- Bison 1800: Large Bore Exhaust
    [0x71F4F34F] = "c", -- '95 Bison 900: Rectangular Exhaust
    [0xA385D9AE] = "a", -- '85 Blista: Dual Exit Tuner Exhaust
    [0x0146329A] = "c", -- '84 Bobcat XL: Rectangular Exhaust
    [0xA96BC468] = "a", -- Bogan: Tuner Exhaust
    [0x0025DEA7] = "c", -- '65 Buccaneer: Perforated Muscle Pipes
    [0xDD534707] = "c", -- Police Buffalo: Tuner Exhaust
    [0x0D28E324] = "c", -- '19 Buffalo: Tuner Exhaust
    [0x875109D1] = "c", -- Caracara 4x4: Square Exhaust
    [0xE79D8E96] = "c", -- Carbonizzare: Perforated Tips
    [0x2E29CEC1] = "c", -- Cavalcade XL: Rugged Exhausts
    [0xF3887B25] = "c", -- Chavos XS: Dual Square Exhausts
    [0x0BFF9FA1] = "c", -- '95 Cheetah: Premium Exhaust
    [0x384850AF] = "c", -- '65 Chino: Dual Exit Muscle Pipes
    [0x56195B1A] = "a", -- '72 Cliffhanger: Short Stub Exhaust
    [0x4B78B8B3] = "b", -- Comet S2: Large Bore Oval Exhausts
    [0x15090429] = "b", -- '88 Comet: Premium Exhaust
    [0x35B07019] = "c", -- Contender: Dual Exhausts
    [0x974133DD] = "c", -- Coquette: Perforated Tips
    [0x9D156C90] = "c", -- '64 Coquette: Dual Perforated Muscle Pipes
    [0x357E30D2] = "c", -- Coquette D10: Rugged Exhausts
    [0x1555F4DF] = "c", -- '82 Crawler: Rectangular Exhaust
    [0xB47B81B0] = "b", -- Cypher: Carbon Wrapped Infinity Exhaust
    [0x8E9DEACD] = "c", -- '55 Bobcat 500: Simple Side Pipes
    [0xC8FB7A5A] = "c", -- '59 Devanity: Stadium Exit Pipes
    [0xEC191043] = "c", -- '72 Deviant: Perforated Muscle Pipes
    [0x53AE51E1] = "c", -- Dominator: Square Side Facing Exhausts
    [0xCC6F1F58] = "c", -- Dominator ASP: Simple Side Pipes
    [0x78C1A42B] = "c", -- Dominator GT: Triple Side Facing Exhausts
    [0x1101F220] = "c", -- '67 Dominator Buggy: Dual Exhausts
    [0xEE793AFF] = "c", -- '65 Dominator: Dual Perforated Muscle Pipes
    [0x9DFF8706] = "c", -- Dorado '00: Square Exhaust
    [0x16D4D3EC] = "a", -- '03 Double-T: Custom Silencer
    [0x9FC8C311] = "b", -- 8F Drafter: Carbon Wrapped Tips
    [0xE7A2655B] = "c", -- Dubsta: Rugged Exhausts
    [0x11B61978] = "b", -- '90 Elegy: Tuner Exhaust
    [0x32F73513] = "b", -- Emerus: Infinity Exhausts
    [0x6EE186B9] = "c", -- '85 Emperor: Downfacing Single Pipes
    [0xFEEEB7F3] = "a", -- '72 Enduro: Short Stub Exhaust
    [0x8E7CB0E1] = "a", -- Esskey: Welded Silencer
    [0x1705A513] = "a", -- FCR 1000: Standard Exhaust
    [0xF8B1AE65] = "a", -- '98 Feroci: Tuner Exhaust
    [0xA88C59EC] = "b", -- FR36: Street Exhaust
    [0x537313DD] = "b", -- Furia: Perforated Tips
    [0xFFF1EEF1] = "a", -- '85 Futo: Street Exhaust
    [0x3F1FE7E2] = "c", -- '70 Ganado: Dual Perforated Muscle Pipes
    [0x24C64F26] = "c", -- Gauntlet Hellfire: Square Side Facing Exhausts
    [0x6CCB9738] = "c", -- '69 Gauntlet Custom: Perforated Muscle Pipes
    [0xB5B47EC8] = "c", -- Granger: Dual Exhausts
    [0xC0F0200E] = "c", -- Granger 3600LX: Rugged Exhausts
    [0x27474F6E] = "a", -- Greta: Tuner Exhaust
    [0x946EC7AC] = "c", -- '92 Grouse: Sport Stadium Exhaust
    [0x50E6F638] = "b", -- Growler: Large Bore Oval Exhausts
    [0x2A216184] = "c", -- '95 Hellion: Rectangular Exhaust
    [0xFF78AF03] = "c", -- '50 Hermes: Simple Side Pipes
    [0x56ECCB6A] = "c", -- '32 Hustler: Stadium Exit Pipes
    [0xD399EA0F] = "c", -- '95 Impaler SZ: Classic Muscle Pipes
    [0x7228CA5D] = "c", -- '80 Impaler: Dual Square Exit Exhausts
    [0x5E9EEE0F] = "c", -- '96 Infernus: Premium Exhaust
    [0x6E99BB51] = "a", -- Intruder: Dual Exit Oval Exhausts
    [0x3E5C6F51] = "b", -- Itali RSX: Dual Exit Oval Exhausts
    [0x85B79781] = "c", -- Jubilee: Carbon Wrapped Double Exit Exhausts
    [0x5D677F34] = "b", -- Jugular: Perforated Tips
    [0xE9491739] = "c", -- Kamacho: Dual Exhausts
    [0x6E38AC9E] = "c", -- Landstalker XL: Rugged Exhausts
    [0xC7AA7903] = "a", -- '90 Lasso: Sport Stadium Exhaust
    [0x945B9E08] = "a", -- Lectro: Dual Short Silencers
    [0xB26FA5B5] = "c", -- Police Lowline: Tuner Exhaust
    [0x755B506F] = "c", -- '64 Mamba GT: Welded Twin Pipe Exhaust
    [0x2B352EFF] = "c", -- '77 Manana: Dual Exit Muscle Pipes
    [0x3BABF2D4] = "c", -- '20 Impaler: Downwards Facing Exhausts
    [0xA7A639B8] = "c", -- Mesa: Dual Exhausts
    [0xC9CC19F7] = "c", -- Police Montagne: Rugged Exhausts
    [0x591DEC38] = "c", -- Montagne Pickup: Dual Exhausts
    [0x977A8450] = "c", -- Montagne XL: Square Exhaust
    [0x4C2EF378] = "a", -- Nightblade: Custom Short Pipes
    [0x25415906] = "a", -- Nimbe: Small Bore Conical Silencer
    [0x07919A27] = "b", -- Paragon: Perforated Tips
    [0xE4C4ABF2] = "c", -- '71 Parkland: Simple Side Pipes
    [0x0171520D] = "a", -- Penumbra: Dual Exit Tuner Exhaust
    [0x88B0D6E8] = "a", -- '97 Penumbra FF: Tuner Exhaust
    [0xCCFC9FC4] = "c", -- '77 Phoenix: Perforated Muscle Pipes
    [0xC66FC71B] = "c", -- '72 Picador: Perforated Muscle Pipes
    [0x21A8361C] = "c", -- PMP 700: Dual Square Exhausts
    [0x89054272] = "a", -- Primo: Street Small Bore Exhaust
    [0x70AE2ECD] = "a", -- Ragno: Small Bore Conical Silencer
    [0x55BE308F] = "c", -- '86 Rancher: Oval Exhaust
    [0xC69706BF] = "c", -- '84 Rebel: Rectangular Exhaust
    [0x87AD9847] = "c", -- Rebla GTS: Large Bore Oval Exhausts
    [0x87D15D8A] = "c", -- Reclaimer: Dual Exhausts
    [0xF475AE37] = "c", -- '70 Reclaimer: Rectangular Exhaust
    [0x5A17B730] = "c", -- Riata: Rectangular Exhaust
    [0xD6439833] = "c", -- '70 Riata: Downward Facing Exhaust
    [0x4946ED83] = "c", -- '82 Ruiner: Simple Side Pipes
    [0x30CAD5A6] = "c", -- Sandking XL: Large Bore Exhaust
    [0xAFFE4D73] = "c", -- Schafter V12: Rugged Exhausts
    [0x91F6A7EC] = "b", -- Schafter S: Carbon Wrapped Double Exit Exhausts
    [0xE6EB834C] = "b", -- '85 Sentinel: Tuner Exhaust
    [0x34C6F17C] = "a", -- SFB 1000: Medium Stub Silencer
    [0xD2F6E6C4] = "c", -- '56 Slamvan: Simple Side Pipes
    [0x23780BC1] = "c", -- '68 Stallion: Perforated Muscle Pipes
    [0x29C8C844] = "c", -- '55 Stanier: Angled Pipes
    [0x4BE0D174] = "c", -- Stanier G2 Taxi: Triple Side Facing Exhausts
    [0x9B71CC4A] = "a", -- Sugoi: Infinity Exhausts
    [0x50973278] = "a", -- Sultan: Street Exhaust
    [0xDF74583E] = "c", -- '61 Sungrazer: Dual Exit Muscle Pipes
    [0xC0169B37] = "b", -- Tailgater S: Large Bore Oval Exhausts
    [0x148AAC1E] = "c", -- Tempesta: Perforated Tips
    [0x66C2EB62] = "c", -- Toros: Perforated Tips
    [0x9995E3DF] = "c", -- '67 Transgressor: Dual Perforated Muscle Pipes
    [0x3FDC7C1E] = "c", -- '72 Tulip: Perforated Muscle Pipes
    [0x46B280BD] = "c", -- '78 Tulip M-100: Simple Side Pipes
    [0xE554ED10] = "c", -- '74 Vamos: Perforated Muscle Pipes
    [0x6C66158A] = "b", -- Vectre: Street Exhaust
    [0x60793F79] = "c", -- Vigero ZX: Triple Side Facing Exhausts
    [0x18AE793F] = "c", -- Vitello: Premium Exhaust
    [0xA043E9F6] = "b", -- V-STR: Dual Exit Oval Exhausts
    [0x2D960B07] = "c", -- '81 Walton: Square Exhaust
    [0x6DB7D8DD] = "a", -- Transient: Oval Exhausts
    [0xC4194C80] = "c", -- Windsor Drop: Dual Exit Oval Exhausts
    [0x0620FA5E] = "c", -- '85 Woodland: Downfacing Single Pipes
    [0x3B21C639] = "c", -- XLS: Rugged Exhausts
    [0x713F5FA5] = "c", -- '67 Yosemite: Simple Side Pipes
    [0xC72B5252] = "c", -- Yosemite 1500: Square Exhaust
    [0x73F5C814] = "b", -- APOC: Street Exhaust
    [0x5C2CDA20] = "a", -- Zombie Bobber: Twin Trumpet Chopper Exhausts
    -- classics with a second exhaust line: the top of that line counts too
    [0xD888195C] = "c", -- '70 Ganado: Dual Exit Muscle Pipes
    [0x2DB7D675] = "c", -- '72 Tulip: Dual Exit Muscle Pipes
    [0xAC1FF3A9] = "c", -- '67 Dominator Buggy: Dual Exit Muscle Pipes
    [0x976B2DEB] = "c", -- '32 Hustler: Classic Muscle Exhaust
}
local EXHAUST_MODEL = {
    [0xA92DB504] = "0X81C17FD1616D25F4", -- vise-validate: model-hash akane
    [0x5778F91C] = "0X81C17FD1616D25F4", -- vise-validate: model-hash akane
    [0x69EBB7F4] = "0XF6A2671DB763F034", -- vise-validate: model-hash allander
    [0x53EC88C2] = "0XF6A2671DB763F034", -- vise-validate: model-hash allander
    [0xE04C68F4] = "0XDA58F0E6EFC40711", -- vise-validate: model-hash animus
    [0x2B8B99DA] = "0XDA58F0E6EFC40711", -- vise-validate: model-hash animus
    [0xBD66C6A0] = "0X64C00B97DCD65192", -- vise-validate: model-hash aphid
    [0x6391CD2F] = "0X6CA96923A869BA29", -- vise-validate: model-hash arcturus
    [0x66B58BB0] = "0X3E06C57806FDECD2", -- vise-validate: model-hash asterope2
    [0xD4FFFC15] = "0X233129AD7F008CCF", -- vise-validate: model-hash astron
    [0x5619FBFF] = "0X233129AD7F008CCF", -- vise-validate: model-hash astron
    [0x596714DA] = "0X94A0AD092C470C9D", -- vise-validate: model-hash avarus
    [0xFE26AD38] = "0XAC66DA55BED1EB5F", -- vise-validate: model-hash baller2
    [0xED1E0D77] = "0XAC66DA55BED1EB5F", -- vise-validate: model-hash baller2
    [0x39D8CBC9] = "0X40992EE4E6B8203D", -- vise-validate: model-hash baller8
    [0x6DFCB0B8] = "0X40992EE4E6B8203D", -- vise-validate: model-hash baller8
    [0x5D4A0421] = "0X4892BE1F9E76DE37", -- vise-validate: model-hash banshee
    [0x2D0DAF2D] = "0X4892BE1F9E76DE37", -- vise-validate: model-hash banshee
    [0x5F697455] = "0X81BDC927EE9C8D03", -- vise-validate: model-hash bison
    [0x2C6A0D8B] = "0X81BDC927EE9C8D03", -- vise-validate: model-hash bison
    [0x31B49FD0] = "0X090032E09079F6FE", -- vise-validate: model-hash bison1800
    [0x8252C247] = "0X090032E09079F6FE", -- vise-validate: model-hash bison1800
    [0x82659580] = "0X9F29DF31FB88898F", -- vise-validate: model-hash bison900
    [0x71F4F34F] = "0X9F29DF31FB88898F", -- vise-validate: model-hash bison900
    [0xA205D912] = "0X2C2AED8CDC208C27", -- vise-validate: model-hash blista2
    [0xA385D9AE] = "0X2C2AED8CDC208C27", -- vise-validate: model-hash blista2
    [0x5E9372DB] = "0X5003005B5D442414", -- vise-validate: model-hash bobcatxl
    [0x0146329A] = "0X5003005B5D442414", -- vise-validate: model-hash bobcatxl
    [0x1AA5D771] = "0XF2AE22B4FF884488", -- vise-validate: model-hash bogan
    [0xA96BC468] = "0XF2AE22B4FF884488", -- vise-validate: model-hash bogan
    [0x28732DED] = "0X5E9E7A5F19DC7A1A", -- vise-validate: model-hash buccaneer
    [0x0025DEA7] = "0X5E9E7A5F19DC7A1A", -- vise-validate: model-hash buccaneer
    [0x359FF03F] = "0X4A107770FE63D53A", -- vise-validate: model-hash buffalo
    [0xDD534707] = "0X4A107770FE63D53A", -- vise-validate: model-hash buffalo
    [0xBDBABCBD] = "0X006FB8715D528CAE", -- vise-validate: model-hash buffalo6
    [0x0D28E324] = "0X006FB8715D528CAE", -- vise-validate: model-hash buffalo6
    [0x24E74617] = "0X72FF33CB56CBAFCB", -- vise-validate: model-hash caracara4x4
    [0x875109D1] = "0X72FF33CB56CBAFCB", -- vise-validate: model-hash caracara4x4
    [0x1366CCEC] = "0XAB50F48174204E80", -- vise-validate: model-hash carbonizzare
    [0xE79D8E96] = "0XAB50F48174204E80", -- vise-validate: model-hash carbonizzare
    [0xF30CD728] = "0XE10EC77986103679", -- vise-validate: model-hash cavalcade3
    [0x2E29CEC1] = "0XE10EC77986103679", -- vise-validate: model-hash cavalcade3
    [0xF3887B25] = "0X08B52B6B0C6D8F2C", -- vise-validate: model-hash chavosxs
    [0x0A88A01B] = "0XA7F6AF9F0637077C", -- vise-validate: model-hash cheetah2
    [0x0BFF9FA1] = "0XA7F6AF9F0637077C", -- vise-validate: model-hash cheetah2
    [0x384850AF] = "0X6B51DDE796318472", -- vise-validate: model-hash chino
    [0x56195B1A] = "0X0664E3ECEF2012C2", -- vise-validate: model-hash cliffhanger
    [0xCD4DC89F] = "0XF061C09618DF81F2", -- vise-validate: model-hash comet7
    [0x4B78B8B3] = "0XF061C09618DF81F2", -- vise-validate: model-hash comet7
    [0x1D447A70] = "0XD13C87879EDBAE35", -- vise-validate: model-hash cometretro
    [0x15090429] = "0XD13C87879EDBAE35", -- vise-validate: model-hash cometretro
    [0x61A74732] = "0XDEAC79748CD8CB2C", -- vise-validate: model-hash contender
    [0x35B07019] = "0XDEAC79748CD8CB2C", -- vise-validate: model-hash contender
    [0x306FE740] = "0XEAAF21F38026627D", -- vise-validate: model-hash coquette
    [0x974133DD] = "0XEAAF21F38026627D", -- vise-validate: model-hash coquette
    [0x98E8E333] = "0XD71B36A1BD18A62C", -- vise-validate: model-hash coquette2
    [0x9D156C90] = "0XD71B36A1BD18A62C", -- vise-validate: model-hash coquette2
    [0x36E47B47] = "0X96F79E5E3405B7E9", -- vise-validate: model-hash coquette4
    [0x357E30D2] = "0X96F79E5E3405B7E9", -- vise-validate: model-hash coquette4
    [0xB6BCB656] = "0XAEBBE86DFF3FAC68", -- vise-validate: model-hash crawler
    [0x1555F4DF] = "0XAEBBE86DFF3FAC68", -- vise-validate: model-hash crawler
    [0x8338A1AF] = "0X321B763D05866BAD", -- vise-validate: model-hash cypher
    [0xB47B81B0] = "0X321B763D05866BAD", -- vise-validate: model-hash cypher
    [0xBE68C91A] = "0XB9B9435DF4F32CE5", -- vise-validate: model-hash declasse500
    [0x8E9DEACD] = "0XB9B9435DF4F32CE5", -- vise-validate: model-hash declasse500
    [0xC8FB7A5A] = "0XE0E74980BEB45423", -- vise-validate: model-hash devanity
    [0x67A1887E] = "0XA6476A758597B199", -- vise-validate: model-hash deviant
    [0xEC191043] = "0XA6476A758597B199", -- vise-validate: model-hash deviant
    [0xEF208045] = "0X01A1AE9AB2380F78", -- vise-validate: model-hash dominator
    [0x53AE51E1] = "0X01A1AE9AB2380F78", -- vise-validate: model-hash dominator
    [0xD91B1B50] = "0XC9B18CF6B7CCF553", -- vise-validate: model-hash dominator7
    [0xCC6F1F58] = "0XC9B18CF6B7CCF553", -- vise-validate: model-hash dominator7
    [0x0E19A2D6] = "0X72D7BF7ED381CA0C", -- vise-validate: model-hash dominator9
    [0x78C1A42B] = "0X72D7BF7ED381CA0C", -- vise-validate: model-hash dominator9
    [0xAC1FF3A9] = "0X10B562DEC1E138AA", -- vise-validate: model-hash dominatorbuggy
    [0x4D60EA01] = "0X10B562DEC1E138AA", -- vise-validate: model-hash dominatorbuggy
    [0x1101F220] = "0X10B562DEC1E138AA", -- vise-validate: model-hash dominatorbuggy
    [0x45445C1D] = "0X5C47104599AA0B25", -- vise-validate: model-hash dominatorclassic
    [0xEE793AFF] = "0X5C47104599AA0B25", -- vise-validate: model-hash dominatorclassic
    [0x9DFF8706] = "0X109C27150483CB0F", -- vise-validate: model-hash dorado
    [0x16D4D3EC] = "0XBBE573F0B7DA49A8", -- vise-validate: model-hash double
    [0xE119469D] = "0X23C17EE8ED35894A", -- vise-validate: model-hash drafter
    [0x9FC8C311] = "0X23C17EE8ED35894A", -- vise-validate: model-hash drafter
    [0xC0B88D8C] = "0X2E0B7176D1978A5C", -- vise-validate: model-hash dubsta
    [0xE7A2655B] = "0X2E0B7176D1978A5C", -- vise-validate: model-hash dubsta
    [0xA2B823CD] = "0XD3A19CECE719C563", -- vise-validate: model-hash elegy
    [0x11B61978] = "0XD3A19CECE719C563", -- vise-validate: model-hash elegy
    [0x2D8AA6DA] = "0X9132B1FA6B156C7C", -- vise-validate: model-hash emerus
    [0x32F73513] = "0X9132B1FA6B156C7C", -- vise-validate: model-hash emerus
    [0x6EE186B9] = "0X8DB3B5E206EACA67", -- vise-validate: model-hash emperor
    [0xFEEEB7F3] = "0XC63881012176A9D4", -- vise-validate: model-hash enduro
    [0x8E7CB0E1] = "0X87B6C9B709DD0B2F", -- vise-validate: model-hash esskey
    [0x1705A513] = "0XC7F646CD87F9A2F4", -- vise-validate: model-hash fcr
    [0xE3C4A59C] = "0X096412BE222F408B", -- vise-validate: model-hash feroci
    [0xF8B1AE65] = "0X096412BE222F408B", -- vise-validate: model-hash feroci
    [0x5B52408D] = "0XD8AD81C94214C243", -- vise-validate: model-hash fr36
    [0xA88C59EC] = "0XD8AD81C94214C243", -- vise-validate: model-hash fr36
    [0x064F7647] = "0X53A3F4AE497E0C3B", -- vise-validate: model-hash furia
    [0x537313DD] = "0X53A3F4AE497E0C3B", -- vise-validate: model-hash furia
    [0xCA817DD4] = "0X4C4015FEB328AF2C", -- vise-validate: model-hash futo
    [0xFFF1EEF1] = "0X4C4015FEB328AF2C", -- vise-validate: model-hash futo
    [0xD888195C] = "0X65A46D35B8A9CFAD", -- vise-validate: model-hash ganado
    [0x3F1FE7E2] = "0X65A46D35B8A9CFAD", -- vise-validate: model-hash ganado
    [0xE6345A8E] = "0X1E4C5B339626C217", -- vise-validate: model-hash gauntlet4
    [0x24C64F26] = "0X1E4C5B339626C217", -- vise-validate: model-hash gauntlet4
    [0x50F9DFA9] = "0X89A0FB6C8537830E", -- vise-validate: model-hash gauntlet5
    [0x6CCB9738] = "0X89A0FB6C8537830E", -- vise-validate: model-hash gauntlet5
    [0xB5B47EC8] = "0X1226EFAFEE3CCE80", -- vise-validate: model-hash granger
    [0xCCD4D9B2] = "0XEAA63C6E490A96D5", -- vise-validate: model-hash granger3600lx
    [0xC0F0200E] = "0XEAA63C6E490A96D5", -- vise-validate: model-hash granger3600lx
    [0xF8B9712B] = "0X1A57DBC37E9F7092", -- vise-validate: model-hash greta
    [0x27474F6E] = "0X1A57DBC37E9F7092", -- vise-validate: model-hash greta
    [0x946EC7AC] = "0XD9B8ECE077B55D68", -- vise-validate: model-hash grouse
    [0xB613C3D8] = "0X45F41128D3E3CCE2", -- vise-validate: model-hash growler
    [0x50E6F638] = "0X45F41128D3E3CCE2", -- vise-validate: model-hash growler
    [0x2A216184] = "0XFDF0D712CD97F52C", -- vise-validate: model-hash hellion
    [0xCCBF4AFD] = "0XD15B07BA93B816BD", -- vise-validate: model-hash hermes
    [0xFF78AF03] = "0XD15B07BA93B816BD", -- vise-validate: model-hash hermes
    [0x976B2DEB] = "0X2F81C06CC0A606B0", -- vise-validate: model-hash hustler
    [0x56ECCB6A] = "0X2F81C06CC0A606B0", -- vise-validate: model-hash hustler
    [0x2B9E9907] = "0XA8F68CE7E46E0D83", -- vise-validate: model-hash impaler5
    [0xD399EA0F] = "0XA8F68CE7E46E0D83", -- vise-validate: model-hash impaler5
    [0x7228CA5D] = "0X263BED25BE0A4AFA", -- vise-validate: model-hash impaler6
    [0xE3527878] = "0X541613F9417C82BA", -- vise-validate: model-hash infernus2
    [0x5E9EEE0F] = "0X541613F9417C82BA", -- vise-validate: model-hash infernus2
    [0x5D589B43] = "0XF859BABFBA9680C7", -- vise-validate: model-hash intruder
    [0x6E99BB51] = "0XF859BABFBA9680C7", -- vise-validate: model-hash intruder
    [0x428AF46A] = "0XFC18EF4CCE88602D", -- vise-validate: model-hash italirsx
    [0x3E5C6F51] = "0XFC18EF4CCE88602D", -- vise-validate: model-hash italirsx
    [0x1087B4F3] = "0XDFEDAFE6AF0544CA", -- vise-validate: model-hash jubilee
    [0x85B79781] = "0XDFEDAFE6AF0544CA", -- vise-validate: model-hash jubilee
    [0xA5C11E66] = "0X910B1F8191B0BE04", -- vise-validate: model-hash jugular
    [0x5D677F34] = "0X910B1F8191B0BE04", -- vise-validate: model-hash jugular
    [0x4F97A468] = "0X42DC813EB4C33611", -- vise-validate: model-hash kamacho
    [0xE9491739] = "0X42DC813EB4C33611", -- vise-validate: model-hash kamacho
    [0x520877B6] = "0X0969E976D376E60B", -- vise-validate: model-hash landstalker2
    [0x6E38AC9E] = "0X0969E976D376E60B", -- vise-validate: model-hash landstalker2
    [0xC7AA7903] = "0XEBFC100021CE01E2", -- vise-validate: model-hash lasso
    [0x945B9E08] = "0X3E6C5CF47EB6609D", -- vise-validate: model-hash lectro
    [0x9F077CA9] = "0XE72C86983FEF4C16", -- vise-validate: model-hash lowline
    [0xB26FA5B5] = "0XE72C86983FEF4C16", -- vise-validate: model-hash lowline
    [0x755B506F] = "0X7BC49229355A3150", -- vise-validate: model-hash mambagt
    [0x2B352EFF] = "0X3FF96578A9E94CCE", -- vise-validate: model-hash manana
    [0x3BABF2D4] = "0XD955DFF62D34D472", -- vise-validate: model-hash meritlx
    [0xA7A639B8] = "0XBFB1B6CF400D352A", -- vise-validate: model-hash mesa
    [0xE54FCD92] = "0XAB8A9425D879B1C4", -- vise-validate: model-hash montagne
    [0xC9CC19F7] = "0XAB8A9425D879B1C4", -- vise-validate: model-hash montagne
    [0x252D0337] = "0XF8725D4D916C3935", -- vise-validate: model-hash montagnepu
    [0x591DEC38] = "0XF8725D4D916C3935", -- vise-validate: model-hash montagnepu
    [0x977A8450] = "0XA50F1E0137DD851F", -- vise-validate: model-hash montagnexl
    [0x4C2EF378] = "0XA31EFFE428B7274C", -- vise-validate: model-hash nightblade2
    [0x25415906] = "0XA4E829B7E368EF47", -- vise-validate: model-hash nimbe
    [0x7EC20ACA] = "0XD97CB42A0C5CC67D", -- vise-validate: model-hash paragon
    [0x07919A27] = "0XD97CB42A0C5CC67D", -- vise-validate: model-hash paragon
    [0xD25F8850] = "0XB0BE6E84D970FC62", -- vise-validate: model-hash parkland
    [0xE4C4ABF2] = "0XB0BE6E84D970FC62", -- vise-validate: model-hash parkland
    [0xAE4FA98B] = "0XF213540D1A44A7F7", -- vise-validate: model-hash penumbra
    [0x0171520D] = "0XF213540D1A44A7F7", -- vise-validate: model-hash penumbra
    [0x4E0CDD8D] = "0XAB82B7E169E2278E", -- vise-validate: model-hash penumbraff
    [0x88B0D6E8] = "0XAB82B7E169E2278E", -- vise-validate: model-hash penumbraff
    [0xEFE46F97] = "0X7D409A35DAD5745B", -- vise-validate: model-hash phoenix
    [0xCCFC9FC4] = "0X7D409A35DAD5745B", -- vise-validate: model-hash phoenix
    [0xC13794B6] = "0X0BF60E4074345147", -- vise-validate: model-hash picador
    [0xC66FC71B] = "0X0BF60E4074345147", -- vise-validate: model-hash picador
    [0x21A8361C] = "0X3907B800D6180FB1", -- vise-validate: model-hash pmp700
    [0x89054272] = "0X334A71C4C0F2E29E", -- vise-validate: model-hash primo
    [0x70AE2ECD] = "0X5CC62112F58B4E42", -- vise-validate: model-hash ragno
    [0x2FBC6340] = "0XFDC2384703533C75", -- vise-validate: model-hash rancher
    [0x55BE308F] = "0XFDC2384703533C75", -- vise-validate: model-hash rancher
    [0x253042E0] = "0XE6D023B848F1A02C", -- vise-validate: model-hash rebel
    [0xC69706BF] = "0XE6D023B848F1A02C", -- vise-validate: model-hash rebel
    [0xE3014FE5] = "0X98DF87F7F6F8963D", -- vise-validate: model-hash reblagts
    [0x87AD9847] = "0X98DF87F7F6F8963D", -- vise-validate: model-hash reblagts
    [0xBB214549] = "0X2C53994D504CB073", -- vise-validate: model-hash reclaimer
    [0x87D15D8A] = "0X2C53994D504CB073", -- vise-validate: model-hash reclaimer
    [0x6D151BF8] = "0X272CFEA2B47C0A26", -- vise-validate: model-hash reclaimerclassic
    [0xF475AE37] = "0X272CFEA2B47C0A26", -- vise-validate: model-hash reclaimerclassic
    [0xD69196A2] = "0X1798B68C10F9C5D6", -- vise-validate: model-hash riata
    [0x5A17B730] = "0X1798B68C10F9C5D6", -- vise-validate: model-hash riata
    [0xD6439833] = "0XFD9FB6022CD2E727", -- vise-validate: model-hash riataclassic
    [0x0244DF78] = "0XFD7543F31248CA3A", -- vise-validate: model-hash ruiner
    [0x4946ED83] = "0XFD7543F31248CA3A", -- vise-validate: model-hash ruiner
    [0xC439D30D] = "0X5414B212485DF7C9", -- vise-validate: model-hash sandking_4dr
    [0x30CAD5A6] = "0X5414B212485DF7C9", -- vise-validate: model-hash sandking_4dr
    [0xCB0F8735] = "0X503D4B6178ED53FF", -- vise-validate: model-hash schafter3
    [0xAFFE4D73] = "0X503D4B6178ED53FF", -- vise-validate: model-hash schafter3
    [0xA6B0504B] = "0XFC18BB001EEEAB2F", -- vise-validate: model-hash schafters
    [0x91F6A7EC] = "0XFC18BB001EEEAB2F", -- vise-validate: model-hash schafters
    [0xA6D500E0] = "0X4956E53AFB9AE09A", -- vise-validate: model-hash sentinelclassic2
    [0xE6EB834C] = "0X4956E53AFB9AE09A", -- vise-validate: model-hash sentinelclassic2
    [0x34C6F17C] = "0X074C429DDE950BC5", -- vise-validate: model-hash sfb1000
    [0xF7DEAF73] = "0XC5101D817A676095", -- vise-validate: model-hash slamvan
    [0xD2F6E6C4] = "0XC5101D817A676095", -- vise-validate: model-hash slamvan
    [0xFD3EC047] = "0X48AE8B3AD2BCF538", -- vise-validate: model-hash stallion
    [0x23780BC1] = "0X48AE8B3AD2BCF538", -- vise-validate: model-hash stallion
    [0x29C8C844] = "0XE5735C4129014981", -- vise-validate: model-hash stanier55
    [0x5D78F810] = "0XBF0A70C52349C98F", -- vise-validate: model-hash stanierg2
    [0x4BE0D174] = "0XBF0A70C52349C98F", -- vise-validate: model-hash stanierg2
    [0x0A11ABB8] = "0X370BE17E0B6B7ED5", -- vise-validate: model-hash sugoi
    [0x9B71CC4A] = "0X370BE17E0B6B7ED5", -- vise-validate: model-hash sugoi
    [0xF849CE16] = "0X17E47FD641C94862", -- vise-validate: model-hash sultan
    [0x50973278] = "0X17E47FD641C94862", -- vise-validate: model-hash sultan
    [0xDF74583E] = "0X4491DD0C59FF2889", -- vise-validate: model-hash sungrazer
    [0x19674A2B] = "0X973E6181F0D879DD", -- vise-validate: model-hash tailgater2
    [0xC0169B37] = "0X973E6181F0D879DD", -- vise-validate: model-hash tailgater2
    [0x02B4739E] = "0XC5DFEB180225A12A", -- vise-validate: model-hash tempesta
    [0x148AAC1E] = "0XC5DFEB180225A12A", -- vise-validate: model-hash tempesta
    [0x01E6A3BF] = "0XA01897A6CC17886A", -- vise-validate: model-hash toros
    [0x66C2EB62] = "0XA01897A6CC17886A", -- vise-validate: model-hash toros
    [0x322313C3] = "0X72439F02BA1A9AC3", -- vise-validate: model-hash transgressor
    [0x9995E3DF] = "0X72439F02BA1A9AC3", -- vise-validate: model-hash transgressor
    [0x2DB7D675] = "0X3D45E1E69EC09232", -- vise-validate: model-hash tulip
    [0x3FDC7C1E] = "0X3D45E1E69EC09232", -- vise-validate: model-hash tulip
    [0x649F3B76] = "0X606B327520962239", -- vise-validate: model-hash tulip2
    [0x46B280BD] = "0X606B327520962239", -- vise-validate: model-hash tulip2
    [0x4BAC3160] = "0X4D2A4F546914F0A4", -- vise-validate: model-hash vamos
    [0xE554ED10] = "0X4D2A4F546914F0A4", -- vise-validate: model-hash vamos
    [0x47C0491F] = "0XCAD62DB35E82D608", -- vise-validate: model-hash vectre
    [0x6C66158A] = "0XCAD62DB35E82D608", -- vise-validate: model-hash vectre
    [0x445A0F31] = "0X30034415462A23E1", -- vise-validate: model-hash vigero3
    [0x60793F79] = "0X30034415462A23E1", -- vise-validate: model-hash vigero3
    [0xA8E77D6B] = "0XB6D4DCD1E5ACCBE0", -- vise-validate: model-hash vitello
    [0x18AE793F] = "0XB6D4DCD1E5ACCBE0", -- vise-validate: model-hash vitello
    [0x585F8F4A] = "0XFD47A5EC186F2E11", -- vise-validate: model-hash vstr
    [0xA043E9F6] = "0XFD47A5EC186F2E11", -- vise-validate: model-hash vstr
    [0xF7991FFA] = "0XB74B3DC9EF39491E", -- vise-validate: model-hash walton
    [0x2D960B07] = "0XB74B3DC9EF39491E", -- vise-validate: model-hash walton
    [0x6DB7D8DD] = "0XB30F87FE30CA5AC0", -- vise-validate: model-hash willard
    [0x63EA84F4] = "0XE35F4C932B2E9C3F", -- vise-validate: model-hash windsor2
    [0xC4194C80] = "0XE35F4C932B2E9C3F", -- vise-validate: model-hash windsor2
    [0x0620FA5E] = "0X78BDE0055076A5DE", -- vise-validate: model-hash woodland
    [0xBBF35672] = "0X4BAA0F622BBAB2AD", -- vise-validate: model-hash xls
    [0x3B21C639] = "0X4BAA0F622BBAB2AD", -- vise-validate: model-hash xls
    [0xEC629809] = "0X3A3B70BC9FAEDEE9", -- vise-validate: model-hash yosemite
    [0x713F5FA5] = "0X3A3B70BC9FAEDEE9", -- vise-validate: model-hash yosemite
    [0x2E979B39] = "0X896C98E9E590C2EB", -- vise-validate: model-hash yosemite1500
    [0xC72B5252] = "0X896C98E9E590C2EB", -- vise-validate: model-hash yosemite1500
    [0x8D587899] = "0X460AE9E4BC7992D1", -- vise-validate: model-hash zion2
    [0x73F5C814] = "0X460AE9E4BC7992D1", -- vise-validate: model-hash zion2
    [0x5C2CDA20] = "0XABC6A0AF403D7B74", -- vise-validate: model-hash zombieb
}
local NOT_IN_TRAFFIC = {
    [0x359FF03F] = true, -- buffalo
    [0x9F077CA9] = true, -- lowline
    [0xE54FCD92] = true, -- montagne
    [0x5D78F810] = true, -- stanierg2 -- police cars and the taxi: yours still pop
    [0xDD534707] = true, -- Police Buffalo
    [0xB26FA5B5] = true, -- Police Lowline
    [0xC9CC19F7] = true, -- Police Montagne
    [0x4BE0D174] = true, -- Stanier G2 Taxi
}
local SPORTY = {} -- models that can be a street car
for name, voice in {
    akane = "a", animus = "b", bogan = "a", buffalo6 = "c", comet7 = "b", cometretro = "b", coquette = "c", coquette4 = "c",
    cypher = "b", dominator = "c", dominator7 = "c", dominator9 = "c", drafter = "b", elegy = "b", emerus = "b", feroci = "a",
    fr36 = "b", furia = "b", futo = "a", gauntlet4 = "c", greta = "a", growler = "b", infernus2 = "c", italirsx = "b",
    jugular = "b", paragon = "b", penumbra = "a", penumbraff = "a", schafter3 = "c", sentinelclassic2 = "b", sugoi = "a", sultan = "a",
    tailgater2 = "b", tempesta = "c", vectre = "b", vigero3 = "c", vstr = "b", zion2 = "b", blista2 = "a", banshee = "c",
    cheetah2 = "c", carbonizzare = "c",
} do SPORTY[string.upper(vise.mm3_64(name))] = voice end
local ENGINE_STAGE = {
    [0x1D07C02C] = 1,
    [0x1E8930A1] = 1,
    [0x71F2D7BB] = 1,
    [0x77B196AF] = 1,
    [0xA6445F6C] = 1,
    [0xAD4B8624] = 1,
    [0xC0B22743] = 1,
    [0xD11FCC53] = 1,
    [0xE138DC3E] = 1,
    [0x1046941C] = 2,
    [0x202B6BE6] = 2,
    [0x84E1FD99] = 2,
    [0x86EB3522] = 2,
    [0xA06346E5] = 2,
    [0xA80762F2] = 2,
    [0xB2780ACF] = 2,
    [0xDF3A6888] = 2,
    [0xEFEB79A3] = 2,
    [0x04BF7D0E] = 3,
    [0x11EDCF6B] = 3,
    [0x194A586E] = 3,
    [0x2711E7F7] = 3,
    [0x55231E1C] = 3,
    [0x78871B1F] = 3,
    [0x93CC2DB7] = 3,
    [0xA4136F72] = 3,
    [0xC2FB98DA] = 3,
    [0x05F7B77F] = 4,
    [0x2894C4FC] = 4,
    [0x2D588206] = 4,
    [0x83FD8E1A] = 4,
    [0x86E837E1] = 4,
    [0xAF0083DC] = 4,
    [0xB46A82A2] = 4,
    [0xD4AA3C37] = 4,
    [0xEE815092] = 4,
}
local LENGTH = { 0.4, 0.5, 1.0, 1.25, 1.5 } -- seconds a loud one lasts, from render.py
local RAPID_LEN = 0.62 -- and one launch-control clip
local BURST = { 0.30, 0.35, 0.45, 0.50, 0.60 } -- and a burst
local BANGS = { -- when its big bangs land, by voice: { seconds, strength }
  a = {
    {  },
    {  },
    { { { 0.000, 1.00 }, { 0.532, 0.77 } }, { { 0.000, 1.00 }, { 0.454, 0.80 } }, { { 0.000, 1.00 }, { 0.351, 0.78 } }, { { 0.000, 1.00 }, { 0.340, 0.82 } } },
    { { { 0.000, 1.00 }, { 0.343, 0.91 }, { 0.770, 0.79 } }, { { 0.000, 1.00 }, { 0.260, 0.91 }, { 0.638, 0.78 } }, { { 0.000, 1.00 }, { 0.310, 0.88 }, { 0.595, 0.77 } }, { { 0.000, 1.00 }, { 0.453, 0.88 }, { 0.887, 0.76 } } },
    { { { 0.000, 1.00 }, { 0.345, 0.91 }, { 0.588, 0.84 }, { 0.821, 0.78 } }, { { 0.000, 1.00 }, { 0.272, 0.95 }, { 0.774, 0.86 }, { 1.152, 0.79 } }, { { 0.000, 1.00 }, { 0.284, 0.94 }, { 0.621, 0.87 }, { 0.901, 0.81 } }, { { 0.000, 1.00 }, { 0.230, 0.94 }, { 0.571, 0.84 }, { 0.758, 0.79 } } },
  },
  b = {
    {  },
    {  },
    { { { 0.000, 1.00 }, { 0.392, 0.81 } }, { { 0.000, 1.00 }, { 0.464, 0.77 } }, { { 0.000, 1.00 }, { 0.659, 0.77 } }, { { 0.000, 1.00 }, { 0.595, 0.77 } } },
    { { { 0.000, 1.00 }, { 0.384, 0.88 }, { 0.726, 0.77 } }, { { 0.000, 1.00 }, { 0.253, 0.94 }, { 0.875, 0.78 } }, { { 0.000, 1.00 }, { 0.482, 0.89 }, { 0.981, 0.78 } }, { { 0.000, 1.00 }, { 0.399, 0.90 }, { 0.874, 0.77 } } },
    { { { 0.000, 1.00 }, { 0.209, 0.95 }, { 0.490, 0.89 }, { 0.846, 0.80 } }, { { 0.000, 1.00 }, { 0.229, 0.94 }, { 0.662, 0.84 }, { 0.912, 0.78 } }, { { 0.000, 1.00 }, { 0.358, 0.93 }, { 0.666, 0.86 }, { 1.060, 0.78 } }, { { 0.000, 1.00 }, { 0.317, 0.93 }, { 0.717, 0.85 }, { 0.980, 0.79 } } },
  },
  c = {
    {  },
    {  },
    { { { 0.000, 1.00 }, { 0.720, 0.77 } }, { { 0.000, 1.00 }, { 0.493, 0.78 } }, { { 0.000, 1.00 }, { 0.582, 0.80 } }, { { 0.000, 1.00 }, { 0.583, 0.81 } } },
    { { { 0.000, 1.00 }, { 0.301, 0.92 }, { 0.871, 0.77 } }, { { 0.000, 1.00 }, { 0.494, 0.86 }, { 0.826, 0.77 } }, { { 0.000, 1.00 }, { 0.584, 0.89 }, { 1.206, 0.77 } }, { { 0.000, 1.00 }, { 0.365, 0.92 }, { 0.898, 0.80 } } },
    { { { 0.000, 1.00 }, { 0.359, 0.93 }, { 0.732, 0.85 }, { 1.094, 0.78 } }, { { 0.000, 1.00 }, { 0.333, 0.94 }, { 0.932, 0.83 }, { 1.233, 0.78 } }, { { 0.000, 1.00 }, { 0.294, 0.94 }, { 0.765, 0.85 }, { 1.034, 0.80 } }, { { 0.000, 1.00 }, { 0.360, 0.94 }, { 0.921, 0.84 }, { 1.173, 0.79 } } },
  },
}

---------------------------------------------------------------- plumbing
local native = vise.native
local function read(...)
    local ok, a, b, c = pcall(native.call, ...)
    if ok then return a, b, c end
    return nil
end
local function log(msg) pcall(vise.log, "Overrun: " .. msg) end
local function valid(h) return type(h) == "string" and native.handle_valid(h) == true end
local function alive(h) return valid(h) and read("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true end

local EXHAUST_SLOT, ENGINE_SLOT = 0x80116E55, 0x1324C9DA
local SEAT = "0x8F49AC9944BF22DD" -- GET_PED_IN_VEHICLE_SEAT
local CAM_POS, CAM_ROT = "0xF467A691A6ACDFDF", "0xA7D6A859FDAD2D4A"
local function item(car, slot)
    return read("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)
end
-- 0..4 = engine stage, nil = the car's top exhaust is not fitted
local function stageOf(car, model)
    local exhaust = item(car, EXHAUST_SLOT)
    local voice = exhaust and TOP_EXHAUST[exhaust]
    if not voice then return nil, exhaust end
    if not model then
        local id = read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
        model = type(id) == "string" and string.upper(id) or nil
    end
    if not model or EXHAUST_MODEL[exhaust] ~= model then return nil, exhaust end
    local engine=item(car, ENGINE_SLOT)
    return ENGINE_STAGE[engine or 0] or 0, exhaust, voice, engine
end

local now = 0
mine.warmup=1
function mine.playerPed()
    if mine.pedSample then return mine.pedSample end
    local p=read("PLAYER::PLAYER_PED_ID","->h")
    if mine.inTick and valid(p) then mine.pedSample=p end
    return p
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


---------------------------------------------------------------- flames
local FX_ASSET, FX_FLAME = vise.joaat("core"), vise.joaat("veh_exhaust_backfire")
local TIP_BONES = {}
for _, name in { "exhaust", "exhaust_1", "exhaust_2", "exhaust_3", "exhaust_4" } do
    table.insert(TIP_BONES, vise.joaat(name))
end
local fxReady, fxAsked, fxCheck = false, -10, 0
local ONE_BANG = { { 0, 1 } }
local gain, baseline, badBursts = 1, nil, 0
local queue = {} -- { at, car, scale, tips, i }
local watch = nil -- { t, n, stop, flames } while a player burst is being timed
local function assetReady()
    if fxReady and now < fxCheck then return true end
    fxReady = false
    if read("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED", "u32->b", FX_ASSET) == true then
        fxReady = true
        fxCheck = now + 1
    elseif now - fxAsked >= 1 then
        fxAsked = now
        read("STREAMING::REQUEST_NAMED_PTFX_ASSET", "u32->", FX_ASSET)
    end
    return fxReady
end
local function findTips(car, scanAll)
    local tips = {}
    for _, bone in TIP_BONES do
        local i = read("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", car, bone)
        if type(i) == "number" and i >= 0 and not table.find(tips, i) then
            table.insert(tips, i)
            if not scanAll and #tips == 2 then break end
        end
    end
    return tips
end
-- Resolve once per fitted exhaust, on the player only. The bone supplies
-- lateral position and height. Only correct rear outlets near the rear plane.
function mine.pipeBounds(model)
    if not model or not buffer then return end
    local lo,hi=buffer.create(32),buffer.create(32)
    if not pcall(native.call, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", model,lo,hi) then return end
    local rear,width,bottom,roof,front
    for _,stride in {4,8} do
        local a,b=buffer.readf32(lo,stride),buffer.readf32(hi,stride)
        local w=buffer.readf32(hi,0)-buffer.readf32(lo,0)
        local z0,z1=buffer.readf32(lo,2*stride),buffer.readf32(hi,2*stride)
        if a < -.7 and a > -6 and b > .5 and b < 6 and w > .4 and w < 4
            and z1-z0 > .5 and z1-z0 < 5 then
            rear,width,bottom,roof,front=a,w,z0,z1,b
            break
        end
    end
    return rear,width,bottom,roof,front
end
local function rearOutlets(car, model, tips)
    if #tips==0 then return end
    local rear,width,bottom,roof=mine.pipeBounds(model)
    if not rear then return end
    local offsets={}
    local left,right,lx,rx=nil,nil,-.03,.03
    for _,idx in tips do
        local wx,wy,wz=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",car,idx)
        if type(wx)~="number" or type(wy)~="number" or type(wz)~="number"
            or (wx==0 and wy==0 and wz==0) then continue end
        local x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS","h,v3->v3",car,wx,wy,wz)
        if type(x)~="number" or type(y)~="number" or type(z)~="number" then continue end
        -- Keep the widest actual opposing outlets. A centre or same-side pair
        -- must not create a second small flash. Never invent a mirror point.
        if #tips>=2 and math.abs(x)<width*.51 and y<rear*.65 and z>=bottom-.05 and z<=roof then
            if x<lx then left,lx=idx,x end
            if x>rx then right,rx=idx,x end
        end
        local inset=y-rear
        if math.abs(x)<width*.49 and z>=bottom-.05 and z<bottom+(roof-bottom)*.6
            and y<rear*.65 and inset<=.55 and (inset>.04 or (model==EXHAUST_MODEL[0x11B61978] and inset>=-.04)) then
            offsets[idx]={x, rear-.06, z}
        end
    end
    tips.bilateral = left~=nil and right~=nil
    if tips.bilateral then tips[1],tips[2]=left,right end
    return offsets, rear
end
local sent, skipped, failed = 0,0,0
-- Validate optional controls once. Never tint traffic, heat vapor or another particle.
do
    local function unit(v) return type(v)=="number" and v>=0 and v<=1 end
    local c=mine.CUSTOM_FLAME_TINT
    if type(c)~="table" or not unit(c[1]) or not unit(c[2]) or not unit(c[3]) then mine.CUSTOM_FLAME_TINT=nil end
    if type(mine.PLAYER_FLAME_SIZE)~="number" or not (mine.PLAYER_FLAME_SIZE>=.5 and mine.PLAYER_FLAME_SIZE<=1.25) then mine.PLAYER_FLAME_SIZE=1 end
end
local function runQueue()
    for k = #queue, 1, -1 do
        local f = queue[k]
        if now >= f.at then
            table.remove(queue, k)
            if now - f.at < 0.2 and alive(f.car) then
                if f.group=="nos" and (not mine.flow or f.car~=mine.car) then continue end
                if f.big and f.group~="traffic" and (f.car~=mine.car or mine.map=="Quiet") then continue end
                read("GRAPHICS::USE_PARTICLE_FX_ASSET", "u32->", FX_ASSET)
                local tint=f.group~="traffic" and (mine.flow and mine.nosTint or mine.CUSTOM_FLAME_TINT or mine.fittedTint)
                if tint then read("GRAPHICS::SET_PARTICLE_FX_NON_LOOPED_COLOUR","f32,f32,f32->",tint[1],tint[2],tint[3]) end
                -- Both natives return a constant. Count calls, never claim visibility.
                local p=f.offset
                local ok
                if p then
                    ok=pcall(native.call,"GRAPHICS::_START_PARTICLE_FX_NON_LOOPED_ON_ENTITY",
                        "u32,h,v3,v3,f32,b,b,b,b,i32->b", FX_FLAME,f.car,p[1],p[2],p[3],
                        0,0,0,f.scale,false,false,false,true,0)
                else
                    ok=pcall(native.call,"GRAPHICS::_START_PARTICLE_FX_NON_LOOPED_ON_ENTITY_BONE",
                        "u32,h,i32,v3,v3,f32,b,b,b,b,i32->b",
                        FX_FLAME, f.car, f.bone, 0, 0, 0, 0, 0, 0, f.scale, false, false, false, true, 0)
                end
                -- On a thrown particle call consume no more custom colour. Restore neutral.
                if tint and not ok then read("GRAPHICS::SET_PARTICLE_FX_NON_LOOPED_COLOUR","f32,f32,f32->",1,1,1) end
                -- A successful particle submission is the closest observable signal to a visible flame.
                if ok and f.scale>0 then
                    local owner=if f.group=="traffic" then mine.other else mine
                    if owner and owner.car==f.car then owner.flameSent(f.car,f.part) end
                end
                if f.group~="traffic" then
                    if ok then sent+=1 else failed+=1 end
                    if ok and f.contact and f.scale>=6 then mine.contactTip(f) end
                    if ok and mine.flow and mine.TIP_FLASH and f.car==mine.car and not mine.slow and mine.showTip and
                        now>=(mine.flashAt or 0) and f.scale>=.3 then
                        local x,y,z
                        if f.port then
                            x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",f.car,f.port.x,f.port.y,f.port.z)
                        else
                            x,y,z=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",f.car,f.bone)
                        end
                        if type(x)=="number" and type(y)=="number" and type(z)=="number" and
                           math.abs(x)+math.abs(y)+math.abs(z)<200000 and (x~=0 or y~=0 or z~=0) then
                            local red,green,blue=255,96,18
                            if tint then red,green,blue=math.floor(255*tint[1]),math.floor(255*tint[2]),math.floor(255*tint[3]) end
                            read("GRAPHICS::DRAW_LIGHT_WITH_RANGE","v3,i32,i32,i32,f32,f32->",x,y,z,red,green,blue,.65,math.min(1.9,f.scale)*gain)
                            if mine.flashTick~=now then mine.flashTick,mine.flashCount=now,0 end
                            mine.flashCount+=1
                            if mine.flashCount>=2 or not (f.pair or mine.tips.bilateral) then mine.flashAt=now+.085 end
                        end
                    end
                end
            elseif f.group~="traffic" then skipped+=1 end
        end
    end
end
local function addFlames(car, tips, voice, stage, kind, variant, size, group, offsets, part)
    if kind=="l" and not bigFlames then kind="m" end
    if not FLAMES or gain <= 0 or #tips == 0 or not assetReady() then return 0 end
    local list = kind == "l" and BANGS[voice][stage + 1][variant] or ONE_BANG
    -- Large bursts keep their existing two slots. Pair the player's smaller
    -- flashes only on confirmed left/right outlets. No extra pop audio.
    local limit = FLAMES_PER[kind] or 0
    if group and group~="traffic" then size*=(mine.PLAYER_FLAME_SIZE or 1) end
    local smallPair = limit==1 and group~=nil and group~="traffic" and tips.bilateral==true
    local paired = #tips>=2 and (kind=="l" or smallPair)
    -- Two adjacent tips on one side can merge into one flash. Use the
    -- existing second transient on tip two. Opposing pipes still fire together.
    local stagger=false
    if kind=="l" and paired and offsets and not tips.bilateral and list[2] then
        local a,b=offsets[tips[1]],offsets[tips[2]]
        stagger=a and b and a[1]*b[1]>0 and
            (a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2<=.22^2
    end
    local impact
    if mine.contact and mine.map=="Show" and kind=="l" and group and group~="traffic"
        and group~="nos" and mine.localDriver and car==mine.car and not mine.flow then impact={} end
    local count = 0
    for i=1,(paired and 2 or math.min(limit,#list)) do
        local bang=list[paired and not stagger and 1 or i]
        if not bang then break end

        count += 1
        local bone=tips[paired and i or 1]
        table.insert(queue, {
            part=part, contact=impact, big = kind=="l", group = group or "traffic", at = now + bang[1], car = car, bone = bone, offset = offsets and offsets[bone],
            scale = FLAME_SIZE[stage + 1] * FLAME_SHARE[kind] * bang[2] * gain * size * (smallPair and .82 or paired and .94 or 1),
        })
    end
    return count
end
-- Your own bursts are timed against the driving just before them. If flames ever cost frames
-- they shrink by themselves, and after repeated bad bursts they stop for the session.
local function guard(dt)
    local w = watch
    if not w then
        baseline = baseline and baseline + (dt - baseline) * 0.03 or dt
        return
    end
    -- Exclude an isolated stall. Require repeated, sustained slowdowns.
    if baseline and dt>math.max(.055,baseline*2.3) then
        if now>=w.stop then watch=nil end
        return
    end
    if baseline and dt>baseline*(1+FLAME_COST_LIMIT) then w.slow=(w.slow or 0)+1 end
    w.t += dt
    w.n += 1
    if now < w.stop then return end
    watch = nil
    if not baseline or w.n < 5 then return end
    local cost = (w.t / w.n) / baseline - 1
    if cost > FLAME_COST_LIMIT and (w.slow or 0)*2>=w.n then
        badBursts += 1
        if badBursts>=2 then gain=math.max(.35,gain*.65) end
    else
        badBursts = 0
        gain = math.min(1, gain * 1.08)
    end
    if cost > FLAME_COST_LIMIT or not w.quiet then
        log(string.format("burst: %d FX queued, frame time %+.1f%% vs just before, flame size now %d%%%s",
            w.flames, cost * 100, gain * 100, gain == 0 and " (off until restart)" or ""))
    end
end

---------------------------------------------------------------- sound
-- Use VISE positional playback whenever the native pool cannot reserve the exact clip.
local voices, soundUntil = {}, 0
-- Player and scheduled street pops can reserve prepared PCM. Negative IDs never reach VISE audio.
mine.prep={seq=0,hit=0,miss=0,worst=0,active=0,street={hit=0,miss=0,worst=0,direct=0}}
function mine.popEvent(text)
    return pcall(vise.events.emit,"overrun.prepare",text)
end
function mine.stopClip(id)
    if id<0 then return mine.popEvent("S"..(-id)) end
    return vise.audio.stop(id)
end
function mine.moveClip(id,x,y,z)
    if id<0 then return mine.popEvent(string.format("M%d %.12g %.12g %.12g",-id,x,y,z)) end
    return vise.audio.move(id,x,y,z)
end
if vise.events and vise.events.emit and vise.events.on then
    mine.prep.enabled=pcall(vise.events.on,"overrun.prepared",function(id)
        if id==mine.prep.wait then mine.prep.ack=id end
    end)
end
if vise.on_unload then
    vise.on_unload(function()
        for _,v in voices do if v.id<0 then mine.stopClip(v.id) end end
    end)
end
function mine.popListener()
    if mine.prep.earsAt==now or not mine.yaw then return end
    mine.popEvent(string.format("L%.12g %.12g %.12g %.12g",mine.cx,mine.cy,mine.cz,mine.yaw))
    mine.prep.earsAt=now
end
function mine.prepared(file,x,y,z,near,far,volume,street)
    local p=mine.prep
    if not p.enabled or (not street and not p.key) or mine.heardAt~=now then return nil end
    mine.popListener()
    p.seq=p.seq%100000000+1
    p.wait,p.ack=p.seq,nil
    -- A reservation only queues a stopped buffer. Late replies cannot start a duplicate.
    mine.popEvent(string.format("P%d %s %.12g %.12g %.12g %.12g %.12g %.12g",p.seq,file,x,y,z,near,far,volume))
    p.wait=nil
    if p.ack==p.seq and mine.popEvent("C"..p.seq) then
        if not street then p.hit+=1 end
        p.active=now+6
        return -p.seq
    end
    if not street then p.miss+=1 end
    return nil
end

local moveWorks = type(vise.audio.move) == "function"
-- Share only a successful camera sample within this tick. Keep live listener updates.
function mine.camera()
    if mine.cameraAt~=now then
        mine.cx,mine.cy,mine.cz=read(CAM_POS,"->v3")
        if type(mine.cx)=="number" and type(mine.cy)=="number" and type(mine.cz)=="number" then mine.cameraAt=now end
    end
    return mine.cx,mine.cy,mine.cz
end
local function listen()
    local cx,cy,cz=mine.camera()
    if mine.heardAt==now then return cx,cy,cz end
    local _, _, yaw = read(CAM_ROT, "i32->v3", 2)
    if type(cx) ~= "number" or type(cz) ~= "number" or type(yaw) ~= "number" then return nil end
    if pcall(vise.audio.listener,cx,cy,cz,yaw) then
        mine.heardAt,mine.yaw=now,yaw
        if mine.prep.active>now then mine.popListener() end
    end
    return cx, cy, cz
end
-- Silent calls to play_at took 46.58 ms on RDNA. Only open audible clips.
local clipCost = {play=0}

-- Resolve bones once per vehicle/part. Average their world positions,
-- so camera rotation, suspension travel and asymmetric tips are respected.
-- Player state declared with optional controls above.
function mine.atBones(car,ids,x,y,z)
    if not ids or not ids[1] or type(x)~="number" or type(y)~="number" or type(z)~="number" then return x,y,z end
    local a,b,c,n=0,0,0,0
    for i=1,math.min(ids.bilateral and 2 or 4,#ids) do
        local u,v,w=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",car,ids[i])
        if type(u)=="number" and type(v)=="number" and type(w)=="number"
            and (u~=0 or v~=0 or w~=0) and (u-x)^2+(v-y)^2+(w-z)^2<100 then
            a+=u b+=v c+=w n+=1
        end
    end
    if n>0 then return a/n,b/n,c/n end
    return x,y,z
end
local function playAt(file, car, kind, stage, x, y, z, near, far, volume, group, tips, fallback)
    if mine.masterMix==0 then return end
    x,y,z=mine.atBones(car,tips,x,y,z)
    local began=vise.time.clock()
    local level=math.min(4,volume)*mine.masterMix
    local ok,id=true,nil
    local street=group==nil
    if street or (car==mine.car and group~="traffic") then
        id=mine.prepared(file,x,y,z,near,far,level,street)
    end
    if not id then
        ok,id=pcall(vise.audio.play_at, "OverrunAudio/" .. file .. ".wav", x,y,z,
            {near=near,far=far,volume=level})
    end
    if fallback and (not ok or not id) then
        ok,id=pcall(vise.audio.play_at,"OverrunAudio/"..fallback..".wav",x,y,z,
            {near=near, far=far, volume=math.min(4,volume)*mine.masterMix})
    end
    local took=(vise.time.clock()-began)*1000
    clipCost.window=(clipCost.window or 0)+took
    if street then
        local stats=mine.prep.street
        if ok and type(id)=="number" and id<0 then
            stats.hit+=1 stats.worst=math.max(stats.worst,took)
        else
            stats.miss+=1 stats.direct=math.max(stats.direct,took)
        end
    elseif ok and type(id)=="number" and id<0 then mine.prep.worst=math.max(mine.prep.worst,took) end
    if took>=4 and took>clipCost.play then
        clipCost.path,clipCost.group,clipCost.when=file,group,now
    end
    clipCost.play=math.max(clipCost.play,took)
    if not ok or not id then return end
    local stop = now + (kind == "l" and LENGTH[stage + 1] or 0.85) + 0.8
    table.insert(voices, { id = id, car = car, stop = stop, group = group or "traffic", tips=tips })
    soundUntil = math.max(soundUntil, stop)
    return id
end

---------------------------------------------------------------- when a car pops
-- Follows the engine itself. The game reports real revs (VISE documents this oddly named native).
local RPM = "VEHICLE::GET_VEHICLE_ENVEFF_SCALE"
local IDLE = 800
local HANDBRAKE = 0x65D24C98 -- INPUT_VEH_HANDBRAKE: Cross / A on a pad, Space on a keyboard
-- How each voice behaves off the gas: shots per second against the others, and how long it keeps going.
-- Rally anti-lag fires the whole time to keep the turbo spinning; a six barks and settles; a V8 thumps now and then.
local OFF_GAS = { a = { 2.4, 4.5 }, b = { 1.2, 2.6 }, c = { 0.6, 1.8 } }
-- Launch is a deliberate input chord. Vehicle telemetry alone can report
-- braking when stationary. Never infer launch from that, an NPC or Auto Drive.
function mine.launchChord(speed,gas)
    if not mine.localDriver or speed>=4 or gas<.5 then return false end
    if read("PAD::IS_CONTROL_PRESSED","i32,u32->b",0,HANDBRAKE)~=true then return false end
    local brake=read("PAD::GET_CONTROL_NORMAL","i32,u32->f32",0,0x6E1F639B)
    if type(brake)~="number" or not (brake>=.35 and brake<=1.001) then return false end
    local pedal=read("PAD::GET_CONTROL_NORMAL","i32,u32->f32",0,0x5B9FD4E2)
    return type(pedal)=="number" and pedal>=.50 and pedal<=1.001
end
local function newEngine(redline)
    return { red = redline, heat = 0, tail = 0, age = 9, sinceGas = 9, limiter = 0, nextPop = 0,
        lastShift = -9, lastLift = -9, lastLoud = -LOUD_GAP, lastPop = -9, staged = 0, hist = {} }
end
-- Returns what the car should do right now: a kind (s, d, m, l) and why, or nil.
local function engineStep(e, stage, voice, rpm, speed, gas, dt, launchChord, linked)
    e.red = math.max(e.red, math.min(rpm, 12000))
    local range = e.red - IDLE
    local share = math.clamp((rpm - IDLE) / range, 0, 1)
    local h = e.hist
    table.insert(h, { t = now, rpm = rpm, v = speed })
    while h[1].t < now - 0.32 do table.remove(h, 1) end
    local top, low, topV = rpm, rpm, speed
    for _, p in h do
        if p.rpm > top then top, topV = p.rpm, p.v end
        low = math.min(low, p.rpm)
    end
    local topShare = (top - IDLE) / range
    local onGas = gas >= 0.5
    -- heat: unburnt fuel in a hot exhaust. Builds with hard revs on the gas, fades when you take it easy.
    if onGas and share > 0.55 then
        e.heat = math.min(1, e.heat + dt * share / 3.2)
    else
        e.heat = math.max(0, e.heat - dt / 7)
    end
    if onGas then e.sinceGas = 0 else e.sinceGas += dt end
    e.limiter = (onGas and share >= 0.95) and e.limiter + dt or math.max(0, e.limiter - dt * 3)
    -- Extend the existing off-throttle decay only. Never schedule a second pop stream.
    local hold=e.afterfire and gas<.1 and speed>5 and share>.48 and e.heat>.14
    e.tail = math.max(0, e.tail - dt / (OFF_GAS[voice][2]*(hold and 1.23 or 1)))
    local punch = PUNCH[stage + 1]

    -- Real cars stay quiet most of the time. Fuel has to build up in a hot pipe first, so every pop
    -- needs hard driving behind it and is followed by a quiet spell.
    local rested = now - e.lastPop
    local function fire(kind, cause, quiet)
        e.lastPop = now
        e.nextPop = now + quiet
        return kind, cause
    end

    -- One decision per measured RPM rise. Keep the original double-pop odds
    -- and quiet period. Reserve the crest so a stray tail cannot speak over it.
    if e.shiftDue then
        local due = e.shiftDue
        if not linked or gas > 0.2 or speed < 5 or launchChord or now > due + 0.12 then
            e.shiftDue = nil
        elseif now >= due then
            e.shiftDue = nil
            e.lastShift = now
            if share >= 0.5 and rested >= QUIET and now >= e.nextPop and math.random() < 0.3 * POP_RATE * punch then
                return fire("d", "downshift", 0.8)
            end
            return nil
        end
    end

    -- 0. launch control: both brakes held, stopped, on the gas. Rapid fire until you let go
    -- A limiter dip is not a launch. Keep earned time for a brief dip only
    -- while the driver is still pressing all three controls. No pulses in the dip.
    if launchChord and onGas and speed < 4 and share < .28 and e.staged>0 then
        e.dip=(e.dip or 0)+dt
        if e.dip>.14 then e.staged=0 return "stop",nil end
        return nil
    end
    e.dip=nil
    if launchChord and onGas and speed < 4 and share >= 0.28 then
        e.staged += dt
        e.heat = math.min(1, e.heat + dt / 4)
        if e.staged < 0.25 or now < e.nextPop then return nil end
        return fire("r", "launch", RAPID_LEN - 0.02)
    elseif e.staged > 0 then
        local held = e.staged
        e.staged = 0
        e.lastLift, e.sinceGas, e.limiter = now, onGas and 0 or 9, 0
        if held < 1.2 then return "stop", nil end
        -- the launch itself: one good bang, and the rare big flame if it was held long enough
        if held >= 3 and stage >= 2 and now - e.lastLoud >= LOUD_GAP then
            e.lastLoud = now
            e.heat *= 0.4
            return fire("l", "launch", LENGTH[stage + 1] + 0.5)
        end
        return fire("m", "launch", 1.1)
    end

    -- 1. coming off the gas from high revs: the main event, and the only one that can be a loud one
    if gas <= 0.2 and e.sinceGas > 0 and e.sinceGas <= 0.4 and topShare >= MIN_REVS and now - e.lastLift > 0.6 then
        e.lastLift, e.sinceGas = now, 9
        local power = (0.5 * topShare ^ 1.5 + 0.5 * e.heat) * punch
        if stage >= 2 and power * (0.5 + 0.5 / punch) >= LOUD_AT and now - e.lastLoud >= LOUD_GAP then
            e.lastLoud, e.tail = now, power
            e.heat *= 0.25 -- that burned the fuel off: the next loud one has to be earned
            return fire("l", "lift", LENGTH[stage + 1] + 0.5)
        end
        if rested < QUIET or e.heat < 0.12 then return nil end
        e.tail = power * 0.7
        e.heat *= 0.6
        if power >= 0.5 then return fire("m", "lift", 1.1) end
        if power >= 0.3 and math.random() < 0.7 * POP_RATE then return fire("d", "lift", 0.9) end
        return nil
    end
    if speed >= 5 and now - e.lastShift > 0.6 and #h >= 2 then
        -- 2. upshift under power: revs fall while the car keeps its speed. Only a hot, hard-driven car cracks here
        if e.sinceGas < 0.3 and topShare >= 0.5 and top - rpm >= 0.12 * range and speed >= topV - 0.6 then
            e.lastShift = now
            if rested >= QUIET and e.heat * punch >= 0.35 and math.random() < 0.55 * POP_RATE then
                return fire(e.heat * punch >= 0.8 and stage >= 3 and "m" or "d", "upshift", 0.8)
            end
            return nil
        -- 3. downshift: revs jump with the gas off
        elseif not linked and gas <= 0.2 and e.sinceGas > 0.3 and rpm - low >= 0.1 * range and share >= 0.5 then
            e.lastShift = now
            if rested >= QUIET and math.random() < 0.3 * POP_RATE * punch then
                return fire("d", "downshift", 0.8)
            end
            return nil
        end
    end
    if e.shiftDue or now < e.nextPop then return nil end
    -- 4. held on the limiter: a two-step fires in volleys with breathing room between them
    if e.limiter > 0.7 then
        if stage < 2 then return fire("s", "limiter", (0.9 + math.random() * 1.2) / POP_RATE) end
        local kind = math.random() < 0.6 and "m" or "d"
        return fire(kind, "limiter", (kind == "m" and BURST[stage + 1] or 0.2) + (0.45 + math.random() * 0.8) / POP_RATE)
    end
    -- 5. rolling off the gas after a hard lift: the odd stray shot
    if gas <= 0.1 and e.tail > 0.2 and share > 0.3 and speed > 3 then
        e.nextPop = now + (0.7 + math.random() * 1.3) / OFF_GAS[voice][1] / POP_RATE
        if math.random() < 0.6 * e.tail then
            e.lastPop = now
            return math.random() < 0.3 and "d" or "s", "overrun"
        end
    end
    return nil
end

---------------------------------------------------------------- your car
-- Keep the validated flame, tint and alarm settings on the original table.
mine.checkAt,mine.lookAt,mine.engine,mine.last,mine.tips=0,0,newEngine(6500),0,{}
local bursts, told = { s = 0, d = 0, m = 0, l = 0, r = 0 }, {}
local rapidVoice -- the launch clip playing now
local why = { lift = 0, upshift = 0, downshift = 0, limiter = 0, overrun = 0, launch = 0 }
local loudLogged = 0
function mine.rideOf(ped)
    if mine.carSample and ped==mine.pedSample then return mine.carSample end
    local v=read("PED::GET_VEHICLE_PED_IS_USING","h,b->h",ped,false)
    if mine.inTick and ped==mine.pedSample and valid(v) then mine.carSample=v end
    return v
end
local function myCar()
    local ped = mine.playerPed()
    if not valid(ped) then return nil end
    local car = mine.rideOf(ped)
    if valid(car) then
        mine.owner=ped
        mine.localDriver=read(SEAT,"h,i32->h",car,-1)==ped
        mine.away=false
        return car
    end
    mine.away,mine.localDriver=true,false
    car=mine.car
    if mine.owner~=ped or not alive(car) or read("ENTITY::IS_ENTITY_DEAD","h->b",car)==true or
        read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)~=true then return nil end
    local id=read("ENTITY::GET_ENTITY_MODEL","h->u64",car)
    if type(id)~="string" or string.upper(id)~=mine.model then return nil end
    return car
end
local function stopRapid()
    if rapidVoice then pcall(mine.stopClip, rapidVoice) end
    rapidVoice = nil
end
-- One bounded crowd reaction per showcase, using the existing player exhaust sampler.
do
    local CROWD_REACTIONS = true
    -- Use the same positive pool for a standout street build or an exotic.
    -- Only read fitted parts on the existing half-second part check.
    local premium={
        ["0XC5DFEB180225A12A"]=true, -- vise-validate: model-hash tempesta
        ["0XB6D4DCD1E5ACCBE0"]=true, -- vise-validate: model-hash vitello
        ["0XF061C09618DF81F2"]=true, -- vise-validate: model-hash comet7
        ["0XFC18EF4CCE88602D"]=true, -- vise-validate: model-hash italirsx
        ["0X9132B1FA6B156C7C"]=true, -- vise-validate: model-hash emerus
        ["0X53A3F4AE497E0C3B"]=true, -- vise-validate: model-hash furia
        ["0XA7F6AF9F0637077C"]=true, -- vise-validate: model-hash cheetah2
        ["0X96F79E5E3405B7E9"]=true, -- vise-validate: model-hash coquette4
        ["0X541613F9417C82BA"]=true, -- vise-validate: model-hash infernus2
        ["0XAB50F48174204E80"]=true, -- vise-validate: model-hash carbonizzare
        ["0XA01897A6CC17886A"]=true, -- vise-validate: model-hash toros
        ["0XD97CB42A0C5CC67D"]=true, -- vise-validate: model-hash paragon
        ["0XDFEDAFE6AF0544CA"]=true, -- vise-validate: model-hash jubilee
        ["0XE35F4C932B2E9C3F"]=true, -- vise-validate: model-hash windsor2
    }
    local known={}
    for _,k in EXHAUST_MODEL do known[k]=true end
    mine.exhaustCars=known
    function mine.interest(key,stage,top,turbo)
        if not key or not known[key] then return false end
        return premium[key]==true or stage>=3 or (top and (stage>=2 or (stage>=1 and turbo)))
    end
    local POLICE_WARNINGS = true
    local POLICE_ESCALATION = false -- Opt in to one star after ignoring a visible warning.
    local waitUntil,officerUntil,nextProbe,nextSample,nextScan=0,0,0,0,0
    local onset,action,heading,spin,last,noise=nil,nil,nil,0,-100,0
    local priorTap,held=-100,false
    local heardAt,heardCar,heardKind=-100,nil,nil
    local launchScan,launchPass=-100,0
    -- All distances are civilian selection limits, not audio gain.
    local ear={count=0,burstAt=-10,roof=0}
    if vise.events and vise.events.on then
        vise.events.on("redline.enclosure",function(msg)
            if type(msg)~="string" then return end
            if msg=="0" then ear.roomCar,ear.roof=nil,0 return end
            if #msg==33 and msg:match("^[012]%x+$") then
                ear.roomCar=msg:sub(2):gsub("%x%x",function(x)return string.char(tonumber(x,16))end)
                ear.roof=tonumber(msg:sub(1,1))
            end
        end)
    end
    local bounds={blips={13,19},rev={17,27},supercharger={18,27},held={25,30},braced={25,30},
        burnout={25,30},drift={25,30},donut={25,30},launch={30,40},antilag={30,40},
        pop={25,30},pull={20,35}}
    local function audible(j)
        return j.launch or j.kind=="pop" or j.kind=="burnout" or j.kind=="blips"
            or j.kind=="supercharger" or j.strong
    end
    local function reach(car,event,share,gas,duration)
        local limits=bounds[event] or bounds.rev
        local size=mine.supportedPipe and mine.litres or 2
        local trim=mine.supportedPipe and mine.pipeLevel or 0
        local energy=.29*share+.21*gas+.13*math.clamp((size-1)/6,0,1)
            +.13*math.clamp(trim/4,0,1)+.12*math.clamp(duration/1.8,0,1)
            +(mine.supportedPipe and (mine.pipeBoost or 0)>0 and .045 or 0)
            +(ear.roomCar==car and ear.roof*.045 or 0)
        if event=="launch" or event=="antilag" or event=="pop" then
            energy+=.1*math.min(3,ear.count)
        end
        return limits[1]+(limits[2]-limits[1])*math.clamp(energy,0,1)
    end
    local function accelerating(car,speed,gas,share)
        local prior,elapsed=ear.speed,now-(ear.at or -10)
        local same=ear.car==car
        ear.car,ear.speed,ear.at=car,speed,now
        return same and prior and elapsed>.04 and elapsed<=.36 and speed>2 and speed<36
            and gas>=.60 and share>=.25 and speed-prior>=1.25*elapsed and speed-prior<=22*elapsed
    end
    local witnessUntil=0
    local lastRpm,lastAt,lastCar=0,-100,nil
    local sampleAt,job,warning=-100,nil,nil
    local recent,slot,firstPed={},0,0
    local verify=nil
    local lastSpeech,nextSpeechTry=-100,0
    -- Bounded per-session observations. Only the game tick calls natives.
    local crowd={fans={},booked={},nextGather=0,nextFan=0,people={},serial=0,count=0,pending={},plots={},mode=0,keys=0,scan=0,
        modes={"observe","glance","cheer","film","disapproval"},nextLook=0}
    function crowd.person(h,actor)
        local r=crowd.people[h]
        if r and r.actor==actor and now-r.last<26 then return r end
        if crowd.count>=48 then
            local oldest,lo=nil,math.huge
            for k,v in crowd.people do if v.last<lo then oldest,lo=k,v.last end end
            if oldest then crowd.people[oldest]=nil crowd.count-=1 end
        end
        crowd.serial+=1
        r={id=crowd.serial,actor=actor,last=now,heat=0,seen=-100,cool=0,trait=(crowd.serial*37+(string.byte(h,1) or 0))%100}
        if not crowd.people[h] then crowd.count+=1 end
        crowd.people[h]=r
        return r
    end
    function crowd.note(r,msg)
        if not r then return end
        r.status=msg r.last=now
        log(string.format("audience t=%.2f P%d %s",now,r.id,msg))
        if crowd.mode>0 then crowd.status="P"..r.id.." "..msg end
    end
    function crowd.visible(h)
        return read("ENTITY::IS_ENTITY_ON_SCREEN","h->b",h)==true and read("ENTITY::IS_ENTITY_OCCLUDED","h->b",h)==false
    end
    function crowd.plot(h,r,msg)
        if crowd.mode==0 then return end
        local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if not c then return end
        local bx,by=buffer.create(8),buffer.create(8)
        if read("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",a,b,c+1.18,bx,by)==true then
            crowd.plots[r.id%24]={x=buffer.readf32(bx,0),y=buffer.readf32(by,0),at=now,r=r,msg=msg}
        end
    end
    if vise.ui and vise.ui.on_hud and vise.ui.viewport_size and vise.ui.draw_text then
        vise.ui.on_hud(function()
            if crowd.mode==0 or mine.away then return end
            local w,h=vise.ui.viewport_size()
            vise.ui.draw_text(24,90,"Redline / "..crowd.modes[crowd.mode].."   Ctrl+Shift+F9 cycle / F10 attempt",1,.82,.25,1)
            vise.ui.draw_text(24,111,crowd.status or "Waiting for a rev",1,1,1,1)
            for _,p in crowd.plots do
                if now-p.at<1.35 then
                    vise.ui.draw_text(p.x*w-55,p.y*h,"P"..p.r.id.." "..p.msg,1,p.r.selected and .65 or 1,.35,1)
                end
            end
        end)
    end
    function crowd.controls()
        if now<crowd.keys or not vise.input or not vise.input.is_key_down then return end
        crowd.keys=now+.10
        local key=vise.input.is_key_down
        local chord=key(17) and key(16)
        local k=chord and (key(120) and 1 or key(121) and 2) or 0
        if k==1 and crowd.prev~=1 then
            crowd.mode=(crowd.mode+1)%6 crowd.request=nil crowd.status=nil table.clear(crowd.plots)
        elseif k==2 and crowd.prev~=2 and crowd.mode>=2 then
            crowd.request=now+1.2 crowd.status="Waiting for safe stationary test"
        end
        crowd.prev=k
    end
    -- Scenario identifiers from kziox's KZIOX Tuned Exhaust street module.
    -- Use the game's own prop lifecycle. Never clear ambient tasks or destroy a phone.
    local function fanScenario(h,me,x,y,a,b)
        if verify or not job.actor or not job.person or job.speed>=.35 or not crowd.visible(h)
            or read("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,true)~=false
            or read("TASK::IS_PED_STILL","h->b",h)~=true then return false end
        local hash=job.film and 0xF7356024 or 0x739EC644
        local ms=job.film and 6000 or 3800
        local ok=pcall(native.call,"TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",
            h,hash,ms,true,0,math.atan2(a-x,y-b),false)
        if not ok then crowd.note(job.person,job.label.." scenario request failed") return false end
        verify={h=h,me=me,actor=job.actor,r=job.person,label=job.label,kind=job.kind,scenario=hash,
            at=now+.38,expected=now+ms*.001,untilAt=now+ms*.001+1.6,deadline=now+1.85}
        crowd.note(job.person,job.label.." scenario requested "..ms.."ms")
        return true
    end
    local function speak(h,me,label)
        if now<nextSpeechTry or now-lastSpeech<15 or label=="phone" or not vise.joaat or #me~=16
            or read("AUDIO::IS_ANY_SPEECH_PLAYING","h->b",h)~=false
            or read("AUDIO::IS_ANY_SPEECH_PLAYING","h->b",me)~=false
            or read("AUDIO::IS_AMBIENT_SPEECH_DISABLED","h->b",h)~=false then return end
        nextSpeechTry=now+2
        -- Ask the actor's own voice once. Never interrupt or force speech.
        local context=label=="disapproval" and 0x26EE6CFC or vise.joaat("GENERIC_SHOCKED_HIGH")
        if type(context)~="number" then return end
        local b=buffer.create(128)
        buffer.writeu32(b,16,context) buffer.writeu32(b,24,0xFFFFFFFF)
        buffer.writeu32(b,28,0xA7D938A5) buffer.writeu32(b,36,4) buffer.writeu32(b,40,2)
        buffer.writestring(b,44,me)
        buffer.writeu32(b,60,2) buffer.writeu32(b,64,2)
        buffer.writeu8(b,68,1) buffer.writeu8(b,69,0) buffer.writeu8(b,70,1)
        local ok=read("AUDIO::PLAY_PED_AMBIENT_SPEECH_NATIVE","h,sbuf->b",h,b)
        if ok==true then lastSpeech=now end
        log("audience "..label.." speech accepted="..tostring(ok))
        return ok==true
    end
    function mine.wantsAudience(probe)
        return (CROWD_REACTIONS or POLICE_WARNINGS) and mine.masterMix>0 and mine.map~="Quiet"
            and (probe or mine.stage~=nil or mine.standout or mine.supportedPipe)
    end
    function mine.setAudience(crowd,police,stars)
        if crowd~=CROWD_REACTIONS or police~=POLICE_WARNINGS or stars~=POLICE_ESCALATION then
            mine.resetAudience()
            warning=nil
            CROWD_REACTIONS,POLICE_WARNINGS,POLICE_ESCALATION=crowd,police,stars
        end
    end
    -- Keep the dictionary resident while GTA blends into and out of the gesture.
    local function releaseGesture()
        local v=verify
        verify=nil
        if v and v.dict then read("STREAMING::REMOVE_ANIM_DICT","u32->",v.dict) end
    end
    local function checkReaction()
        local v=verify
        if now>=v.untilAt then
            if not v.done then crowd.note(v.r,v.label.." window expired, end unknown") end
            releaseGesture() return
        end
        if v.done or now<v.at then return end
        if not alive(v.h) or not valid(v.me) or read("ENTITY::GET_ENTITY_MODEL","h->u64",v.h)~=v.actor then
            crowd.note(v.r,"actor lost") releaseGesture() return
        end
        local playing
        if v.scenario then
            playing=read("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",v.h,v.scenario)
            if not v.started and playing~=true and now<v.deadline then v.at=now+.32 return end
        else
            playing=read("ENTITY::IS_ENTITY_PLAYING_ANIM","h,u32,u32,i32->b",v.h,v.dict,v.clip,1)
        end
        if not v.scenario and playing~=true and not v.started and not v.retry then v.retry=true v.at=now+.29 return end
        local facing=read("PED::IS_PED_FACING_PED","h,h,f32->b",v.h,v.me,55)
        local label
        if playing==true then
            label=v.started and "continuing" or "started"
            if not v.started and facing and v.talk then speak(v.h,v.me,v.label) end
            v.started=true v.last=now
        else
            label=not v.started and "never observed" or (v.last>=v.expected-.48 and "ended near expected time" or "interrupted early")
            v.done=true
        end
        v.at=now+.36
        if v.r then
            crowd.plot(v.h,v.r,v.label.." "..label)
            crowd.note(v.r,v.label.." "..label.." facing="..tostring(facing).." screen="..tostring(crowd.visible(v.h)))
        end
    end
    local function finish()
        if job and job.person and not job.chosen then job.person.cool=now+2 end
        if job and job.noticed then log("audience "..job.kind.." ended before gesture: "..job.label) end
        if job and job.police then witnessUntil=0 end
        if job and not job.chosen and job.i>0 and now>=waitUntil and CROWD_REACTIONS then
            log(string.format("audience %s checked=%d protected=%d moving=%d facingAway=%d range=%d blocked=%d other=%d",
                job.kind,job.i,job.protected,job.moving,job.turned,job.range,job.blocked,
                job.i-job.protected-job.scenario-job.moving-job.turned-job.range-job.blocked).." scenario="..job.scenario.." fanPool="..(job.fans and #job.fans or 0).." free="..(job.freeCount or 0).." voiceOnly="..(job.voiceCount or 0).." phoneBusy="..(job.phoneBusy or 0)..
                (job.nearest and string.format(" nearestBeyond=%.1fm",math.sqrt(job.nearest)) or ""))
        end
        if job and job.dict then read("STREAMING::REMOVE_ANIM_DICT","u32->",job.dict) end
        job=nil
    end
    function mine.resetAudience()
        finish()
        table.clear(crowd.fans) table.clear(crowd.booked) crowd.nextGather=0
        table.clear(crowd.pending) table.clear(crowd.people) table.clear(crowd.plots)
        crowd.count=0 crowd.car=nil crowd.request=nil
        mine.popSource,mine.popUntil=nil,nil
        onset,action,heading,spin,last,noise=nil,nil,nil,0,-100,0
        releaseGesture()
        launchScan,launchPass,witnessUntil=-100,0,0
        priorTap,held,mine.popUntil=-100,false,nil
        heardAt,heardCar,heardKind=-100,nil,nil
        ear.car,ear.speed,ear.count,ear.burstAt=nil,nil,0,-10
        lastRpm,lastAt,lastCar=0,-100,nil
        nextSample,sampleAt,warning=0,-100,nil
    end
    if vise.on_unload then
        vise.on_unload(function(why) if why~="shutdown" then finish() releaseGesture() end end)
    end
    local function safe(car)
        if not buffer or not vise.memory or not vise.memory.read or myCar()~=car then return end
        local me=mine.playerPed()
        if not valid(me) or read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)~=0
            or read("VISE::_IS_MISSION_ACTIVE","->b")~=false
            or read("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")~=false
            or read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")~=0
            or read("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS","->b")~=false
            or read("CAMERA::IS_SCREEN_FADED_IN","->b")~=true
            or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)~=true then return end
        return me
    end
    -- A short negative cache only changes order. Always revalidate the current handle.
    local busyUntil,busyCount={},0
    local function defer(h)
        if busyCount>=48 then table.clear(busyUntil) busyCount=0 end
        if not busyUntil[h] then busyCount+=1 end
        busyUntil[h]=now+3
    end
    local function nearby(me,kind)
        local out=buffer.create(1024)
        if not pcall(native.call,"PED::GET_PED_NEARBY_PEDS","h,buf,i32->",me,out,-1) then return end
        local addr=buffer.readu32(out,0)+4294967296*buffer.readu32(out,4)
        if addr<65536 or addr>=140737488351232 then return end
        local head=vise.memory.read(addr,40)
        if not head or buffer.len(head)<40 or buffer.readu32(head,16)~=16 then return end
        local total=math.min(32,buffer.readu32(head,8))
        local n=math.min((kind=="launch" or kind=="antilag" or kind=="burnout") and 16 or 12,total)
        if n==0 then return end
        if firstPed>=total then firstPed=0 end
        n=math.min(n,total-firstPed)
        local list=vise.memory.read(addr+40+16*firstPed,16*n)
        firstPed=(firstPed+n)%total
        if not list or buffer.len(list)<n*16 then return end
        local order=table.create(n)
        local headAt,tailAt=1,n
        for i=0,n-1 do
            local h=buffer.readstring(list,i*16,16)
            if now<(busyUntil[h] or 0) then order[tailAt]=h tailAt-=1
            else order[headAt]=h headAt+=1 end
        end
        return {items=order,n=n,i=0,untilAt=now+math.max(1.65,n*.09+.48),kind=kind,protected=0,scenario=0,moving=0,range=0,blocked=0,turned=0,
            partner=read("PLAYER::_GET_PARTNER_PED","->h")}
    end
    local function eligible(h,me,car,officer,canHear,context)
        local job=context or job
        if job and not officer then job.reason="protected" end
        if h==me or not alive(h) or read("PED::IS_PED_HUMAN","h->b",h)~=true
            or read("PED::IS_PED_A_PLAYER","h->b",h)~=false
            or read("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
            or read("ENTITY::_ENTITY_IS_IN_ANY_SCRIPTED_SCENE","h->b",h)~=false
            or read("PED::IS_PED_ON_FOOT","h->b",h)~=true
            or (not officer and job and h==job.partner)
            then return end
        if job and not officer then job.reason="scenario" end
        local occupied=read("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false)
        if job then job.occupied=occupied end
        if occupied~=false then
            -- Never interrupt a scenario. Allow only ambient speech from a stationary witness.
            if occupied~=true or officer or not canHear or (not job.director and not context and (now<nextSpeechTry or now-lastSpeech<15)) then return end
            defer(h)
        end
        if job and not officer then job.reason="protected" end
        if read("PED::IS_PED_DEAD_OR_DYING","h,b->b",h,true)~=false
            or read("PED::IS_PED_FLEEING","h->b",h)~=false
            or read("PED::IS_PED_RAGDOLL","h->b",h)~=false
            or read("PED::IS_PED_IN_COMBAT","h,h->b",h,me)~=false
            or read("PED::IS_PED_IN_MELEE_COMBAT","h->b",h)~=false
            or read("PED::_IS_PED_A_COP","h->b",h)~=officer
            or (not officer and read("WEAPON::IS_PED_ARMED","h,i32->b",h,7)~=false) then return end
        if job and not officer then job.reason="moving" end
        local still=read("TASK::IS_PED_STILL","h->b",h)
        local voiceOnly=occupied==true
        local stroll=false
        if officer then
            if still~=true then return end
        else
            local pace=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
            if not (pace and pace>=0) then return end
            if job and (job.noticed or context) then job.pace,job.still=pace,still end
            local limit=still==true and (job.noticed or occupied or job.director or context) and .30 or .12
            if occupied and (still~=true or pace>=limit) then return end
            if still~=true or pace>=limit then
                -- Ordinary walkers may notice a stopped car. Never animate them in motion.
                if not canHear or still~=false or pace>1.9 or read("TASK::IS_PED_WALKING","h->b",h)~=true then return end
                voiceOnly=true
                stroll=not occupied and pace<=1.85
            end
        end
        if job and not officer then job.reason="range" end
        local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if type(a)~="number" or type(x)~="number" or type(b)~="number" or type(y)~="number"
           or type(z)~="number" or type(c)~="number" or math.abs(c-z)>2.5 then return end
        local d=(a-x)^2+(b-y)^2
        -- Close bystanders may speak, but never give them a movement task.
        if not officer and canHear and d>4 and d<=12.25 then voiceOnly=true end
        if not (d>(voiceOnly and 4 or (officer and 16 or 12.25)) and d<=(officer and 324 or job.reach^2)) then
            if not officer and d>job.reach^2 then job.nearest=math.min(job.nearest or d,d) end
            return
        end
        if job and not officer then job.reason="blocked" end
        if read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,car,false,true)~=true then
            -- The driver may still be visible over a low obstruction. Require a
            -- positive forward sight test, including on the final recheck.
            if officer then return end
            if d>400 or occupied or read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,me,false,true)~=true then
                if not canHear or d>100 or read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",car,h,false,true)~=true then return end
                voiceOnly,stroll=true,false job.reverse=true
            end
        end
        return x,y,z,d,a,b,c,voiceOnly,stroll
    end
    local function play(h,me)
        local p=buffer.create(512)
        buffer.writeu32(p,8,job.dict) buffer.writeu32(p,12,job.clip)
        buffer.writef32(p,20,1) buffer.writef32(p,24,1)
        buffer.writef32(p,32,.25) buffer.writef32(p,36,.25)
        buffer.writei32(p,40,job.ms) buffer.writef32(p,80,.25)
        if pcall(native.call,"0xB818030E885E113A","h,buf->",h,p) then
            verify={at=now+.32,h=h,me=me,dict=job.dict,clip=job.clip,label=job.label,kind=job.kind,
                untilAt=now+.4+job.ms*.001,talk=job.talk,actor=job.actor,r=job.person,expected=now+job.ms*.001}
            crowd.note(job.person,job.label.." requested")
            job.dict=nil
            log("audience "..job.kind.." requested "..job.label)
            return true
        else
            log("audience animation request failed "..job.label)
        end
    end
    local function warn(h,car)
        witnessUntil=0
        officerUntil=now+45 -- Do not retry a failed notice on each loud event.
        if not vise.gameui or not vise.gameui.notice then return end
        local ok,id=pcall(vise.gameui.notice,"tip","","Police warning: ease off the throttle and move on.",nil,4)
        if ok and type(id)=="number" and id>0 then
            officerUntil=now+120
            if POLICE_ESCALATION and mine.map=="Show" and mine.localDriver then
                local actor=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
                if type(actor)=="string" and actor:find("[1-9a-fA-F]") then
                    warning={h=h,actor=actor,car=car,at=now,again=0}
                end
            end
            log("audience officer warning requested")
            finish()
        end
    end
    local function markWitness(h,seconds)
        slot=slot%12+1
        recent[slot]={h=h,untilAt=now+(job.person and (seconds==42 and 14 or 5) or seconds)}
        waitUntil=now+(job.launch and (mine.map=="Show" and 4.8 or 5.4) or job.strong and 5.5 or 8)
            +(slot*7+math.floor(now))%4
        -- A voice uses its own 15 s cooldown. Leave room for a different spectator.
        if seconds==32 then waitUntil=now+2.6 end
        job.chosen=true
        if job.person then job.person.cool=now+(seconds==42 and 14 or 5) waitUntil=now+(seconds==42 and 3.6 or 2.8) end
        if job.launch then heardCar=nil end
    end
    -- Reject turning spectators independently of heading units and the wrap boundary.
    local function spectatorDirection(fx,fy,dx,dy,approach)
        if type(fx)~="number" or type(fy)~="number" then return end
        local n=fx*fx+fy*fy
        if not (n>.25 and n<1.1) then return end
        local r=1/math.sqrt(n)
        fx,fy=fx*r,fy*r
        local dot=fx*dx+fy*dy
        if dot>0 and dot*dot >= (approach and .94147 or .32898)*(dx*dx+dy*dy) then return fx,fy end
    end
    local function settledActor(j,a,b,fx,fy)
        return (a-j.ax)^2+(b-j.ay)^2<=.0064 and fx*j.fx+fy*j.fy>=.990268
    end
    local function watching(h,x,y,a,b)
        local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
        return spectatorDirection(fx,fy,x-a,y-b,false)~=nil
    end
    -- Only a forward or side view can qualify. Never force a U-turn.
    local function sideAngle(fx,fy,dx,dy)
        if type(fx)~="number" or type(fy)~="number" then return end
        local n=fx*fx+fy*fy
        if not (n>.25 and n<1.1) then return end
        local r=1/math.sqrt(n)
        local dot=(fx*dx+fy*dy)*r
        local d=dx*dx+dy*dy
        if d>=16 and d<=576 and dot>=0 and dot*dot<.32898*d then return fx*r,fy*r end
    end
    local function nextSpectator()
        if job.person or job.i>=job.n or job.chosen or job.retryActor or job.speed>2 then finish() return end
        if job.dict then read("STREAMING::REMOVE_ANIM_DICT","u32->",job.dict) end
        job.retryActor=true job.turn=nil
        job.target,job.dict,job.step,job.film,job.settled,job.actor=nil,nil,nil,nil,nil,nil
        job.untilAt=now+.18+.09*(job.n-job.i)
    end
    local function prepare(h,me,d,a,b,c,z)
        local nextSlot=slot%12+1
        local attitude=job.person and job.person.trait or 50
        local pick=(math.floor(now*173)+nextSlot*41+attitude)%100
        local moving=job.sliding
        -- Keep personality independent of the phone/cheer choice even on sustained pops.
        local annoyed=(attitude<14 and noise>=2) or (noise>=5 and attitude<26)
        local stationary=not moving and job.speed<.35 and job.kind~="burnout"
        job.talk=(pick%3==1 or annoyed)
        job.film=not annoyed and not moving and job.speed<.35 and pick<(job.strong and 65 or 42)
        if job.test then
            job.film=job.test=="film" annoyed=job.test=="disapproval" job.talk=false pick=42
        end
        job.target=h
        job.actor=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if annoyed then
            job.dict,job.clip,job.ms,job.label=0x1FAB9236,0xCC09DBB8,2200,"disapproval"
        elseif pick>=83 and job.strong then
            job.dict,job.clip,job.ms,job.label=0x0E825C28,0x45B526D4,2100,"jump"
        else
            job.dict,job.clip,job.ms,job.label=nil,nil,3800,"cheer"
        end
        job.ms+=((nextSlot*17+pick)%5-2)*85
        local slow=not job.test and not job.noticed and stationary and not job.strong and not annoyed and not job.film and not job.launch and pick%3==0
            and d>49 and d<144 and math.abs(c-z)<.9 and read("TASK::IS_PED_STILL","h->b",h)==true
        if slow and read("PED::IS_PED_FACING_PED","h,h,f32->b",h,me,14)==true then
            -- Delay until both ends are settled, never chain a walk to a phone or gesture.
            job.dict,job.label,job.step=nil,"approach",true
            job.start,job.untilAt=now+.32,now+.85
            return
        end
        if job.person then
            crowd.note(job.person,"preparing "..(job.film and "film" or job.label))
            crowd.plot(h,job.person,"* "..(job.film and "film" or job.label))
        end
        if job.noticed then
            log("audience "..job.kind.." selected "..(job.film and "phone" or job.label))
        end
        if job.film or job.label=="cheer" then
            job.dict,job.label=nil,job.film and "film" or "cheer"
            job.start,job.untilAt=now+(job.noticed and .09 or .16),now+(job.noticed and .34 or .85)
            return
        end
        if read("STREAMING::DOES_ANIM_DICT_EXIST","u32->b",job.dict)~=true then
            log("audience missing dictionary "..job.label) job.dict=nil nextSpectator() return
        end
        read("STREAMING::REQUEST_ANIM_DICT","u32->",job.dict)
        job.start=now+(job.noticed and .09 or .16)
        job.untilAt=job.start+(job.noticed and .25 or .75)
    end
    local function choose(h,me,car,voicePass)
        if h==me or crowd.booked[h] or not alive(h) then return end
        local cop=read("PED::_IS_PED_A_COP","h->b",h)
        if cop==nil then return end
        if cop then
            -- Never give a cop a task or change a pursuit. Only a nearby witness counts.
            if job.police and now<witnessUntil and mine.localDriver and POLICE_WARNINGS and noise>=4
                and now>=officerUntil and not warning and eligible(h,me,car,true) then
                warn(h,car)
            end
            return
        end
        if job.officerOnly or job.chosen or not CROWD_REACTIONS or (now<waitUntil and not job.test) then return end
        if not job.test then for _,r in recent do if r.h==h and now<r.untilAt then return end end end
        local mayNotice=job.test or audible(job) or (job.kind=="rev" and job.speed<.35)
        local x,y,z,d,a,b,c,walking,stroll=eligible(h,me,car,false,mayNotice)
        if not x then
            if job.reason=="scenario" or job.reason=="protected" then defer(h) end
            if not voicePass then job[job.reason]+=1 end return
        end
        local busy=read("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE","h->b",h)
        if busy~=false or read("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK","h,b->b",h,false)~=false then job.phoneBusy=(job.phoneBusy or 0)+1 return end
        if not voicePass then
            if walking then job.voiceCount=(job.voiceCount or 0)+1
            else job.freeCount=(job.freeCount or 0)+1 end
        end
        local facing=not walking and not voicePass and job.speed<=2 and watching(h,x,y,a,b)
        if job.speed>2 and not voicePass then
            -- The car will be gone by the end of a full page. No animation on a passing target.
            if audible(job) and now-lastSpeech>=15 and speak(h,me,job.kind) then markWitness(h,32) end
            return
        end
        if not voicePass and not facing and (not walking or stroll)
            and job.speed<.35 and not job.sliding and mayNotice and d>=16 and d<=576
            and (not job.turnCandidate or (job.walker and not walking) or
                (stroll and job.walker and d<job.turnDist)) then
            local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
            local rawX,rawY=fx,fy
            fx,fy=sideAngle(fx,fy,x-a,y-b)
            if stroll and d>=25 and d<=(job.strong and 576 or 324) then
                if not fx then fx,fy=spectatorDirection(rawX,rawY,x-a,y-b,false) end
                if fx and read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false then fx=nil end
            elseif stroll then fx=nil end
            if fx then
                job.turnCandidate,job.turnDist=h,d
                job.walker=stroll
                job.turnAt=now
                job.turnModel=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
                job.turnX,job.turnY,job.turnFX,job.turnFY=a,b,fx,fy
            end
        end
        if voicePass or walking or facing~=true then
            if not voicePass and not walking and facing~=true then job.turned+=1 end
            if (audible(job)) and d<=job.reach^2 and now-lastSpeech>=15 then
                if voicePass then
                    if read("ENTITY::GET_ENTITY_MODEL","h->u64",h)==job.witnessModel and job.witnessModel
                        and speak(h,me,job.kind) then markWitness(h,32) end
                elseif not job.witness or d<job.witnessD then
                    job.witness,job.witnessD=h,d
                    job.witnessModel=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
                end
            end
            return
        end
        prepare(h,me,d,a,b,c,z)
    end
    local function classify(car,speed,pull)
        local burning=speed<11 and read("VEHICLE::IS_VEHICLE_IN_BURNOUT","h->b",car)==true
        if burning then
            -- A spinning burnout may develop into a donut below.
            if speed<2 then heading,spin=nil,0 return "burnout" end
        elseif speed<=2 then heading,spin=nil,0 return "rev" end
        local vx,vy,vz=read("ENTITY::GET_ENTITY_SPEED_VECTOR","h,b->v3",car,true)
        if pull and not burning and type(vx)=="number" and type(vy)=="number" and type(vz)=="number"
            and vy>.88*speed and vy<1.12*speed and math.abs(vx)<.24*speed and math.abs(vz)<3 then
            heading,spin=nil,0 return "pull"
        end
        if type(vx)~="number" or type(vy)~="number" or type(vz)~="number" or not
            (math.abs(vz)<2.8 and math.abs(vx)>math.max(1.85,.33*speed) and vy>-.5 and
             vx*vx+vy*vy<1.45*speed*speed and vx*vx+vy*vy>.60*speed*speed) then
            heading,spin=nil,0
            return burning and "burnout" or nil
        end
        local h=read("ENTITY::GET_ENTITY_HEADING","h->f32",car)
        if type(h)~="number" or not (h>=-360 and h<=360) then heading,spin=nil,0 return end
        if heading then
            local d=(h-heading+180)%360-180
            if math.abs(d)>65 or math.abs(d)<2.5 or d*spin<0 then spin=0
            else spin=math.clamp(spin+d,-360,360) end
        end
        heading=h
        if speed<14 and math.abs(spin)>=105 then return "donut" end
        if burning then return "burnout" end
        if speed>=4.5 and math.abs(spin)>=12 then return "drift" end
    end
    mine.revEnabled,mine.scEnabled,mine.revMix,mine.scMix=true,true,1,1
    local function sample(car,rpm,speed,gas)
        if now-last>12 then noise,warning,witnessUntil=0,nil,0 end
        if not mine.localDriver then warning,witnessUntil=nil,0 end
        if warning and (now-warning.at>18 or now-last>4 or car~=warning.car) then warning=nil end
        -- A real player pop can land after the pedal comes up. Consume it once.
        local popped=mine.popUntil and now<=mine.popUntil and speed>=0 and speed<36 and mine.popMix>0
        local source=mine.popSource
        mine.popUntil,mine.popSource=nil,nil
        -- A short civilian memory only. Never count this as a second police beat.
        if popped and CROWD_REACTIONS then
            ear.count=now-ear.burstAt<1.2 and math.min(3,ear.count+1) or 1
            ear.burstAt=now
            if source=="launch" or source=="antilag" or heardCar~=car or (heardKind~="launch" and heardKind~="antilag") or now-heardAt>2.45 then
                heardAt,heardCar,heardKind=now,car,source or "pop"
                launchPass=0
            end
        end
        if heardCar and (heardCar~=car or mine.popMix<=0 or now-heardAt>(speed>2 and .45 or (heardKind=="launch" or heardKind=="antilag") and 2.45 or 1.05)) then heardCar=nil end
        local echo=heardCar==car and CROWD_REACTIONS
        local share=math.clamp((rpm-IDLE)/math.max(3000,mine.engine.red-IDLE),0,1)
        local blower=mine.supportedPipe and mine.pipeBoost==2 and mine.scEnabled and mine.scMix>0
            and speed<=2 and gas>.17 and rpm>1550 and share>.13
        -- Keep brake evidence independent of the primary sound (often anti-lag).
        local braced=false
        if speed>=0 and speed<=2 and share>=.25 and rpm>1750 and mine.revEnabled and mine.revMix>0 then
            local brake=drive.axis(car,drive.brake) or 0
            local pedal=gas
            if mine.localDriver and (brake<.35 or pedal<.38) then
                local lt=read("PAD::GET_CONTROL_NORMAL","i32,u32->f32",0,0x6E1F639B)
                local rt=read("PAD::GET_CONTROL_NORMAL","i32,u32->f32",0,0x5B9FD4E2)
                if type(lt)=="number" and type(rt)=="number" and lt>=.35 and lt<=1.001 and rt>=.38 and rt<=1.001 then
                    brake,pedal=lt,rt
                end
            end
            braced=brake>=.35 and pedal>=.38
        end
        if braced and (ear.brakeCar~=car or now-(ear.brakeAt or -10)>2) then
            log(string.format("audience braced rpm=%.0f speed=%.2f burst=%s",rpm,speed,tostring(source or heardKind)))
            ear.brakeAt,ear.brakeCar=now,car
        end
        local loud=gas>.48 and rpm>math.max(2450,mine.engine.red*.43)
        local regular=mine.revEnabled and mine.revMix>0 and (loud or (speed<=2 and gas>.21 and share>.20 and rpm>1750))
        local feather=mine.revEnabled and mine.revMix>0 and speed<=1.25 and rpm>1450 and gas>.08
            and lastCar==car and now-lastAt<.36 and rpm-lastRpm>230
        lastRpm,lastAt,lastCar=rpm,now,car
        local pull=accelerating(car,speed,gas,share) and mine.revEnabled and mine.revMix>0
        local revving=speed>=0 and ((speed<22 and (regular or blower or feather or braced)) or pull)
        local impact=math.clamp(.45*share+.32*gas+.09*(mine.pipeLevel or 0)+
            (mine.standout and .08 or 0)+(blower and .13 or 0),0,1)
        local tap=revving and speed<=2 and not held
        local double=tap and now-priorTap<=1.35 and now-priorTap>=.24
        if tap then priorTap=now elseif speed>2 then priorTap=-100 end
        held=revving
        if not (revving or popped or echo or now<witnessUntil) then
            heading,spin,onset,action=nil,0,nil,nil
            return
        end
        if now-sampleAt>.33 then heading,spin,onset,action=nil,0,nil,nil end
        sampleAt=now
        local kind=classify(car,speed,pull)
        if not kind and (popped or echo) then kind="pop" end
        if not kind then onset,action=nil,nil return end
        if kind~=action then
            if not (kind=="donut" and action=="drift") then onset=now end
            action=kind
        end
        -- Use vehicle load even when the brake prevents wheelspin. No launch/audio writes.
        local brakeRev=braced and kind=="rev" and (mine.engine.staged or 0)==0
        local hard=kind=="rev" and regular and gas>=.5 and share>=.38
        local strong=popped or double or braced or hard or kind~="rev" or (impact>=.64 and share>=.25)
        local trigger=popped and (source or "pop") or brakeRev and "braced" or (double or (feather and kind=="rev" and not blower and not hard)) and "blips" or
            (kind=="rev" and blower and "supercharger") or kind
        if not popped and kind=="rev" and speed<=2 and gas>=.75 and mine.localDriver and not braced
            and (mine.engine.staged or 0)==0 and read("PAD::IS_CONTROL_PRESSED","i32,u32->b",0,HANDBRAKE)==true then
            trigger,strong="held",true
        end
        local dwell=kind=="pull" and .14 or kind~="rev" and .54 or strong and .15 or .27
        if not popped and not double and not echo and now>=witnessUntil and not (feather and kind=="rev") and now-onset<dwell then return end
        -- Keep officer escalation on the original loud sustained inputs only.
        local policeBeat=kind~="pull" and kind~="pop" and (mine.stage~=nil or mine.standout) and (drivingPops or LAUNCH_POPS or limiterPops) and ((popped and speed<=2) or (loud and (double or now-onset>=(kind=="rev" and .38 or .54))))
            and now-last>=2.1
        if policeBeat then
            noise=math.min(6,noise+1) last=now
            if POLICE_WARNINGS and mine.localDriver and noise>=4 and now>=officerUntil and not warning then
                witnessUntil=now+1.55
                if job then job.police=true end
            end
        end
        if warning and policeBeat then
            local me=safe(car)
            if not me or not mine.localDriver or mine.map~="Show" or not POLICE_ESCALATION
                or not eligible(warning.h,me,car,true)
                or read("ENTITY::GET_ENTITY_MODEL","h->u64",warning.h)~=warning.actor then
                warning=nil return
            end
            warning.again+=1
            if now-warning.at>=7 and warning.again>=3 then
                warning=nil
                if POLICE_ESCALATION and mine.localDriver and read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)==0 then
                    if pcall(native.call,"PLAYER::SET_PLAYER_WANTED_LEVEL","h,i32->",me,1) then
                        log("audience requested one star after ignored warning")
                    end
                end
            end
            return
        end
        local policeSearch=now<witnessUntil and POLICE_WARNINGS and mine.localDriver and not warning and now>=officerUntil
        local report=echo and now>=waitUntil
        if report then
            strong,trigger=true,heardKind
        elseif not popped and not double and speed<=2 and gas>=.50 and kind=="rev"
            and LAUNCH_POPS and (mine.engine.staged or 0)>0 and now-onset<.34 and not policeBeat then
            return -- give a staged launch time to declare itself before a blower reaction
        end
        local launchReport=report and (trigger=="launch" or trigger=="antilag")
        local radius=reach(car,trigger,share,gas,now-onset)
        if (hard or braced) and (trigger=="rev" or trigger=="supercharger") then
            radius=math.max(radius,reach(car,"held",share,gas,now-onset))
        end
        -- Upgrade an in-flight soft scan rather than scheduling a second crowd.
        if job and not job.target and not job.chosen and not job.launch and not job.test
            and not job.officerOnly and speed<=2 and strong and not job.strong and not launchReport
            and (job.kind=="blips" or job.kind=="rev" or job.kind=="supercharger") then
            job.kind=trigger
        end
        if job and braced and not job.test and not job.target and not job.chosen then
            job.braced=true
            job.strong=true
            job.reach=math.max(job.reach,reach(car,"braced",share,gas,now-onset))
        end
        if job and not job.target and not job.chosen and job.kind==trigger then
            job.reach=math.max(job.reach,radius)
            job.strong=job.strong or strong
        end
        if launchReport and job and not job.target and not job.chosen and not job.launch then
            job.launch,job.strong,job.kind=true,true,trigger
            job.reach,job.speed,job.officerOnly=radius,speed,false
            launchScan,launchPass=now,1
        end
        if job or (launchReport and now-launchScan<1.18) or (not launchReport and now<nextScan and not policeSearch)
            or ((not CROWD_REACTIONS or now<waitUntil) and not policeSearch) then return end
        nextScan=now+(report and 1.42 or trigger=="blips" and 1.65 or strong and 2.15 or 3)
        local me=safe(car)
        if not me then noise,last=0,-100 return end
        if launchReport then
            launchScan,launchPass=now,launchPass+1
            if launchPass>=2 then heardCar=nil end
        elseif report then heardCar=nil end
        job=nearby(me,trigger)
        if policeSearch and not job then witnessUntil=0 end
        if job then
            job.strong,job.speed,job.launch,job.reach=strong,speed,launchReport,radius
            job.braced=braced
            job.sliding=kind=="drift" or kind=="donut"
            job.kind=trigger
            job.police=policeSearch
            job.officerOnly=policeSearch and not (popped or revving or echo)
            if policeSearch then witnessUntil=math.min(witnessUntil,now+1.1) end
            log(string.format("audience scan %s candidates=%d reach=%.1fm speed=%.1f",trigger,job.n,radius,speed))
        end
    end
    -- Bound the observations for each task. No repeated turn requests.
    -- VI 1.0.2.1 native script func_00A9F1. Finite gaze at the driver,
    -- independent of locomotion. No indefinite look or ambient task clear.
    function crowd.look(h,me,ms)
        if type(me)~="string" or #me~=16 then return false end
        local p=buffer.create(128)
        buffer.writestring(p,16,me)
        buffer.writei32(p,32,21030) buffer.writei32(p,36,32) buffer.writei32(p,44,ms)
        for i,n in {2,0,1,1,0,3,2,2,3,0,0,3,2,3,3} do buffer.writei32(p,44+i*4,n) end
        return pcall(native.call,"IK::_INVERSE_KINEMATICS_REQUEST_LOOK_AT","h,buf->",h,p)
    end
    function crowd.step(car,speed)
        local q=crowd.pending[1]
        if not q or now<q.at then return end
        table.remove(crowd.pending,1)
        local h,r=q.h,q.r
        if crowd.booked[h] or q.car~=car or now>q.expire or not alive(h) or read("ENTITY::GET_ENTITY_MODEL","h->u64",h)~=r.actor then return end
        local me=safe(car)
        if not me then return end
        local x,y,z,d,a,b,c=eligible(h,me,car,false,true,q)
        if not x or q.reverse or d<9 or read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false then return end
        if q.check then
            local seen=read("TASK::_IS_PED_LOOKING_AT_COORD","h,v3,f32->b",h,x,y,z+.8,2.0)
            crowd.note(r,"look probe="..tostring(seen))
            crowd.plot(h,r,"look? "..tostring(seen))
            if not q.test and q.activity~="phone" and (q.strong and r.trait%3==0 or not q.strong and seen==true and r.trait%6==0) and speed<.35 then
                speak(h,me,r.trait<20 and "disapproval" or "surprise")
            end
            return
        end
        if speed>2 or now<r.cool or now<(r.lookCool or 0) or now<crowd.nextLook or (q.test and not crowd.visible(h)) then return end
        local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
        if not fy or fx*(x-a)+fy*(y-b)<-.15*math.sqrt(d) then return end
        local ms=math.floor(1150+math.min(3,r.heat)*380)
        local ok=crowd.look(h,me,ms)
        r.lookCool=now+2.2+(r.trait%4)*.36 crowd.nextLook=now+.36
        crowd.note(r,string.format("%s %.1fm %s look request=%s %dms",q.activity,math.sqrt(d),crowd.visible(h) and "screen" or "off",tostring(ok),ms))
        crowd.plot(h,r,"look "..q.activity)
        if ok then
            q.check=true q.at=now+.68 q.expire=now+ms*.001
            table.insert(crowd.pending,q)
        end
    end
    -- KZIOX street fan scheduling, bounded and independent of burst/gesture jobs.
    function crowd.gather(car)
        local list=job.fans
        if not list or (not job.test and now<crowd.nextGather) then return end
        table.sort(list,function(a,b)return a.score<b.score end)
        local added=0
        for _,v in list do
            if added>=(job.test and 1 or 4) or #crowd.fans>=6 then break end
            local r=v.r
            local power=math.min(8,math.max(r.heat,noise))
            -- Prefer one available Redline spectator after sustained noise. Other fans keep KZ odds.
            local first=added==0 and job.strong and (job.launch or r.heat>=4)
            local chance=math.clamp(.25+.12*power+(job.launch and .14 or job.strong and .07 or 0),.25,job.launch and .92 or .84)
            if not crowd.booked[v.h] and (job.test or first or ((job.strong or r.heat>=1.9) and math.random()<chance)) then
                local roll=math.random()
                v.kind=job.test or (roll<.75 and "film" or "cheer")
                v.at=now+.15+.9*math.random()
                v.expire=v.at+2.35
                v.phase="turn"
                r.cool=now+25 r.selected=true
                crowd.booked[v.h]=true
                table.insert(crowd.fans,v)
                added+=1
                crowd.note(r,"queued "..v.kind.." "..v.desc.." source="..job.kind..(job.braced and " +braced" or ""))
                crowd.plot(v.h,r,"* "..v.kind)
            end
        end
        if added>0 then crowd.nextGather=now+1.6 end
        if job.test and added==0 then crowd.status="No available spectator" end
    end
    function crowd.advance(car,speed)
        if now<crowd.nextFan then return end
        for i,v in crowd.fans do
            if now<v.at then continue end
            crowd.nextFan=now+.04
            local h,r=v.h,v.r
            local function drop(reason)
                crowd.note(r,v.kind.." "..reason)
                crowd.booked[h]=nil table.remove(crowd.fans,i)
                if not v.started then r.cool=now+3 end
            end
            if car~=v.car or not alive(h) or read("ENTITY::GET_ENTITY_MODEL","h->u64",h)~=r.actor then drop("actor lost") return end
            if v.phase=="watch" then
                local active=read("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",h,v.hash)
                if active==true then
                    if v.missed then
                        crowd.note(r,v.kind.." probe recovered")
                        v.missed=nil
                    end
                    if not v.started or not v.held then
                        crowd.note(r,v.kind..(v.started and " continuing" or " started").." facing="..tostring(read("PED::IS_PED_FACING_PED","h,h,f32->b",h,v.me,55)).." visible="..tostring(crowd.visible(h)))
                    end
                    v.held=v.started v.started=true v.last=now
                    crowd.plot(h,r,v.kind.." active")
                elseif v.started then
                    if not v.missed and now>=v.expected-.55 then drop("ended") return end
                    -- Don't release ownership on one missing hash. Never restart a task.
                    if not v.missed then v.missed=now v.unknown=active==nil v.at=now+.24 return end
                    local phone=read("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE","h->b",h)
                    local other=read("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,true)
                    local flee=read("PED::IS_PED_FLEEING","h->b",h)
                    local pace=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
                    local why=(v.unknown or active==nil) and "unreadable" or "interrupted"
                    drop(string.format("%s after=%.2fs phone=%s scenario=%s fleeing=%s pace=%.2f carSpeed=%.2f visible=%s",
                        why,v.missed-v.begin,tostring(phone),tostring(other),tostring(flee),pace or -1,speed,tostring(crowd.visible(h))))
                    return
                elseif now>=v.deadline then drop("not observed") return end
                if now>v.expected+1.5 then drop("still active at last check") return end
                v.at=now+.45 return
            end
            if speed>=2 or now>v.expire or (v.test and crowd.modes[crowd.mode]~=v.test) then drop("cancelled") return end
            local me=safe(car)
            if not me then drop("unsafe") return end
            v.reverse=false
            local x,y,z,d,a,b,c,voice,walk=eligible(h,me,car,false,true,v)
            -- A turning walker can be neither walking nor still. Wait without issuing another task.
            if not x and v.reason=="moving" and v.occupied==false
                and (v.waits or 0)<5 and v.pace and v.pace<=1.9 then
                v.waits=(v.waits or 0)+1
                if not v.grace then crowd.note(r,v.kind.." awaiting stop") end
                v.grace=true v.ax=nil v.at=now+.14 return
            end
            -- Recheck a passing obstruction without ever animating through it.
            local obscured=(not x and v.reason=="blocked") or (x and (v.reverse or not crowd.visible(h)))
            if obscured and v.occupied==false and (v.sightWaits or 0)<3 then
                v.sightWaits=(v.sightWaits or 0)+1
                v.ax=nil v.at=now+.15 return
            end
            if not x or obscured then drop("lost eligibility "..(obscured and "sight" or tostring(v.reason))) return end
            if v.occupied or read("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,true)~=false then drop("busy scenario") return end
            if d<=6.25 or d>=400 then drop("outside safe range") return end
            if read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false then drop("road") return end
            if read("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE","h->b",h)~=false
                or read("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK","h,b->b",h,false)~=false then drop("busy phone") return end
            local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
            if not fy or fx*(x-a)+fy*(y-b)<0 then drop("behind") return end
            if v.phase=="turn" then
                if walk or not watching(h,x,y,a,b) then
                    if not pcall(native.call,"TASK::TASK_TURN_PED_TO_FACE_ENTITY","h,h,i32,f32,f32,f32->",h,car,1100,0,0,0) then drop("turn unavailable") return end
                end
                v.phase="settle" v.at=now+.84 v.due=now+1.1 v.expire=now+2.35
                crowd.note(r,v.kind.." orient") return
            end
            if walk or (v.pace or 99)>.12 or read("TASK::IS_PED_STILL","h->b",h)~=true or not watching(h,x,y,a,b)
                or read("AUDIO::IS_ANY_SPEECH_PLAYING","h->b",h)~=false then
                v.ax=nil v.at=now+.12 return
            end
            if not v.ax or not settledActor(v,a,b,fx,fy) or now-v.since>.4 then
                v.ax,v.ay,v.fx,v.fy,v.since=a,b,fx,fy,now
                v.at=math.max(v.due,now+.15) return
            end
            v.hash=v.kind=="film" and 0xF7356024 or 0x739EC644
            local ms=math.floor(7000+5000*math.random())
            if not pcall(native.call,"TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,v.hash,ms,true,0,math.atan2(a-x,y-b),false) then drop("failed") return end
            v.phase="watch" v.begin=now v.me=me v.at=now+.4 v.deadline=now+2 v.expected=now+ms*.001
            crowd.note(r,v.kind.." requested "..ms.."ms")
            return
        end
    end
    function crowd.rank(h,me,car)
        if h==me or not alive(h) or h==job.partner or crowd.booked[h] then return end
        local actor=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if type(actor)~="string" then return end
        local r=crowd.person(h,actor)
        if not job.test and now<r.cool then crowd.plot(h,r,"cooldown") return end
        job.reverse=false
        local x,y,z,d,a,b,c,voice,walk=eligible(h,me,car,false,true)
        if not x or job.reverse then
            local why=job.reverse and "no direct LOS" or job.reason
            job[job.reverse and "blocked" or job.reason]+=1
            r.cool=now+(why=="protected" and 3 or .75)
            crowd.plot(h,r,why)
            return
        end
        local on=crowd.visible(h)
        local phone=read("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE","h->b",h)~=false or read("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK","h,b->b",h,false)~=false
        local activity=phone and "phone" or job.occupied and "scenario" or walk and "walk" or voice and "busy" or "free"
        if phone then job.phoneBusy=(job.phoneBusy or 0)+1
        elseif job.occupied then job.scenario+=1
        elseif voice then job.voiceCount=(job.voiceCount or 0)+1
        else job.freeCount=(job.freeCount or 0)+1 end
        local dist=math.sqrt(d)
        local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
        if not fy or not fx or fx*(x-a)+fy*(y-b)<-.15*dist then crowd.plot(h,r,"behind") return end
        local facing=spectatorDirection(fx,fy,x-a,y-b,false)~=nil
        local intensity=job.launch and 3 or job.strong and 2.35 or 1
        if now-r.seen>1.05 then
            r.heat=math.min(5,math.max(0,r.heat-(now-r.seen)*.105)+intensity)
            r.seen=now
        end
        r.last=now r.selected=false
        local stage=math.min(3,math.floor(r.heat+.35))
        local desc=string.format("%.0fm %s %s L%d",dist,on and "vis" or "off",activity,stage)
        crowd.plot(h,r,desc)
        if job.test and not on then return end
        if read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false then crowd.plot(h,r,"road") return end
        local score=dist+(on and 0 or 60)+(facing and 0 or 3)+(walk and 4 or 0)-r.heat
        if job.test then score=dist end
        if job.test and (read("AUDIO::IS_ANY_SPEECH_PLAYING","h->b",h)~=false and job.test~="glance") then crowd.plot(h,r,"speaking") return end
        local item={h=h,r=r,score=score,desc=desc,activity=activity,car=car,reach=job.reach,partner=job.partner,test=job.test,strong=job.strong,a=a,b=b}
        if job.test~="glance" and job.test~="disapproval" and on and not phone and not job.occupied
            and d>6.25 and d<400 and (not voice or walk or d<=12.25)
            and fx*(x-a)+fy*(y-b)>=0 then
            job.fans=job.fans or {}
            table.insert(job.fans,item)
        end
        local full=not phone and not job.occupied and (not voice or walk and d>=25 and d<=(job.strong and 576 or 324))
            and (facing or sideAngle(fx,fy,x-a,y-b)) and (not walk or job.speed<.35)
            and (not job.sliding or facing and not walk) and not verify
            and (job.test or r.heat>=1.38+r.trait*.007)
        if job.test=="film" then full=full and facing and not walk end
        if full and job.test~="glance" and on and (not job.best or score<job.best.score) then job.best=item end
        if now>=(r.lookCool or 0) and (not job.test or job.test=="glance") and (on or r.trait%4==0) and (not job.test or now>=r.cool) then
            local list=job.looks
            if not list then list={} job.looks=list end
            table.insert(list,item)
        end
    end
    function crowd.commit(me,car,speed)
        local pick=job.best
        if job.test~="disapproval" then pick=nil end
        job.best=nil
        if speed>2 or job.chosen or job.officerOnly or (job.test and crowd.modes[crowd.mode]~=job.test) then return end
        crowd.gather(car)
        if job.test=="film" or job.test=="cheer" then
            if not job.fans then crowd.status="No eligible visible "..job.test.." target" end
            return
        end
        local count=0
        if job.looks then
            table.sort(job.looks,function(a,b)return a.score<b.score end)
            for _,v in job.looks do
                if count>=(job.test and 1 or job.strong and 2 or 1) or #crowd.pending>=3 then break end
                if not crowd.booked[v.h] and v~=pick and not (pick and v.h==pick.h) and (not pick or v.score<60) then
                    v.at=now+count*.53 v.expire=v.at+.55
                    table.insert(crowd.pending,v) count+=1
                    if pick and (v.a-pick.a)^2+(v.b-pick.b)^2<36 then v.r.heat=math.min(5,v.r.heat+.45) end
                    if not pick then pick=v end
                end
            end
            job.looks=nil
        end
        if not pick then
            if job.test then crowd.status="No eligible visible "..job.test.." target" log("audience test "..crowd.status) end
            return
        end
        local r,h=pick.r,pick.h
        if not alive(h) or read("ENTITY::GET_ENTITY_MODEL","h->u64",h)~=r.actor or not crowd.visible(h) then return end
        if table.find(crowd.pending,pick) then return end
        r.selected=true job.person=r
        crowd.note(r,"selected "..pick.desc.." "..job.kind)
        crowd.plot(h,r,"* "..pick.desc)
        choose(h,me,car)
    end
    local function observe(reason)
        job.probes+=1
        if job.probes>=5 or now-job.turnStarted>1.24 then
            log(string.format("audience %s no steady pause: %s speed=%.2f still=%s",job.kind,reason,job.pace or -1,tostring(job.still)))
            finish()
            return
        end
        job.settled,job.sideAt=nil,nil
        job.start=now+.16
    end
    local function update(car,rpm,speed,gas)
        if crowd.request then
            if now>crowd.request then crowd.request=nil crowd.status="Test expired, stop safely and retry"
            elseif speed<.35 and not job and not verify and now>=crowd.scan and safe(car) then
                local test=crowd.modes[crowd.mode]
                crowd.request=nil crowd.scan=now+5
                job=nearby(safe(car),"launch")
                if job then
                    job.test,job.kind,job.speed,job.reach,job.strong,job.director=test,"test",speed,40,true,true
                    job.launch=false
                else crowd.status="No pedestrians nearby" end
            end
        end
        if now>=nextSample and not (job and job.test) then
            nextSample=now+.15
            sample(car,rpm,speed,gas)
        end
        if not job or now<nextProbe then return end
        nextProbe=now+.05
        if now>job.untilAt or speed>=36 or (speed>2 and job.target and job.speed<=2) then
            if job.target then log("audience timed out "..job.label) end
            finish() return
        end
        if job.noticed and (speed>=.35 or job.noticeCar~=car or not CROWD_REACTIONS) then
            log("audience "..job.kind.." follow-up canceled: car moved or disabled")
            finish() return
        end
        if job.target and job.person and job.actor and (not alive(job.target) or read("ENTITY::GET_ENTITY_MODEL","h->u64",job.target)~=job.actor) then finish() return end
        if job.target and now<job.start then return end
        if speed>2 or not job.target then job.speed=speed end
        if not job.target and job.i>=job.n and not job.witness and not job.turnCandidate and not job.director then finish() return end
        local me=safe(car)
        if not me then mine.resetAudience() return end
        if job.test and (speed>=.35 or crowd.modes[crowd.mode]~=job.test) then finish() return end
        if not job.target and job.i>=job.n then
            if job.director then
                job.director=nil
                crowd.commit(me,car,speed)
                if not job or job.target then return end
            end
            if job.turnCandidate and job.turnModel and speed<.35 and not verify and not job.chosen and (job.test or now>=waitUntil) then
                job.target,job.actor,job.turn,job.label=job.turnCandidate,job.turnModel,true,"turn"
                job.turnCandidate=nil
                job.settled=true job.ax,job.ay,job.fx,job.fy=job.turnX,job.turnY,job.turnFX,job.turnFY
                job.start,job.untilAt=now+.18,now+.75
                return
            end
            if job.witness and speed<=2 and not verify and not job.chosen then choose(job.witness,me,car,true) end
            finish() return
        end
        if job.target then
            local h=job.target
            if job.dict and read("STREAMING::HAS_ANIM_DICT_LOADED","u32->b",job.dict)~=true then return end
            local x,y,z,d,a,b,c,voice,stroll=eligible(h,me,car,false,job.turn and job.walker)
            if not x and job.label=="settle" and job.reason=="moving" then observe("moving") return end
            if voice and not (job.turn and job.walker and stroll) then x=nil end
            if x and job.actor and read("ENTITY::GET_ENTITY_MODEL","h->u64",h)==job.actor
                and read("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE","h->b",h)==false
                and (not job.step or read("PED::IS_PED_FACING_PED","h,h,f32->b",h,me,14)==true)
                and read("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK","h,b->b",h,false)==false
                and read("AUDIO::IS_ANY_SPEECH_PLAYING","h->b",h)==false then
                local fx,fy=read("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
                if job.turn then
                    local rawX,rawY=fx,fy
                    fx,fy=sideAngle(fx,fy,x-a,y-b)
                    if job.walker and not fx then fx,fy=spectatorDirection(rawX,rawY,x-a,y-b,false) end
                    local stable=fx and settledActor(job,a,b,fx,fy)
                    if job.walker then
                        stable=fx and d>=25 and d<=(job.strong and 576 or 324) and now-job.turnAt<1.85
                            and (a-job.ax)^2+(b-job.ay)^2<=(.18+1.90*(now-job.turnAt))^2
                            and fx*job.fx+fy*job.fy>.94
                            and read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)==false
                    end
                    if stable and speed<.35 and job.speed<.35
                        and not verify and (job.test or now>=waitUntil) and not job.chosen and CROWD_REACTIONS then
                        -- A turn alone can leave a walker in locomotion. Ask for one
                        -- finite sidewalk pause. Never clear tasks or pin the actor.
                        local pause=job.walker and stroll
                        local ok
                        if pause then
                            ok=pcall(native.call,"TASK::TASK_STAND_STILL","h,i32->",h,1550)
                        else
                            ok=pcall(native.call,"TASK::TASK_TURN_PED_TO_FACE_COORD","h,v3,i32->",h,x,y,z,1250)
                        end
                        if ok then
                            markWitness(h,18)
                            waitUntil=now+2.8
                            job.pausing=pause
                            job.turn,job.settled,job.noticed,job.noticeCar=nil,nil,true,car
                            job.label,job.start,job.untilAt="settle",now+.44,now+1.65
                            job.probes,job.turnStarted=0,now
                            crowd.note(job.person,pause and "pause requested" or "turn requested") log("audience "..job.kind..(pause and " pause" or " turn").." requested walker="..tostring(job.walker))
                            return
                        end
                    end
                    finish() return
                end
                local rawX,rawY=fx,fy
                fx,fy=spectatorDirection(fx,fy,x-a,y-b,job.step)
                if job.label=="settle" then
                    if read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false or verify then finish() return end
                    if not fx and job.pausing then
                        -- Turn a paused side-on spectator once, only after two stable samples.
                        fx,fy=sideAngle(rawX,rawY,x-a,y-b)
                        if not fx or now-job.turnStarted>1.15 then finish() return end
                        if not job.sideAt then
                            job.fx,job.fy,job.ax,job.ay=fx,fy,a,b
                            job.sideAt,job.start=now,now+.18
                            return
                        end
                        if now-job.sideAt>.31 or not settledActor(job,a,b,fx,fy) then finish() return end
                        if not pcall(native.call,"TASK::TASK_TURN_PED_TO_FACE_COORD","h,v3,i32->",h,x,y,z,1250) then finish() return end
                        job.pausing,job.settled,job.sideAt=nil,nil,nil
                        job.start,job.untilAt,job.probes,job.turnStarted=now+.44,now+1.65,0,now
                        log("audience "..job.kind.." paused, turn requested")
                        return
                    end
                    if not fx then observe("facing away") return end
                    if not job.settled then
                        job.fx,job.fy,job.ax,job.ay=fx,fy,a,b
                        job.settled,job.start,job.stillAt=true,now+.18,now
                        return
                    end
                    if not settledActor(job,a,b,fx,fy) or now-job.stillAt>.31 then
                        observe("position or heading") return
                    end
                    log(string.format("audience %s settled %.2fs",job.kind,now-job.turnStarted))
                    prepare(h,me,d,a,b,c,z)
                    return
                end
                if not fx then nextSpectator() return end
                if not job.settled then
                    job.fx,job.fy=fx,fy
                    job.settled=true job.ax,job.ay=a,b job.start=now+(job.film and .18 or .14) return
                end
                if not settledActor(job,a,b,fx,fy) then
                    log("audience skipped moving or turning actor") nextSpectator() return
                end
                if job.person and (not crowd.visible(h) or read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false) then crowd.note(job.person,"lost view or unsafe") finish() return end
                if job.noticed and (now-job.stillAt>.55 or
                    read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)~=false) then finish() return end
                local accepted
                if job.step then
                    local t=1.25/math.sqrt(d)
                    if speed<.1 and d>49 and d<144 and math.abs(c-z)<.9 and
                        read("PATH::IS_POINT_ON_ROAD","v3->b",a+(x-a)*t,b+(y-b)*t,c)==false and
                        read("PATH::IS_POINT_ON_ROAD","v3->b",a,b,c)==false then
                        read("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",h,car,1000,math.sqrt(d)-1.1,1.0)
                        accepted=true log("audience "..job.kind.." short approach requested")
                    end
                elseif job.film or job.label=="cheer" then
                    accepted=speed<.35 and fanScenario(h,me,x,y,a,b)
                    if not accepted then crowd.note(job.person,"scenario skipped on final safety check") end
                elseif not verify then accepted=play(h,me) end
                if accepted then markWitness(h,42) else nextSpectator() return end
                job.noticed=nil
            else log("audience recheck skipped "..job.label.." reason="..(x and "identity/phone/speech/heading" or job.reason)) nextSpectator() return end
            if job.chosen and job.police and now<witnessUntil and job.i<job.n then
                -- Finish only the unvisited part of this page for an officer.
                job.target,job.witness=nil,nil
                job.untilAt=witnessUntil
                return
            end
            finish() return
        end
        local h=job.items[job.i+1]
        job.i+=1
        if job.speed<=2 and not job.officerOnly and not job.chosen and CROWD_REACTIONS
            and (job.test or now>=waitUntil) and (not job.police or read("PED::_IS_PED_A_COP","h->b",h)~=true) then
            job.director=true
            crowd.rank(h,me,car)
        else choose(h,me,car) end
    end
    local function runAudience(car,rpm,speed,gas,dt)
        crowd.controls()
        if crowd.car and crowd.car~=car then mine.resetAudience() end
        crowd.car=car
        if not mine.wantsAudience() or mine.away then
            if job or verify or onset or warning or ear.car or #crowd.fans>0 or #crowd.pending>0 then mine.resetAudience() end
            return
        end
        if dt>=.055 and dt<=.16 and speed<36 and job and now<nextProbe then
            if job and now>job.untilAt then finish() end
            return
        end
        if dt>.16 or speed>=36 then
            if job or verify or #crowd.fans>0 or #crowd.pending>0 or onset or warning or heardCar or noise>0 or ear.car then mine.resetAudience() end
            return
        end
        if #crowd.fans>0 then crowd.advance(car,speed) end
        if #crowd.pending>0 then crowd.step(car,speed) end
        if verify then checkReaction() end
        if not job and not crowd.request and now<nextSample then return end
        if not job and not crowd.request and not onset and not mine.popUntil and not heardCar and now>=witnessUntil and not held and noise==0 and not heading and (speed>=36 or (gas<=.08 and (speed>2 or not mine.localDriver or rpm<=1750)) or rpm<1250) then
            if speed<=1.25 then lastRpm,lastAt,lastCar=rpm,now,car end
            return
        end
        if not pcall(update,car,rpm,speed,gas) then
            mine.resetAudience() nextSample=now+90 log("audience paused after script error")
        end
    end
    local timer=vise.time and vise.time.clock
    local nextReport,total,peak,calls=0,0,0,0
    function mine.audience(car,rpm,speed,gas,dt)
        local measure=timer and (crowd.mode>0 or job or verify or #crowd.fans>0 or #crowd.pending>0)
        local before=measure and timer()
        if not pcall(runAudience,car,rpm,speed,gas,dt) then
            mine.resetAudience()
            crowd.mode=0
            nextSample=now+90
            log("audience director stopped after script error")
            return
        end
        if before then
            local ms=(timer()-before)*1000
            calls+=1 total+=ms peak=math.max(peak,ms)
            if now>=nextReport then
                if calls>1 then log(string.format("audience t=%.2f sampled ticks=%d avg=%.3fms peak=%.3fms debug=%d",now,calls,total/calls,peak,crowd.mode)) end
                nextReport=now+10 calls,total,peak=0,0,0
            end
        end
    end
end

-- Private heat pilot. Per-frame tip lights and short, tracked wisps.
-- Both effects follow the suite's Exhaust flames setting and its cost guard.
do
local HOT_TIPS, HEAT_SMOKE = true, true
mine.popMix,mine.masterMix=1,1
mine.heatEnabled = HOT_TIPS or HEAT_SMOKE

-- Litres (or family estimate), visual RPM reference, boost, retention, body exhaust grades, fallback flag.
local route={
    ["0X81C17FD1616D25F4"]={1.4,5984,1,0.934,{[0xEC02A235]=3,[0xA92DB504]=4,[0x5778F91C]=4},false}, -- vise-validate: model-hash akane
    ["0X96CED66C211414ED"]={3.5,6155,1,1.031,{},false}, -- vise-validate: model-hash aleutian
    ["0XF6A2671DB763F034"]={2.5,7010,0,0.985,{[0x69EBB7F4]=3,[0x3C265B8A]=3,[0x53EC88C2]=4},false}, -- vise-validate: model-hash allander
    ["0X303FCE14BF767611"]={1.1,12995,0,0.761,{[0x51718FFA]=3,[0xA3BC348E]=3,[0x917E9013]=4},false}, -- vise-validate: model-hash alvinov1
    ["0XDA58F0E6EFC40711"]={4.0,6800,1,1.008,{[0xE04C68F4]=3,[0xD8A07405]=3,[0x2B8B99DA]=4},false}, -- vise-validate: model-hash animus
    ["0X64C00B97DCD65192"]={3.5,6500,0,1.031,{},true}, -- vise-validate: model-hash aphid
    ["0X6CA96923A869BA29"]={4.6,6155,0,1.082,{[0xFEFB8404]=3,[0x6391CD2F]=4},false}, -- vise-validate: model-hash arcturus
    ["0X3E06C57806FDECD2"]={3,6269,0,1.008,{[0x2D801946]=3,[0x66B58BB0]=4},false}, -- vise-validate: model-hash asterope2
    ["0X233129AD7F008CCF"]={2.9,6700,1,1.003,{[0xD4FFFC15]=3,[0x43CBD763]=3,[0x5619FBFF]=4},false}, -- vise-validate: model-hash astron
    ["0X94A0AD092C470C9D"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash avarus
    ["0XAC66DA55BED1EB5F"]={5,6668,2,1.1,{[0xFE26AD38]=3,[0xFA2F2799]=3,[0xED1E0D77]=4},false}, -- vise-validate: model-hash baller2
    ["0X40992EE4E6B8203D"]={4.4,6600,1,1.072,{[0x39D8CBC9]=3,[0xD80805ED]=3,[0x6DFCB0B8]=4},false}, -- vise-validate: model-hash baller8
    ["0XAE4C6DB4025AB2FE"]={1.6,4275,0,0.944,{},false}, -- vise-validate: model-hash bandito
    ["0X4892BE1F9E76DE37"]={8.4,7455,0,1.23,{[0x5D4A0421]=3,[0x9353FBB8]=3,[0x2D0DAF2D]=4},false}, -- vise-validate: model-hash banshee
    ["0XE1548070616D0EAA"]={1.6,4275,0,0.944,{},false}, -- vise-validate: model-hash bfinjection4
    ["0X81BDC927EE9C8D03"]={5.9,3350,1,1.141,{[0xB859A634]=3,[0xFDBDB0FF]=3,[0x4D5DD03E]=3,[0x5F697455]=4,[0x2C6A0D8B]=4},false}, -- vise-validate: model-hash bison
    ["0X090032E09079F6FE"]={5.7,6241,0,1.132,{[0xAEAB19BB]=3,[0x8439C4D9]=3,[0x31B49FD0]=3,[0x7751AB09]=3,[0x8252C247]=4},false}, -- vise-validate: model-hash bison1800
    ["0X8F3AF4A6D6096AE5"]={6.7,3350,1,1.178,{[0xD452D12A]=3,[0x576457C3]=3,[0x37FE98F8]=3,[0xA8C6FA13]=3,[0xAD3B0967]=4},false}, -- vise-validate: model-hash bison3800
    ["0X6034E585C058FD02"]={5.9,3350,1,1.141,{},false}, -- vise-validate: model-hash bison4
    ["0X9F29DF31FB88898F"]={5.9,4617,0,1.141,{[0xCB31271A]=3,[0x77497F48]=3,[0x82659580]=3,[0x55873A74]=3,[0x71F4F34F]=4},false}, -- vise-validate: model-hash bison900
    ["0XF72D33977C9E3BBB"]={0.7,9576,0,0.742,{[0x2EE0FF64]=3,[0x6F778090]=3,[0x6638EE13]=4},false}, -- vise-validate: model-hash blazer4
    ["0X2C2AED8CDC208C27"]={1.5,6839,0,0.939,{[0xA205D912]=3,[0xD2803DE6]=3,[0xA385D9AE]=4},false}, -- vise-validate: model-hash blista2
    ["0X5003005B5D442414"]={7.4,4788,0,1.21,{[0x31B6992A]=3,[0x184E6652]=3,[0x5E9372DB]=3,[0x5C44E896]=3,[0x0146329A]=4},false}, -- vise-validate: model-hash bobcatxl
    ["0XF2AE22B4FF884488"]={2.7,6611,0,0.994,{[0x8E010D93]=3,[0x1AA5D771]=4,[0xA96BC468]=4},false}, -- vise-validate: model-hash bogan
    ["0X5E9E7A5F19DC7A1A"]={7,5642,0,1.192,{[0xEDFF3906]=3,[0x28732DED]=3,[0x25A4A9A4]=3,[0x5362051E]=3,[0x0025DEA7]=4},false}, -- vise-validate: model-hash buccaneer
    ["0X4A107770FE63D53A"]={6.1,6200,0,1.132,{[0x359FF03F]=3,[0xBFFD8C5C]=3,[0xDD534707]=4},false}, -- vise-validate: model-hash buffalo
    ["0X006FB8715D528CAE"]={6.4,6155,0,1.164,{[0xBDBABCBD]=3,[0xB7DCB88D]=4},false}, -- vise-validate: model-hash buffalo6
    ["0X6D2E53BDC0867BE1"]={5.7,5044,0,1.132,{},false}, -- vise-validate: model-hash burrito
    ["0X72FF33CB56CBAFCB"]={3.5,6383,1,1.031,{[0xDEF7BA65]=3,[0xB51766A5]=3,[0x24E74617]=4,[0x466887FD]=4,[0x875109D1]=4},false}, -- vise-validate: model-hash caracara4x4
    ["0XAB50F48174204E80"]={4.3,8550,0,1.068,{[0x1366CCEC]=3,[0xF107A16A]=3,[0xE79D8E96]=4},false}, -- vise-validate: model-hash carbonizzare
    ["0X736D06980A834213"]={1,12995,0,0.756,{[0x29D08FED]=3,[0x60B47DB8]=3,[0xDE89F961]=4},false}, -- vise-validate: model-hash carbonrs
    ["0XE10EC77986103679"]={6.2,6326,0,1.155,{[0xF30CD728]=3,[0x3068D0FF]=3,[0x2E29CEC1]=4},false}, -- vise-validate: model-hash cavalcade3
    ["0X08B52B6B0C6D8F2C"]={2,6700,1,1.031,{[0xC3C41111]=3,[0xF3887B25]=4},false}, -- vise-validate: model-hash chavosxs
    ["0XA7F6AF9F0637077C"]={5,7409,0,1.1,{[0x0A88A01B]=3,[0x63B45061]=3,[0x0BFF9FA1]=4},false}, -- vise-validate: model-hash cheetah2
    ["0X6B51DDE796318472"]={7,4531,0,1.192,{[0x031A6654]=3,[0x384850AF]=4},false}, -- vise-validate: model-hash chino
    ["0X0664E3ECEF2012C2"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash cliffhanger
    ["0XF061C09618DF81F2"]={4,9000,0,1.054,{[0xCD4DC89F]=3,[0xF2618D5E]=3,[0x4B78B8B3]=4},false}, -- vise-validate: model-hash comet7
    ["0XD13C87879EDBAE35"]={3.3,6650,1,1.017,{[0x1D447A70]=3,[0x3EA93C11]=3,[0x15090429]=4},false}, -- vise-validate: model-hash cometretro
    ["0XDEAC79748CD8CB2C"]={5.7,5728,0,1.132,{[0x400A8411]=3,[0x5258A8AD]=3,[0x61A74732]=3,[0x727E68E0]=3,[0x35B07019]=4},false}, -- vise-validate: model-hash contender
    ["0XEAAF21F38026627D"]={6.2,7010,0,1.155,{[0x306FE740]=3,[0x87AA94B0]=3,[0x974133DD]=4},false}, -- vise-validate: model-hash coquette
    ["0XD71B36A1BD18A62C"]={5.2,5984,0,1.109,{[0xC3B838DD]=3,[0x98E8E333]=3,[0xB04692F2]=3,[0xC28C377D]=3,[0x9D156C90]=4},false}, -- vise-validate: model-hash coquette2
    ["0X96F79E5E3405B7E9"]={6.2,6155,0,1.155,{[0x36E47B47]=3,[0x357E30D2]=4},false}, -- vise-validate: model-hash coquette4
    ["0XAEBBE86DFF3FAC68"]={4.2,5016,0,1.063,{[0x5FB6099E]=3,[0xB6BCB656]=4,[0x1555F4DF]=4},false}, -- vise-validate: model-hash crawler
    ["0X321B763D05866BAD"]={3,7295,1,1.008,{[0x8338A1AF]=3,[0x376A0877]=3,[0xB47B81B0]=4},false}, -- vise-validate: model-hash cypher
    ["0XB9B9435DF4F32CE5"]={3.8,6155,0,1.045,{},false}, -- vise-validate: model-hash declasse500
    ["0XE0E74980BEB45423"]={6.4,4275,0,1.164,{[0x5E9CA59A]=3,[0xC8FB7A5A]=4},false}, -- vise-validate: model-hash devanity
    ["0XA6476A758597B199"]={6.6,5130,0,1.174,{[0x4CFE5338]=3,[0x67A1887E]=3,[0xA20EFC30]=3,[0xC928CA63]=3,[0xEC191043]=4},false}, -- vise-validate: model-hash deviant
    ["0X01A1AE9AB2380F78"]={4.6,6250,0,1.1,{[0x13474892]=3,[0xEF208045]=3,[0x373A98FA]=3,[0x680D7A9F]=3,[0x53AE51E1]=4},false}, -- vise-validate: model-hash dominator
    ["0XC9B18CF6B7CCF553"]={5.4,6500,0,1.118,{[0x8F978932]=3,[0xD91B1B50]=3,[0x7E0A028F]=3,[0xD73D34F4]=3,[0xCC6F1F58]=4},false}, -- vise-validate: model-hash dominator7
    ["0X72D7BF7ED381CA0C"]={5,6839,0,1.1,{[0x66D9D9B5]=3,[0x2B9E09E1]=3,[0x78C1A42B]=4,[0xBB9829D7]=4},false}, -- vise-validate: model-hash dominator9
    ["0X10B562DEC1E138AA"]={4.7,4788,0,1.086,{[0xC88CAC7A]=3,[0xA04E5BFE]=3,[0x4CD5C4DE]=3,[0xB14531BC]=3,[0x3FAE4E9C]=3,[0x246818F0]=3,[0xAC1FF3A9]=4,[0x4D60EA01]=4,[0x1101F220]=4},false}, -- vise-validate: model-hash dominatorbuggy
    ["0X5C47104599AA0B25"]={4.7,5386,0,1.086,{[0x56EDFF70]=3,[0x45445C1D]=3,[0x96FF8C0D]=3,[0xFD55D8B8]=3,[0xEE793AFF]=4},false}, -- vise-validate: model-hash dominatorclassic
    ["0X109C27150483CB0F"]={5.9,4617,0,1.141,{[0xC0A54C51]=3,[0x9DFF8706]=4},false}, -- vise-validate: model-hash dorado
    ["0XBBE573F0B7DA49A8"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash double
    ["0X23C17EE8ED35894A"]={2.9,7523,1,1.003,{[0xE119469D]=3,[0x21CF4808]=3,[0x9FC8C311]=4},false}, -- vise-validate: model-hash drafter
    ["0X2E0B7176D1978A5C"]={4,6839,1,1.054,{[0xC0B88D8C]=3,[0x4DD6A586]=3,[0xE7A2655B]=4},false}, -- vise-validate: model-hash dubsta
    ["0XD3A19CECE719C563"]={2.6,8093,1,0.99,{[0xBE21DA9C]=3,[0xA2B823CD]=3,[0x11B61978]=4},false}, -- vise-validate: model-hash elegy
    ["0X9132B1FA6B156C7C"]={4,8635,1,1.054,{[0x2D8AA6DA]=3,[0xDB918529]=3,[0x32F73513]=4},false}, -- vise-validate: model-hash emerus
    ["0X8DB3B5E206EACA67"]={4.1,4275,0,1.059,{[0x7D7623E2]=3,[0x6EE186B9]=4},false}, -- vise-validate: model-hash emperor
    ["0XC63881012176A9D4"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash enduro
    ["0X87B6C9B709DD0B2F"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash esskey
    ["0XC7F646CD87F9A2F4"]={1.2,8550,0,0.765,{[0x76B018D6]=3,[0xD32251B9]=3,[0x1705A513]=4},false}, -- vise-validate: model-hash fcr
    ["0X096412BE222F408B"]={3,6200,0,1.008,{[0xE3C4A59C]=3,[0xADC11885]=3,[0xF8B1AE65]=4},false}, -- vise-validate: model-hash feroci
    ["0XD8AD81C94214C243"]={3.5,6155,0,1.031,{[0x5B52408D]=1,[0x535F9F88]=2,[0xA88C59EC]=4},false}, -- vise-validate: model-hash fr36
    ["0X53A3F4AE497E0C3B"]={3.5,6500,0,1.031,{},true}, -- vise-validate: model-hash furia
    ["0X4C4015FEB328AF2C"]={1.6,8379,0,0.944,{[0xCA817DD4]=3,[0x89A5741D]=3,[0xFFF1EEF1]=4},false}, -- vise-validate: model-hash futo
    ["0X65A46D35B8A9CFAD"]={5.8,6070,0,1.137,{[0x3A2C5E4F]=3,[0xD6B81768]=3,[0xE4CEB395]=3,[0x9BE721C3]=3,[0x4CBA0316]=3,[0xC187ECB0]=3,[0x960395A8]=3,[0xE73E3820]=3,[0x3F1FE7E2]=4,[0xD888195C]=4},false}, -- vise-validate: model-hash ganado
    ["0X1E4C5B339626C217"]={6.2,6500,2,1.155,{[0x82409184]=3,[0xE6345A8E]=3,[0x13A1ACA5]=3,[0xFDCA80F7]=3,[0x24C64F26]=4},false}, -- vise-validate: model-hash gauntlet4
    ["0X89A0FB6C8537830E"]={7.2,5130,0,1.201,{[0x468749DC]=3,[0x50F9DFA9]=3,[0x7E8BBACC]=3,[0x9349E448]=3,[0x6CCB9738]=4},false}, -- vise-validate: model-hash gauntlet5
    ["0X1226EFAFEE3CCE80"]={5.3,5301,0,1.114,{[0xDA76484B]=3,[0xB5B47EC8]=4},false}, -- vise-validate: model-hash granger
    ["0XEAA63C6E490A96D5"]={6.2,5386,0,1.155,{[0xCCD4D9B2]=3,[0xA72E033D]=3,[0xC0F0200E]=4},false}, -- vise-validate: model-hash granger3600lx
    ["0X879E06ECBD2569E2"]={6.4,6925,0,1.164,{},false}, -- vise-validate: model-hash gresleyxt
    ["0X1A57DBC37E9F7092"]={1.4,6326,1,0.934,{[0x447C89D8]=3,[0xF8B9712B]=4,[0x27474F6E]=4},false}, -- vise-validate: model-hash greta
    ["0XD9B8ECE077B55D68"]={3.3,4902,0,1.022,{[0xE99871FE]=3,[0x946EC7AC]=4},false}, -- vise-validate: model-hash grouse
    ["0X45F41128D3E3CCE2"]={4.0,8000,0,0.985,{[0xB613C3D8]=3,[0x34CEB1BC]=3,[0x50E6F638]=4},false}, -- vise-validate: model-hash growler
    ["0XA3BA78A119B73731"]={6.7,3350,1,1.178,{},false}, -- vise-validate: model-hash guardiantx2
    ["0XFDF0D712CD97F52C"]={4.2,4332,0,1.063,{[0x266C5A1A]=3,[0x2A216184]=4},false}, -- vise-validate: model-hash hellion
    ["0XD15B07BA93B816BD"]={4.2,4018,0,1.063,{[0xDB976875]=3,[0x06AE3DB6]=3,[0xCE364C93]=3,[0xCCBF4AFD]=4,[0xFF78AF03]=4},false}, -- vise-validate: model-hash hermes
    ["0X2F81C06CC0A606B0"]={3.6,4018,0,1.036,{[0xA1CCC29E]=3,[0xEE385B84]=3,[0xFAA5745E]=3,[0xB5BE6A91]=3,[0xA0925EBC]=3,[0x976B2DEB]=4,[0x56ECCB6A]=4},false}, -- vise-validate: model-hash hustler
    ["0XA8F68CE7E46E0D83"]={5.7,5400,0,1.132,{[0x3860B28B]=3,[0x2B9E9907]=3,[0x63B88A9A]=3,[0x94A16C6B]=3,[0xD399EA0F]=4},false}, -- vise-validate: model-hash impaler5
    ["0X263BED25BE0A4AFA"]={5,4873,0,1.1,{[0x5AAF9803]=3,[0x7228CA5D]=4},false}, -- vise-validate: model-hash impaler6
    ["0X541613F9417C82BA"]={5.7,7865,0,1.132,{[0xE3527878]=3,[0x118152F1]=3,[0x5E9EEE0F]=4},false}, -- vise-validate: model-hash infernus2
    ["0XF859BABFBA9680C7"]={4.5,6412,0,1.077,{[0x5D589B43]=3,[0x89F6720A]=3,[0x6E99BB51]=4},false}, -- vise-validate: model-hash intruder
    ["0XFC18EF4CCE88602D"]={4,7523,1,1.054,{[0x428AF46A]=3,[0x21673437]=3,[0x3E5C6F51]=4},false}, -- vise-validate: model-hash italirsx
    ["0XDFEDAFE6AF0544CA"]={6.75,5073,1,1.18,{[0x1087B4F3]=3,[0x2B066378]=3,[0x85B79781]=4},false}, -- vise-validate: model-hash jubilee
    ["0X910B1F8191B0BE04"]={5,7352,2,1.1,{[0xA5C11E66]=3,[0x46F2524A]=3,[0x5D677F34]=4},false}, -- vise-validate: model-hash jugular
    ["0X42DC813EB4C33611"]={3.6,7067,0,1.036,{[0xE821D57A]=3,[0x869C1270]=3,[0x69D9D8EC]=3,[0x4F97A468]=4,[0xE9491739]=4},false}, -- vise-validate: model-hash kamacho
    ["0X0969E976D376E60B"]={3.5,5699,1,1.031,{[0x520877B6]=3,[0x74EEBC4A]=3,[0x6E38AC9E]=4},false}, -- vise-validate: model-hash landstalker2
    ["0XEBFC100021CE01E2"]={1.8,6900,0,1.045,{[0x0C8E03E9]=3,[0xC7AA7903]=4},false}, -- vise-validate: model-hash lasso
    ["0X3E6C5CF47EB6609D"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash lectro
    ["0XE72C86983FEF4C16"]={3.5,6155,0,1.031,{[0x9F077CA9]=3,[0xDE0B7CEC]=3,[0xB26FA5B5]=4},false}, -- vise-validate: model-hash lowline
    ["0X7BC49229355A3150"]={4.7,6497,0,1.086,{[0xEBD83D67]=3,[0x3C9D5EF0]=3,[0x2CB5BF25]=3,[0x755B506F]=4},false}, -- vise-validate: model-hash mambagt
    ["0X3FF96578A9E94CCE"]={7,4873,0,1.192,{[0x86C8E5FD]=3,[0x2B352EFF]=4},false}, -- vise-validate: model-hash manana
    ["0X502184DCCEADEC47"]={0.45,11285,0,0.731,{[0x2FA1E535]=3,[0xC70193F6]=3,[0xA38CA005]=4},false}, -- vise-validate: model-hash manchez
    ["0XD955DFF62D34D472"]={3.6,6155,0,1.036,{},false}, -- vise-validate: model-hash meritlx
    ["0XBFB1B6CF400D352A"]={3.6,5813,0,1.036,{[0x5C66A336]=3,[0xA7A639B8]=4},false}, -- vise-validate: model-hash mesa
    ["0XAFB9906D03F76A66"]={3.6,6725,0,1.036,{},false}, -- vise-validate: model-hash minivan
    ["0XAB8A9425D879B1C4"]={3.5,7295,1,1.031,{[0xE54FCD92]=3,[0xE656D30C]=3,[0xC9CC19F7]=4},false}, -- vise-validate: model-hash montagne
    ["0XF8725D4D916C3935"]={4.6,5471,0,1.082,{[0x79F1ACBF]=3,[0x50C6DA6A]=3,[0x252D0337]=3,[0x676B08D2]=3,[0x591DEC38]=4},false}, -- vise-validate: model-hash montagnepu
    ["0XA50F1E0137DD851F"]={4,5927,0,1.054,{[0xA5CA20EF]=3,[0x977A8450]=4},false}, -- vise-validate: model-hash montagnexl
    ["0X071F190F26C024CC"]={7.4,3932,0,1.21,{},false}, -- vise-validate: model-hash moocher
    ["0XA31EFFE428B7274C"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash nightblade2
    ["0XA4E829B7E368EF47"]={3.5,6500,0,1.031,{},true}, -- vise-validate: model-hash nimbe
    ["0XD97CB42A0C5CC67D"]={6,6440,1,1.146,{[0x7EC20ACA]=3,[0x881E1B3E]=3,[0x07919A27]=4},false}, -- vise-validate: model-hash paragon
    ["0XB0BE6E84D970FC62"]={6.5,5044,0,1.169,{[0x123287FD]=3,[0xFC1D5AA3]=3,[0x2B7A3964]=3,[0xD25F8850]=4,[0xE4C4ABF2]=4},false}, -- vise-validate: model-hash parkland
    ["0X4F973E5E23201EB3"]={6.2,3350,0,1.155,{},false}, -- vise-validate: model-hash patriot3
    ["0XF213540D1A44A7F7"]={3.8,6839,0,1.045,{[0xAE4FA98B]=3,[0x1F378D9D]=3,[0x0171520D]=4},false}, -- vise-validate: model-hash penumbra
    ["0XAB82B7E169E2278E"]={2,7181,1,0.962,{[0xFF524019]=3,[0x4E0CDD8D]=3,[0x88B0D6E8]=4},false}, -- vise-validate: model-hash penumbraff
    ["0X7D409A35DAD5745B"]={6.5,5130,0,1.169,{[0x1358B68F]=3,[0xEFE46F97]=3,[0x100925E0]=3,[0x1466AE97]=3,[0xCCFC9FC4]=4},false}, -- vise-validate: model-hash phoenix
    ["0X0BF60E4074345147"]={5.7,5984,0,1.132,{[0x7A3C06C0]=3,[0xC13794B6]=3,[0x86C1C7A8]=3,[0x68AF8B9C]=3,[0xC66FC71B]=4},false}, -- vise-validate: model-hash picador
    ["0X3907B800D6180FB1"]={6.4,6400,0,1.132,{[0x779E60EF]=3,[0x21A8361C]=3},false}, -- vise-validate: model-hash pmp700
    ["0X334A71C4C0F2E29E"]={4.6,6155,0,1.082,{[0xD6665D2F]=3,[0x89054272]=4},false}, -- vise-validate: model-hash primo
    ["0X5CC62112F58B4E42"]={3.5,6500,0,1.031,{},true}, -- vise-validate: model-hash ragno
    ["0XFDC2384703533C75"]={5.7,5215,0,1.132,{[0x66D9D17A]=3,[0x94832CCC]=3,[0x2FBC6340]=3,[0x10A02654]=3,[0x55BE308F]=4},false}, -- vise-validate: model-hash rancher
    ["0XE6D023B848F1A02C"]={2.4,5642,0,0.98,{[0xF3A6DFCE]=3,[0xE0A239C5]=3,[0x253042E0]=3,[0x979E28CE]=3,[0xC69706BF]=4},false}, -- vise-validate: model-hash rebel
    ["0X98DF87F7F6F8963D"]={4.4,7352,1,1.072,{[0xE3014FE5]=3,[0x2D6D65BC]=3,[0x87AD9847]=4},false}, -- vise-validate: model-hash reblagts
    ["0X2C53994D504CB073"]={2.3,6668,0,0.976,{[0xACB62873]=3,[0x9F7B8DFE]=3,[0xBB214549]=3,[0xD1B0F264]=3,[0x87D15D8A]=4},false}, -- vise-validate: model-hash reclaimer
    ["0X272CFEA2B47C0A26"]={6.4,4446,0,1.164,{[0x28C193AA]=3,[0x7E1D3E60]=3,[0x6D151BF8]=3,[0x28C596D6]=3,[0xF475AE37]=4},false}, -- vise-validate: model-hash reclaimerclassic
    ["0X1798B68C10F9C5D6"]={2.7,6041,1,0.994,{[0xFE846687]=3,[0xF8FD5B79]=3,[0xD69196A2]=3,[0x8F4721CE]=3,[0x5A17B730]=4},false}, -- vise-validate: model-hash riata
    ["0XFD9FB6022CD2E727"]={5,5215,0,1.1,{[0x2DF44793]=3,[0xD6439833]=4},false}, -- vise-validate: model-hash riataclassic
    ["0XFD7543F31248CA3A"]={5,4446,0,1.1,{[0xE847235D]=3,[0x0244DF78]=3,[0xE4EFA4CE]=3,[0x126F7FD5]=3,[0x4946ED83]=4},false}, -- vise-validate: model-hash ruiner
    ["0XF1F7FF01F23FE089"]={5.4,5215,0,1.118,{},false}, -- vise-validate: model-hash rumpo
    ["0X10D323D555AC74DB"]={0.45,11627,0,0.731,{[0xC1B52560]=3,[0xDC2FDA51]=3,[0x365095FF]=4},false}, -- vise-validate: model-hash sanchez
    ["0X5414B212485DF7C9"]={6.7,3350,1,1.178,{[0x27F39A8F]=3,[0x90D0EC48]=3,[0x74EBB47E]=3,[0xC439D30D]=4,[0x30CAD5A6]=4},false}, -- vise-validate: model-hash sandking_4dr
    ["0X0BC314DB3E5FF14F"]={6.7,3350,1,1.178,{[0x05432983]=3,[0x005F9FBC]=3,[0xDBFAD6F3]=3,[0xC9BB3274]=3,[0xD9EAD213]=4},false}, -- vise-validate: model-hash sandkingxt
    ["0X503D4B6178ED53FF"]={5.0,8250,0,1.123,{[0xCB0F8735]=3,[0xCD2907C4]=3,[0xAFFE4D73]=4},false}, -- vise-validate: model-hash schafter3
    ["0XFC18BB001EEEAB2F"]={4,7181,1,1.054,{[0xA6B0504B]=3,[0xAC0E5D3B]=3,[0x91F6A7EC]=4},false}, -- vise-validate: model-hash schafters
    ["0X4956E53AFB9AE09A"]={2.3,7352,0,0.976,{[0xA6D500E0]=3,[0xB1471B64]=3,[0xE6EB834C]=4},false}, -- vise-validate: model-hash sentinelclassic2
    ["0X074C429DDE950BC5"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash sfb1000
    ["0X72B512241F9BB986"]={3.5,6497,1,1.031,{},false}, -- vise-validate: model-hash shifter
    ["0XC38702A78B32861B"]={3.7,5813,0,1.04,{},false}, -- vise-validate: model-hash shuttle
    ["0XC5101D817A676095"]={4.5,5386,0,1.077,{[0xE20403BE]=3,[0xF7DEAF73]=3,[0x1B50F723]=3,[0xF869B155]=3,[0xD2F6E6C4]=4},false}, -- vise-validate: model-hash slamvan
    ["0X9E726DFFC8D22DEC"]={1.75,6155,0,0.79,{[0x93A9C3FA]=3,[0xDA45D131]=4},false}, -- vise-validate: model-hash sovereign107
    ["0XFBE64412FD712CE6"]={6,6241,0,1.146,{},false}, -- vise-validate: model-hash speedo
    ["0X48AE8B3AD2BCF538"]={6.5,5813,0,1.169,{[0x786B36A2]=3,[0xFD3EC047]=3,[0xBFAB4429]=3,[0x43E54C9B]=3,[0x23780BC1]=4},false}, -- vise-validate: model-hash stallion
    ["0X72373068D9E0599E"]={4.6,5557,0,1.082,{},false}, -- vise-validate: model-hash stanier
    ["0XE5735C4129014981"]={4.5,4531,0,1.077,{[0x3C436D39]=3,[0x29C8C844]=4},false}, -- vise-validate: model-hash stanier55
    ["0XBF0A70C52349C98F"]={4.6,6241,0,1.082,{[0xE8CA8EB5]=3,[0x5D78F810]=3,[0x79D4AD2F]=3,[0x836AC05B]=3,[0x4BE0D174]=4},false}, -- vise-validate: model-hash stanierg2
    ["0X370BE17E0B6B7ED5"]={2,7181,1,0.962,{[0x0A11ABB8]=3,[0xF9E68A3E]=3,[0x9B71CC4A]=4},false}, -- vise-validate: model-hash sugoi
    ["0X17E47FD641C94862"]={3,6300,0,1.008,{[0xF849CE16]=3,[0x450F1938]=3,[0x50973278]=4},false}, -- vise-validate: model-hash sultan
    ["0X4491DD0C59FF2889"]={2.8,4674,0,0.999,{[0xDBBD50C0]=3,[0xDF74583E]=4},false}, -- vise-validate: model-hash sungrazer
    ["0X973E6181F0D879DD"]={2.5,7387,1,0.985,{[0x19674A2B]=3,[0x01320FB1]=3,[0xC0169B37]=4},false}, -- vise-validate: model-hash tailgater2
    ["0XC5DFEB180225A12A"]={5.2,8960,0,1.109,{[0x02B4739E]=3,[0x064D0FA3]=3,[0x148AAC1E]=4},false}, -- vise-validate: model-hash tempesta
    ["0X98616824B640027A"]={8,6199,1,1.23,{},false}, -- vise-validate: model-hash thrax
    ["0XA01897A6CC17886A"]={4,6839,1,1.054,{[0x01E6A3BF]=3,[0x347C86D6]=3,[0x66C2EB62]=4},false}, -- vise-validate: model-hash toros
    ["0X72439F02BA1A9AC3"]={4.7,4788,0,1.086,{[0xE93F81FD]=3,[0xEA02046A]=3,[0xE03F7131]=3,[0x322313C3]=4,[0x9995E3DF]=4},false}, -- vise-validate: model-hash transgressor
    ["0X3D45E1E69EC09232"]={5.7,5386,0,1.132,{[0xBC2BF35F]=3,[0x50E11CC7]=3,[0x5F2AB95A]=3,[0xDD74B5F0]=3,[0xBBC873F8]=3,[0x48980D95]=3,[0x64AEC5C2]=3,[0x11329ECB]=3,[0x3FDC7C1E]=4,[0x2DB7D675]=4},false}, -- vise-validate: model-hash tulip
    ["0X606B327520962239"]={5,4788,0,1.1,{[0xBE14EE60]=3,[0x649F3B76]=3,[0x9B162983]=3,[0x76986088]=3,[0x46B280BD]=4},false}, -- vise-validate: model-hash tulip2
    ["0X4D2A4F546914F0A4"]={5.7,5642,0,1.132,{[0x1631C664]=3,[0x4BAC3160]=3,[0xF705106C]=3,[0x2D297CB4]=3,[0xE554ED10]=4},false}, -- vise-validate: model-hash vamos
    ["0XCAD62DB35E82D608"]={5,7300,0,1.1,{[0x20E6FB6D]=3,[0x47C0491F]=3,[0x6C66158A]=4},false}, -- vise-validate: model-hash vectre
    ["0X30034415462A23E1"]={6.2,6497,2,1.155,{[0x176E367A]=3,[0x445A0F31]=3,[0x214B411A]=3,[0x37116CA6]=3,[0x60793F79]=4},false}, -- vise-validate: model-hash vigero3
    ["0XB6D4DCD1E5ACCBE0"]={6.5,8500,0,1.169,{[0xA8E77D6B]=3,[0xCE0547AA]=3,[0x18AE793F]=4},false}, -- vise-validate: model-hash vitello
    ["0XFD47A5EC186F2E11"]={6.2,7010,2,1.155,{[0x585F8F4A]=3,[0xD2F45072]=3,[0xA043E9F6]=4},false}, -- vise-validate: model-hash vstr
    ["0XB74B3DC9EF39491E"]={2.8,5585,0,0.999,{[0xF4F31AB6]=3,[0x021D350A]=3,[0x40BF3159]=3,[0xF7991FFA]=4,[0x2D960B07]=4},false}, -- vise-validate: model-hash walton
    ["0XB30F87FE30CA5AC0"]={2,6668,1,0.962,{[0xCBFD9647]=3,[0x6DB7D8DD]=4},false}, -- vise-validate: model-hash willard
    ["0XE35F4C932B2E9C3F"]={6.6,5984,1,1.174,{[0x5DEA7954]=3,[0x63EA84F4]=3,[0xC4194C80]=4},false}, -- vise-validate: model-hash windsor2
    ["0X78BDE0055076A5DE"]={2.2,6155,1,0.971,{},false}, -- vise-validate: model-hash woodland
    ["0X4BAA0F622BBAB2AD"]={4.6,5557,1,1.082,{[0xBBF35672]=3,[0x20FD9429]=3,[0x3B21C639]=4},false}, -- vise-validate: model-hash xls
    ["0X3A3B70BC9FAEDEE9"]={5.7,6326,0,1.132,{[0xFE583BF4]=3,[0xEC629809]=3,[0xC3BE04A1]=3,[0xD605292F]=3,[0x713F5FA5]=4},false}, -- vise-validate: model-hash yosemite
    ["0X896C98E9E590C2EB"]={5.3,6412,0,1.114,{[0x65BF0987]=3,[0x57F96DFC]=3,[0x2E979B39]=3,[0xBBA73B4A]=3,[0xC72B5252]=4},false}, -- vise-validate: model-hash yosemite1500
    ["0X9694FFEC76339500"]={5.2,4360,0,1.109,{},false}, -- vise-validate: model-hash youga2
    ["0X96E180FBD7265F71"]={5.9,4617,0,1.141,{},false}, -- vise-validate: model-hash yougaxl
    ["0X460AE9E4BC7992D1"]={5,8892,0,1.1,{[0x8D587899]=3,[0x73F5C814]=3,[0x42A1F3E5]=4},false}, -- vise-validate: model-hash zion2
    ["0XABC6A0AF403D7B74"]={1,8200,0,0.756,{},true}, -- vise-validate: model-hash zombieb
    ["0XE2DB600C92AC9F01"]={5.2,6839,0,1.109,{},false}, -- vise-validate: model-hash zorrusso
}
local forced={
    [0x03B0DBD7]=1,[0x7B7DE5B8]=1,[0xCEA48BCC]=1,[0xC07DEF7F]=1,[0xCD51D6C0]=1,[0xF8D52DC6]=1,
    [0xE6B48985]=1,[0xA543027C]=2,[0x99CE8732]=2,[0x9DE8CD0D]=2,[0xA0F2CF47]=2,[0xA8FF46E3]=2,
    [0xB0B18D4D]=2,[0xC4965F68]=2,[0xF25B2AA2]=2,[0x1CBC2E77]=2,[0x30C3F2C1]=2,[0x413DA2C5]=2,
    [0xC274B0D3]=2,[0xCA86226D]=2,[0xD25CFAF5]=2,[0xE4268E39]=2,[0xE4F31D7E]=2,[0x23F20F6F]=2,
    [0x27C09EEE]=2,[0x65FBCC07]=2,[0x6F594567]=2,[0x6FEF8DD4]=2,[0x8477226B]=2,[0x92B1BC41]=2,
    [0xBF9441FE]=2,[0xD1F6D14D]=2,[0xE325718F]=2,[0xF5DD49B7]=2,[0x1E2E9DFF]=2,[0x30346745]=2,
    [0x49B2D988]=2,[0x5199E5AE]=2,[0x6607CDDB]=2,[0x74DC95CA]=2,[0x7F6EDEC9]=2,[0x86F0059D]=2,
    [0x9544BC51]=2,[0xA3453FD8]=2,[0xAE18ADE2]=2,[0xB8B5205A]=2,[0xBF9D9ADB]=2,[0xD14436C2]=2,
    [0xE7CC570B]=2,[0xF0AD0D9A]=2,[0x03688884]=2,[0x03D4BE5A]=2,[0x0C8035F5]=2,[0x2DB8D8FE]=2,
    [0x39D289EC]=2,[0x44BF1156]=2,[0x66449F9F]=2,[0x6B02F36D]=2,[0x751D20ED]=2,[0xA2EBA736]=2,
    [0xB84D4EFE]=2,[0xCF70FD8A]=2,[0xDB3C824D]=2,[0xDD647D5A]=2,[0xDE07D3A1]=2,[0x01551477]=2,
    [0x0939093E]=2,[0x09FC2B42]=2,[0x0C79ECE0]=2,[0x1B7EF711]=2,[0x20DA5AED]=2,[0x27FEFF20]=2,
    [0x31C0543E]=2,[0x332E24E4]=2,[0x334DB780]=2,[0x3D174DEA]=2,[0x41A448B4]=2,[0x44B5BD5B]=2,
    [0x49E4833D]=2,[0x6B066840]=2,[0x7F803E26]=2,[0x9D5D1AE2]=2,[0xA6265523]=2,[0xA7240D25]=2,
    [0xAC0AEE84]=2,[0xB6D21809]=2,[0xC5BB7394]=2,[0xD54ED2A1]=2,[0xDB307816]=2,[0xE558DEB8]=2,
    [0xFB96FA9B]=2,[0xFF18A7F8]=2,
}

local function approach(value,target,dt,tau)
    return target+(value-target)*math.exp(-dt/tau)
end
-- Core smoke used by the installed burnout effect. Never start a steam jet.
local pipeSmoke=0x60F8F9E7
local function thermal(mine,secondary,settings)
local hot = {}
local ports={{},{}}
local function stopWisps()
    for i=1,2 do
        if hot[i] then
            read("GRAPHICS::STOP_PARTICLE_FX_LOOPED","i32->",hot[i])
            hot[i]=nil
        end
    end
    hot.untilAt=nil
end
if vise.on_unload then
    vise.on_unload(function(why) if why~="shutdown" and hot.untilAt then stopWisps() end end)
end
function mine.thermalSetup(car,level,liveTurbo)
    local p=route[mine.model]
    mine.supportedPipe=p~=nil
    if not p then return end
    -- Read fitted parts on the existing half-second check, never from the FX loop.
    local boost=forced[item(car,0xDA2AA669)] or forced[item(car,0xBA5DEDEE)] or (liveTurbo and 1 or p[3])
    -- Use the active G82 turbo signal for heat and bystanders when the menu fitted a blower.
    if liveTurbo and mine.model==EXHAUST_MODEL[0x8338A1AF] then boost=1 end
    local perf=item(car,0x3850B474)
    local trim=p[5][mine.exhaust] or (mine.stage and 3 or 0)
    local grade=perf==0xD5D5FE90 and 2 or perf==0x32303747 and 1 or 0
    mine.litres,mine.heatRed,mine.pipeBoost,mine.pipeLevel,mine.pipeEstimate=p[1],p[2],boost,trim+grade,p[6]
    mine.heatRate=math.clamp(.88+.026*p[1]+.018*level+.012*trim+.022*grade,.85,1.23)
    mine.retention=p[4]*(boost==1 and 1.10 or boost==2 and 1.04 or 1)*(1-.016*trim-.012*grade)
    mine.flowScale=math.clamp(.82+.038*p[1]+.018*trim+.028*grade,.82,1.23)
end
function mine.heatHitch(dt)
    -- No spawns or leftover emitters during a hitch. A slow frame cannot cool a hot pipe instantly.
    if hot.untilAt then stopWisps() end
    hot.visible,hot.check=false,0
    hot.temp=math.max(0,hot.temp-.022*dt/(mine.retention or 1))
    hot.slow=1
    hot.prevRPM,hot.prevSpeed=nil,nil
    hot.burn,hot.braced,hot.staging,hot.armed,hot.tap=false,false,false,false,false
    hot.drive,hot.energy,hot.hold,hot.accum,hot.tail,hot.burnTime,hot.surge=0,0,0,0,0,0,0
    hot.peek,hot.stageUntil,hot.shiftUntil,hot.lift,hot.pedal,hot.demand,hot.poll=0,0,0,0,0,0,0
end

function mine.flameSent(car,part)
    if HOT_TIPS and FLAMES and mine.stage~=nil and part and part~=0 and hot.car==car
        and hot.part==part and mine.exhaust==part then
        hot.flameAt=now
        hot.flameCount+=1
    end
end
function mine.mixHeat(glow,smoke)
    if mine.other then mine.other.mixHeat(glow,smoke) end
    HOT_TIPS,HEAT_SMOKE=glow,smoke
    mine.heatEnabled=glow or smoke
    if not glow then hot.flameAt,hot.flameBlend=nil,0 end
    if not smoke and hot.untilAt then stopWisps() end
    if not mine.heatEnabled then mine.resetHeat() end
end
function mine.resetHeat()
    hot.flameAt,hot.flameBlend,hot.flameCount=nil,0,0
    hot.demand,hot.poll=0,0
    hot.accum,hot.slow,hot.stageUntil,hot.shiftUntil=0,0,0,0
    hot.prevRPM,hot.prevSpeed,hot.staging,hot.failed=nil,nil,false,false
    hot.shifts,hot.launchCount,hot.budgetSteps,hot.timeOn=0,0,0,0
    hot.fadeStep=.085
    if hot.untilAt then stopWisps() end
    hot.nextHit,hot.nextClock,hot.day=0,0,nil
    hot.drive,hot.tail,hot.surge,hot.bright,hot.energy=0,0,0,0,0
    hot.hold,hot.burnTime,hot.burnCheck,hot.peek,hot.lift=0,0,0,0,0
    hot.burn,hot.pedal,hot.armed,hot.tap=false,0,false,false
    hot.blips,hot.burns,hot.lifts,hot.taps,hot.peak=0,0,0,0,0
    hot.lit,hot.wisp,hot.missed=false,false,false
    hot.car,hot.part,hot.temp=nil,nil,0
    hot.portCar,hot.portPart,hot.confirmed=nil,nil,false
    hot.ports,hot.scanAt,hot.rescan=nil,0,false
    hot.smokeAt,hot.loops=0,0
    hot.check,hot.visible=0,false
end
mine.resetHeat()
function mine.noteBurst(car,kind,source)
    -- Only the player's accepted sound events. No traffic, FX echoes or second audio trigger.
    if not secondary and mine.masterMix>0 and mine.popMix>0 and
        (source=="launch" or (mine.popSource~="launch" and mine.popSource~="antilag") or now>(mine.popUntil or 0)) then
        local anti=(source=="lift" or source=="overrun" or source=="limiter")
            and (kind=="l" or kind=="m" or (mine.supportedPipe and mine.pipeBoost==1 and kind=="d"))
        mine.popUntil,mine.popSource=now+.45,source=="launch" and "launch" or anti and "antilag" or "pop"
    end
    if hot.car~=car or now<hot.nextHit then return end
    hot.nextHit=now+.25
    hot.tail=math.max(hot.tail,.62)
    hot.accum=math.min(1,hot.accum+(kind=="r" and .043 or .065))
    if mine.TIP_FLASH then hot.surge=math.min(1,hot.surge+.40) end
    hot.temp=math.min(1,hot.temp+settings.warmup*(kind=="l" and .045 or kind=="r" and .017 or .024))
end
function mine.heatReport()
    if hot.car then log(string.format("heat %s %.0f%% peak %.0f%% exterior=%s glowRequested=%s smokeHandles=%d revs=%d delayed=%d burnouts=%d lifts=%d",
        tostring(mine.model),100*hot.temp,100*hot.peak,tostring(hot.visible),tostring(hot.lit),hot.loops,hot.blips,hot.taps,hot.burns,hot.lifts))
        log(string.format("pipe staged=%d shifts=%d active=%.1fs reduced=%d boost=%d trim=%d heatRate=%.2f retention=%.2f warmup=%.0f%% jets=%d",
            hot.launchCount,hot.shifts,hot.timeOn,hot.budgetSteps,mine.pipeBoost,mine.pipeLevel,mine.heatRate,mine.retention,settings.warmup*100,hot.flameCount))
    end
end
-- Heat and smoke never use the projected flame point or the flame bone ordering.
-- Resolve in local coordinates once per part and retry only an incomplete scan.
function mine.heatPorts(car)
    if hot.portCar~=car or hot.portPart~=mine.exhaust then
        hot.portCar,hot.portPart,hot.confirmed=car,mine.exhaust,false
        hot.ports,hot.scanAt,hot.rescan=nil,0,false
    end
    if now<hot.scanAt then return hot.ports end
    if hot.ports and not hot.rescan then return hot.ports end
    hot.scanAt=now+2
    local rear,width,bottom,roof,front=mine.pipeBounds(mine.model)
    if not rear then return hot.ports end
    local candidates={}
    local partial=false
    for _,idx in findTips(car,true) do
        local wx,wy,wz=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",car,idx)
        if type(wx)~="number" or type(wy)~="number" or type(wz)~="number" or
            not (math.abs(wx)+math.abs(wy)+math.abs(wz)<300000) or (wx==0 and wy==0 and wz==0) then
            partial=true continue
        end
        local x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS","h,v3->v3",car,wx,wy,wz)
        if type(x)~="number" or type(y)~="number" or type(z)~="number" or
            not (math.abs(x)<=width*.5+.14 and y>=rear-.18 and y<=front+.18 and
                z>=bottom-.04 and z<=roof+.04) then partial=true continue end
        local side=math.abs(x)>=width*.32 and y>rear*.65
        if not side and y>rear*.50 then continue end
        local duplicate=false
        for _,p in candidates do
            if (x-p.x)^2+(y-p.y)^2+(z-p.z)^2<.0064 then duplicate=true break end
        end
        if not duplicate then
            table.insert(candidates,{idx=idx,x=x,y=y,z=z,dir=side and (x<0 and -1 or 1) or 0})
        end
    end
    if #candidates==0 then hot.ports=nil return end
    -- Prefer real opposing tips even if a quad presents both left outlets first.
    local a,b=candidates[1],nil
    local best=-1
    for i=1,#candidates-1 do
        local u=candidates[i]
        for j=i+1,#candidates do
            local v=candidates[j]
            local score=(u.x-v.x)^2+(u.y-v.y)^2+(u.z-v.z)^2
            if u.x*v.x<0 then score+=100 end
            if score>best then best,a,b=score,u,v end
        end
    end
    if b and a.x>b.x then a,b=b,a end
    hot.ports=b and {a,b} or {a}
    -- A newly fitted mesh may expose one bone before its partner streams in.
    hot.rescan=partial or (not hot.confirmed and #candidates<2)
    hot.confirmed=true
    return hot.ports
end
function mine.flowOff()
    if mine.nosSent and vise.events and vise.events.emit then pcall(vise.events.emit,"redline.boost","N0") end
    if mine.flow then
        if mine.nosLogged then
            log(string.format("nitrous ended %.2fs packets=%d jetsQueued=%d",now-mine.nosStart,mine.nosPackets,mine.nosJets))
        end
        for i=#queue,1,-1 do if queue[i].group=="nos" then table.remove(queue,i) end end
    end
    mine.nosSent,mine.nosLogged,mine.nosVehicle=nil,nil,nil
    mine.flow,mine.nosCheck,mine.lastNOS,mine.nextFlare=false,0,0,0
    mine.showTip=false
end
function mine.flowStep(car,rpm,gas,dt)
    if mine.flow and mine.nosVehicle~=car then mine.flowOff() end
    if not mine.nosAllowed or mine.away or (not mine.nosSound and not FLAMES) then
        if mine.flow then mine.flowOff() end
        return
    end
    if now<mine.nosCheck then return end
    mine.nosCheck=now+(mine.flow and .042 or .054)
    if read("VEHICLE::IS_NITROUS_ACTIVE","h->b",car)~=true or myCar()~=car or mine.away or
       read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")~=0 or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)~=true then
        if mine.flow then mine.flowOff() end
        return
    end
    local first=not mine.flow
    if first then
        mine.flow,mine.nosVehicle,mine.nosStart=true,car,now
        mine.nosPackets,mine.nosJets=0,0
        local model=mine.model
        local hex=type(model)=="string" and model:match("^0[xX](%x+)$")
        mine.nosKey=hex and #hex<=16 and hex:find("[1-9a-fA-F]") and ("N"..string.rep("0",16-#hex)..hex:upper()) or nil
        mine.nosLogged=now>=(mine.nosLogAt or 0)
        if mine.nosLogged then
            mine.nosLogAt=now+6
            log("nitrous active model="..tostring(model).." sound="..tostring(mine.nosSound and mine.nosKey~=nil).." flames="..tostring(FLAMES))
        end
    end
    if mine.nosSound and mine.nosKey and (first or now>=mine.lastNOS+.095) and vise.events and vise.events.emit then
        if pcall(vise.events.emit,"redline.boost",mine.nosKey) then
            mine.nosSent=true mine.nosPackets+=1
        end
        mine.lastNOS=now
    end
    if not FLAMES or gain<=0 or (mine.slow and (not dt or dt>.095)) or now<(mine.nextFlare or 0) or #queue>0 then return end
    -- Respect the visual budget even when the camera is in the cabin.
    local load=math.clamp(.6*(gas or 0)+.4*(rpm or 0)/math.max(3500,mine.engine.red or 6500),0,1)
    mine.nextFlare=now+(mine.slow and .48 or .36-.09*load)
    mine.showTip=read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b")==false
    if not mine.showTip then return end
    local tips=mine.heatPorts(car)
    if not tips or not assetReady() then return end
    -- A jet can extend behind the bumper. Its light stays at the pipe mouth.
    if not tips.flare then
        local ids={tips[1].idx,tips[2] and tips[2].idx}
        tips.flare=rearOutlets(car,mine.model,ids) or {}
    end
    local pair=tips[2] and tips[1].x*tips[2].x<0
    for i=1,(pair and 2 or 1) do
        local bone=tips[i].idx
        mine.nosJets+=1
        table.insert(queue,{at=now,car=car,group="nos",part=mine.exhaust,scale=(.60+.27*load)*gain*mine.PLAYER_FLAME_SIZE,
            bone=bone,offset=tips.flare[bone],port=tips[i],pair=pair})
    end
end
-- Separate from engineStep: visual envelope only. No audio events or random draws.
local function updateSmoke(speed)
    if not hot.untilAt then return end
    if now>=hot.untilAt or mine.flow then stopWisps() return end
    if now<hot.nextFade then return end
    hot.nextFade=now+hot.fadeStep
    local u=(now-hot.began)/(hot.untilAt-hot.began)
    local fade=math.min(1,u*5)*(1-u*u)
    local opacity=hot.opacity*fade*math.clamp(1-speed*.025,.15,1)
    local sway=.033*math.sin(now*3.7)*u
    local rise=(.045+.062*hot.push)*u*u
    local travel=(.062+.094*hot.push+.005*math.min(speed,24))*u
    for i=1,2 do
        if hot[i] then
            local p=ports[i]
            read("GRAPHICS::SET_PARTICLE_FX_LOOPED_ALPHA","i32,f32->",hot[i],opacity)
            read("GRAPHICS::SET_PARTICLE_FX_LOOPED_OFFSETS","i32,v3,v3->",hot[i],
                p[1]+sway+p[4]*travel,p[2]-travel*(p[4]==0 and 1 or math.min(1,speed*.06)),p[3]+rise,0,0,0)
        end
    end
end
local function sense(dt,car,rpm,speed,gas,hand)
    local rev=math.clamp((rpm/mine.heatRed-.24)/.60,0,1)
    -- Catch an RPM rise that arrives shortly after a quick pedal pulse.
    if gas>.36 and hot.pedal<=.36 then hot.peek=now+.32 hot.tap=true end
    if hot.tap and now<=hot.peek and rev>.19 then
        hot.blips+=1
        if gas<.25 then
            hot.taps+=1
            hot.temp=math.min(1,hot.temp+.012*rev*hot.drive*settings.warmup)
        end
        hot.tap=false
    end
    hot.drive=math.max(gas,hot.drive*math.exp(-dt/.205))
    local load=math.clamp((hot.drive-.13)/.87,0,1)*rev
    if speed<11 and gas>.38 and rev>.1 then
        if now>=hot.burnCheck then
            hot.burnCheck=now+.12
            local spin=read("VEHICLE::IS_VEHICLE_IN_BURNOUT","h->b",car)==true
            if spin and not hot.burn then hot.burns+=1 end
            hot.burn=spin
            hot.braced=(drive.axis(car,drive.brake) or 0)>.42
        end
    else
        hot.burn,hot.braced=false,false
    end
    hot.burnTime=math.clamp(hot.burnTime+dt*(hot.burn and .38 or -1.25),0,1)
    local driving=math.min(speed/14,1)
    local lastR=hot.prevRPM or rpm
    local lastV=hot.prevSpeed or speed
    hot.prevRPM,hot.prevSpeed=rpm,speed
    local rise=math.clamp((speed-lastV)/math.max(dt,.016)/6,0,1)
    -- A quick ratio change carries the previous load through the torque cut.
    -- No shift event is sent to the game or to the audio mixer.
    if speed>6 and math.abs(speed-lastV)<math.max(1,dt*13) and now>=hot.shiftUntil
        and math.abs(rpm-lastR)>mine.heatRed*.115 and math.max(rpm,lastR)>mine.heatRed*.45
        and ((rpm<lastR and hot.drive>.38) or (rpm>lastR and gas<.25)) then
        hot.shiftUntil=now+.24
        hot.shifts+=1
    end
    local staged=hand and gas>=.5 and speed<4 and rpm>=IDLE+.28*(mine.engine.red-IDLE)
    if staged then
        if not hot.staging then hot.launchCount+=1 end
        hot.stageUntil=now+.23
    end
    hot.staging=staged or (hand and gas>=.5 and speed<4 and now<hot.stageUntil)
    local stageLoad=hot.staging and math.clamp(.48+.52*rev,0,1) or 0
    local stress=math.max(.78+.22*driving,hot.burn and 1.24 or hot.braced and .785 or 0)
    local boost=mine.pipeBoost==1 and .145 or mine.pipeBoost==2 and .085 or 0
    local work=math.max(load*stress,stageLoad,hot.burn and .67*gas or 0)
    if now<hot.shiftUntil then work=math.max(work,hot.energy*.72) end
    if mine.flow then work=math.max(work,.88) end
    work=math.min(1.38,work*mine.heatRate*(1+boost*load+.10*rise*driving))
    hot.hold=math.clamp(hot.hold+dt*(work>.28 and .26 or -.52),0,1)
    hot.energy=approach(hot.energy,work,dt,work>hot.energy and .12 or .43)
    local cool=(.017+.014*math.min(speed/55,1))*(1-math.min(1,work))/mine.retention
    local net=.098*work-cool
    hot.temp=math.clamp(hot.temp+dt*(net>0 and net*settings.warmup or net),0,1)
    hot.peak=math.max(hot.temp,hot.peak)
    hot.tail=math.max(hot.energy,hot.tail*math.exp(-dt/(2.30*mine.retention)))
    -- Load creates a reservoir, separate from heat. It clears faster at speed.
    local emission=math.clamp(.84*work+.19*hot.hold+.28*hot.burnTime+.26*stageLoad,0,1)
    hot.accum=approach(hot.accum,emission,dt,emission>hot.accum and 3.3 or
        (2.5*mine.retention/(1+speed*.042)))
    if hot.energy>.16 and gas>.36 then hot.armed=true end
    if gas<.23 and hot.armed then
        hot.armed=false
        hot.lifts+=1
        hot.lift=now+1.05
        hot.smokeAt=math.min(hot.smokeAt,now+.14)
    end
    hot.pedal=gas
    hot.surge*=math.exp(-dt/.34)
    local heat=math.clamp((hot.temp-.215)/.785,0,1)
    local target=heat*(.78+.19*math.min(1,hot.energy)+.055*hot.surge)
    -- Match visible rise to cooling. Thermal mass and smoke use their own state.
    hot.bright=approach(hot.bright,target,dt,1.05)
end

function mine.exhaustHeat(dt,car,rpm,speed,gas,hand,sampledCar,running)
    if not mine.heatEnabled or not FLAMES or gain<=0 or not mine.supportedPipe
        or not (rpm>=300 and rpm<=20000 and speed>=0 and speed<300 and gas>=0 and gas<=1.01) then
        if hot.car then mine.resetHeat() end
        return
    end
    if car~=hot.car or mine.exhaust~=hot.part then
        mine.resetHeat()
        hot.car,hot.part=car,mine.exhaust
    end
    -- Vehicle demand is sampled once upstream for both heat and sound.
    if hot.temp==0 and gas<.13 and hot.drive<.13 and not mine.flow and hot.bright<.001 and not hot.untilAt then
        hot.pedal=gas
        return
    end
    sense(dt,car,rpm,speed,gas,hand)
    -- Preserve the existing thermal and smoke model. Only modulate the pipe light.
    if hot.flameAt then
        local age=now-hot.flameAt
        if age<0 or age>=1.35 or not HOT_TIPS or mine.stage==nil then
            hot.flameAt,hot.flameBlend=nil,0
        else
            local u=math.clamp(age-.35,0,1)
            hot.flameBlend=math.min(hot.flameBlend+dt*5,1-u*u*(3-2*u))
        end
    end
    hot.slow=approach(hot.slow,dt>.055 and 1 or 0,dt,.38)
    if hot.untilAt then hot.timeOn+=dt end

    if hot.bright<.001 and not hot.untilAt then
        if hot.temp<.2 then hot.lit,hot.wisp=false,false end
        return
    end
    if now>=hot.check then
        hot.check=now+.13
        -- Only the player heat check may share a successful read from this same tick.
        -- Traffic, missing samples and all launch safety checks keep independent reads.
        hot.visible=(secondary or sampledCar==car or myCar()==car) and read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")==0 and
            (secondary or mine.away or read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE","->b")==false) and
            (running==true or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==true)
    end
    if not hot.visible or mine.flow then
        if hot.untilAt then stopWisps() end
        return
    end
    updateSmoke(speed)
    local lifting=now<hot.lift
    -- A slow frame reduces update frequency instead of restarting the delay every tick.
    local low=secondary or hot.slow>.32 or gain<.75
    local wind=math.clamp(speed/42,0,1)
    local strength=math.clamp(.22*hot.temp+.15*hot.tail+.42*hot.accum+.09*hot.hold+
        .23*hot.burnTime+(hot.staging and .22 or 0)+(lifting and .14 or 0),0,1)
    local puff=HEAT_SMOKE and hot.temp>.245 and (hot.tail>.11 or hot.accum>.14 or lifting)
        and not hot.untilAt and now>=hot.smokeAt and dt<=.135
    if wind>.7 and (low or hot.energy<.38) then puff=false end
    if hot.flameBlend<=0 and not puff then return end
    local tips=mine.heatPorts(car)
    if not tips or #tips==0 then
        if not hot.missed then log("heat waiting for tip anchors "..tostring(mine.model)) hot.missed=true end
        return
    end
    if now>=hot.nextClock then
        hot.nextClock=now+3
        local hour=read("CLOCK::GET_CLOCK_HOURS","->i32")
        hot.sun=type(hour)=="number" and math.clamp(math.min(hour-5,20-hour)/3,0,1) or 0
        hot.day=hot.day or hot.sun
    end
    hot.day=approach(hot.day,hot.sun,dt,2)
    if puff then
        -- Larger sustained plumes get their mass from scale and opacity, not extra simultaneous emitters.
        hot.smokeAt=now+2.21-1.03*strength+.08*math.sin(now*2.23)+wind*.86+(low and .26 or 0)
        puff=assetReady()
        if low then hot.budgetSteps+=1 end
        hot.fadeStep=low and .125 or .085
        hot.opacity=(.24+.68*strength)*gain
        hot.push=math.min(1,hot.energy+.24*hot.accum)
    end
    local n=math.min(secondary and 1 or 2,#tips)
    local glow=math.min(1,hot.bright)*hot.flameBlend
    local shimmer=(.005+.014*hot.energy)*(math.sin(now*9.7)+.55*math.sin(now*16.3+.4))
    local intensity=glow*(.42+.58*glow)*(2.38+44*hot.day)*gain*(1+shimmer)
    local radius=.145+.155*hot.day+.095*glow
    for i=1,n do
        local outlet=tips[i]
        -- Use the current vehicle pose, never a stale world point from a previous frame.
        local x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",
            car,outlet.x,outlet.y,outlet.z)
        if type(x)~="number" or type(y)~="number" or type(z)~="number"
            or not (math.abs(x)<100000 and math.abs(y)<100000 and math.abs(z)<100000)
            or (x==0 and y==0 and z==0) then hot.rescan=true continue end
        if HOT_TIPS and intensity>0 then
            read("GRAPHICS::DRAW_LIGHT_WITH_RANGE","v3,i32,i32,i32,f32,f32->",
                x,y,z,255,math.floor(7+65*glow*glow),4,radius,intensity)
            if not hot.lit then
                log(string.format("heat glow requested %s tips=%d parked=%s part=%08X local=%.2f,%.2f,%.2f / %s",
                    tostring(mine.model),n,tostring(speed<=2),mine.exhaust or 0,outlet.x,outlet.y,outlet.z,
                    tips[2] and string.format("%.2f,%.2f,%.2f",tips[2].x,tips[2].y,tips[2].z) or "single"))
                hot.lit=true
            end
        end
        if puff then
            local dir=outlet.dir
            local a,b,c=outlet.x+.035*dir,outlet.y-(dir==0 and .035 or 0),outlet.z
            local scale=math.min(.38,(.093+.237*strength)*mine.flowScale)*gain*(1-.65*wind)
            read("GRAPHICS::USE_PARTICLE_FX_ASSET","u32->",FX_ASSET)
            local id=read("GRAPHICS::_START_PTFX_LOOPED_ON_ENTITY","u32,h,v3,v3,f32,b,b,b,b,i32->i32",
                pipeSmoke,car,a,b,c,0,0,0,scale,false,false,false,false,0)
            if type(id)=="number" and id>0 then
                hot[i]=id
                local pos=ports[i]
                pos[1],pos[2],pos[3],pos[4]=a,b,c,dir
                hot.began,hot.nextFade,hot.untilAt=now,now+.035,now+(.56+.55*strength)*(1-.45*wind)
                hot.loops+=1
                read("GRAPHICS::SET_PARTICLE_FX_LOOPED_ALPHA","i32,f32->",id,.025)
                if not hot.wisp then log("heat core smoke handle received "..tostring(mine.model)) hot.wisp=true end
            elseif i==1 and not hot.wisp and not hot.failed then
                log("heat smoke unavailable "..tostring(mine.model)) hot.failed=true
            end
        end
    end
end
end
thermal(mine,false,mine)
local other={pipeBounds=mine.pipeBounds,engine={red=6500},heatEnabled=mine.heatEnabled,probe=0}
thermal(other,true,mine)
mine.other=other
function mine.dropOther()
    if other.car then other.resetHeat() end
    other.car,other.request,other.probe,other.data=nil,nil,0,nil
end
if vise.events and vise.events.on then
    vise.events.on("redline.near",function(msg)
        if type(msg)~="string" then return end
        if msg=="" then other.request=nil return end
        if #msg~=32 or msg:find("[^0-9A-F]") then return end
        other.request=msg:gsub("..",function(b)return string.char(tonumber(b,16))end)
        other.expiry=now+1.6
    end)
end
function mine.nearFX(dt)
    local h=other.request
    if not h or not FLAMES or not mine.heatEnabled or now>=other.expiry or h==mine.car then
        if other.car then other.resetHeat() other.car=nil end
        return
    end
    if other.car~=h then
        other.resetHeat()
        other.data,other.probe,other.car,other.next,other.rpm={},0,h,0,nil
    end
    if now>=other.probe then
        other.probe=now+.085
        if not alive(h) or read("ENTITY::IS_ENTITY_DEAD","h->b",h)==true or
            read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",h)~=true then mine.dropOther() return end
        local model=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if type(model)~="string" then mine.dropOther() return end
        model=string.upper(model)
        if other.model~=model or now>=other.next then
            other.model,other.next=model,now+1
            other.stage,other.exhaust=stageOf(h,model)
            other.thermalSetup(h,other.stage or ENGINE_STAGE[item(h,ENGINE_SLOT) or 0] or 0,false)
        end
        if not other.supportedPipe then return end
        local rpm,v=read(RPM,"h->f32",h),read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
        if not rpm or not v or not (rpm>=300 and rpm<=15000 and v>=0 and v<300) then
            other.rpm=nil other.heatHitch(dt) return
        end
        other.rpm,other.v=rpm,v
        other.load=drive.sample(other.data,h,rpm,v,false)
    end
    if other.rpm and other.supportedPipe then other.exhaustHeat(dt,h,other.rpm,other.v,other.load,false) end
end
end
-- Player-only trims from the loudest 50 ms in each upgraded exhaust bank.
-- Index is engine stage + 1. Preserve the stock and stage-one dynamics.
local POP_TRIM = {
    a = {1, 1, 1,    0.91, 0.77},
    b = {1, 1, 0.96, 0.86, 0.71},
    c = {1, 1, 0.89, 0.74, 0.63},
}
mine.pilotByTip={
    [0xE7A2655B]="g63",
    [0xC0B88D8C]="g63",
    [0x0E19A2D6]="gt",
    [0x78C1A42B]="gt",
    [0x445A0F31]="zl1",
    [0x60793F79]="zl1",
    [0x428AF46A]="sf90",
    [0x3E5C6F51]="sf90",
    [0x19674A2B]="rs3",
    [0xC0169B37]="rs3",
    [0x8D587899]="m6",
    [0x73F5C814]="m6",
    [0x0A11ABB8]="fk8",
    [0x9B71CC4A]="fk8",
    [0x02B4739E]="huracan",[0x148AAC1E]="huracan",
    [0xA8E77D6B]="aventador",[0x18AE793F]="aventador",
    [0xCD4DC89F]="carrera",[0x4B78B8B3]="carrera",
    [0xE6345A8E]="demon",[0x24C64F26]="demon",
}
-- Blips use the rebuilt engine at any trim. Exhaust replies still require stageOf.
mine.soloShift={
    ["0X006FB8715D528CAE"]=true, -- vise-validate: model-hash buffalo6
    ["0XD15B07BA93B816BD"]=true, -- vise-validate: model-hash hermes
    ["0X2F81C06CC0A606B0"]=true, -- vise-validate: model-hash hustler
    ["0X4491DD0C59FF2889"]=true, -- vise-validate: model-hash sungrazer
    ["0X4F973E5E23201EB3"]=true, -- vise-validate: model-hash patriot3
    ["0XE1548070616D0EAA"]=true, -- vise-validate: model-hash bfinjection4
    ["0XB30F87FE30CA5AC0"]=true, -- vise-validate: model-hash willard
    ["0XF2AE22B4FF884488"]=true, -- vise-validate: model-hash bogan
    ["0XA3BA78A119B73731"]=true, -- vise-validate: model-hash guardiantx2
    ["0X5414B212485DF7C9"]=true, -- vise-validate: model-hash sandking_4dr
    ["0X42DC813EB4C33611"]=true, -- vise-validate: model-hash kamacho
    ["0XC38702A78B32861B"]=true, -- vise-validate: model-hash shuttle
    ["0XAE4C6DB4025AB2FE"]=true, -- vise-validate: model-hash bandito
    ["0X81C17FD1616D25F4"]=true, -- vise-validate: model-hash akane
    ["0X1A57DBC37E9F7092"]=true, -- vise-validate: model-hash greta
    ["0XAFB9906D03F76A66"]=true, -- vise-validate: model-hash minivan
    ["0XD9B8ECE077B55D68"]=true, -- vise-validate: model-hash grouse
    ["0XAEBBE86DFF3FAC68"]=true, -- vise-validate: model-hash crawler
    ["0X81BDC927EE9C8D03"]=true, -- vise-validate: model-hash bison
    ["0XB74B3DC9EF39491E"]=true, -- vise-validate: model-hash walton
    ["0X72B512241F9BB986"]=true, -- vise-validate: model-hash shifter
    ["0XC7F646CD87F9A2F4"]=true, -- vise-validate: model-hash fcr
    ["0X6034E585C058FD02"]=true, -- vise-validate: model-hash bison4
    ["0XE6D023B848F1A02C"]=true, -- vise-validate: model-hash rebel
    ["0XF859BABFBA9680C7"]=true, -- vise-validate: model-hash intruder
    ["0XF213540D1A44A7F7"]=true, -- vise-validate: model-hash penumbra
    ["0XFDF0D712CD97F52C"]=true, -- vise-validate: model-hash hellion
    ["0X303FCE14BF767611"]=true, -- vise-validate: model-hash alvinov1
    ["0X736D06980A834213"]=true, -- vise-validate: model-hash carbonrs
    ["0X9E726DFFC8D22DEC"]=true, -- vise-validate: model-hash sovereign107
    ["0X10D323D555AC74DB"]=true, -- vise-validate: model-hash sanchez
    ["0XF72D33977C9E3BBB"]=true, -- vise-validate: model-hash blazer4
    ["0X502184DCCEADEC47"]=true, -- vise-validate: model-hash manchez
    ["0X8F3AF4A6D6096AE5"]=true, -- vise-validate: model-hash bison3800
    ["0X0BC314DB3E5FF14F"]=true, -- vise-validate: model-hash sandkingxt
    ["0X96CED66C211414ED"]=true, -- vise-validate: model-hash aleutian
    ["0XE35F4C932B2E9C3F"]=true, -- vise-validate: model-hash windsor2
    ["0XDFEDAFE6AF0544CA"]=true, -- vise-validate: model-hash jubilee
    ["0XD97CB42A0C5CC67D"]=true, -- vise-validate: model-hash paragon
    ["0XFD9FB6022CD2E727"]=true, -- vise-validate: model-hash riataclassic
    ["0XB0BE6E84D970FC62"]=true, -- vise-validate: model-hash parkland
    ["0X9694FFEC76339500"]=true, -- vise-validate: model-hash youga2
    ["0X96E180FBD7265F71"]=true, -- vise-validate: model-hash yougaxl
    ["0X72439F02BA1A9AC3"]=true, -- vise-validate: model-hash transgressor
    ["0X10B562DEC1E138AA"]=true, -- vise-validate: model-hash dominatorbuggy
    ["0X071F190F26C024CC"]=true, -- vise-validate: model-hash moocher
    ["0X263BED25BE0A4AFA"]=true, -- vise-validate: model-hash impaler6
    ["0XF1F7FF01F23FE089"]=true, -- vise-validate: model-hash rumpo
    ["0XFBE64412FD712CE6"]=true, -- vise-validate: model-hash speedo
    ["0X6D2E53BDC0867BE1"]=true, -- vise-validate: model-hash burrito
    ["0X72373068D9E0599E"]=true, -- vise-validate: model-hash stanier
    ["0X5C47104599AA0B25"]=true, -- vise-validate: model-hash dominatorclassic
    ["0X89A0FB6C8537830E"]=true, -- vise-validate: model-hash gauntlet5
    ["0X65A46D35B8A9CFAD"]=true, -- vise-validate: model-hash ganado
    ["0X272CFEA2B47C0A26"]=true, -- vise-validate: model-hash reclaimerclassic
    ["0XE0E74980BEB45423"]=true, -- vise-validate: model-hash devanity
    ["0X3FF96578A9E94CCE"]=true, -- vise-validate: model-hash manana
    ["0X8DB3B5E206EACA67"]=true, -- vise-validate: model-hash emperor
    ["0X5E9E7A5F19DC7A1A"]=true, -- vise-validate: model-hash buccaneer
    ["0X6B51DDE796318472"]=true, -- vise-validate: model-hash chino
    ["0XFDC2384703533C75"]=true, -- vise-validate: model-hash rancher
    ["0XC5101D817A676095"]=true, -- vise-validate: model-hash slamvan
    ["0X9F29DF31FB88898F"]=true, -- vise-validate: model-hash bison900
    ["0X5003005B5D442414"]=true, -- vise-validate: model-hash bobcatxl
    ["0XE5735C4129014981"]=true, -- vise-validate: model-hash stanier55
    ["0X109C27150483CB0F"]=true, -- vise-validate: model-hash dorado
    ["0X7BC49229355A3150"]=true, -- vise-validate: model-hash mambagt
    ["0X606B327520962239"]=true, -- vise-validate: model-hash tulip2
    ["0X7D409A35DAD5745B"]=true, -- vise-validate: model-hash phoenix
    ["0XFD7543F31248CA3A"]=true, -- vise-validate: model-hash ruiner
    ["0X3D45E1E69EC09232"]=true, -- vise-validate: model-hash tulip
    ["0X0BF60E4074345147"]=true, -- vise-validate: model-hash picador
    ["0X48AE8B3AD2BCF538"]=true, -- vise-validate: model-hash stallion
    ["0XA6476A758597B199"]=true, -- vise-validate: model-hash deviant
    ["0X4D2A4F546914F0A4"]=true, -- vise-validate: model-hash vamos
    ["0XD71B36A1BD18A62C"]=true, -- vise-validate: model-hash coquette2
    ["0X3A3B70BC9FAEDEE9"]=true, -- vise-validate: model-hash yosemite
    ["0X879E06ECBD2569E2"]=true, -- vise-validate: model-hash gresleyxt
    ["0XE10EC77986103679"]=true, -- vise-validate: model-hash cavalcade3
    ["0XF6A2671DB763F034"]=true, -- vise-validate: model-hash allander
    ["0X1798B68C10F9C5D6"]=true, -- vise-validate: model-hash riata
    ["0XBFB1B6CF400D352A"]=true, -- vise-validate: model-hash mesa
    ["0XF8725D4D916C3935"]=true, -- vise-validate: model-hash montagnepu
    ["0XA50F1E0137DD851F"]=true, -- vise-validate: model-hash montagnexl
    ["0X3E06C57806FDECD2"]=true, -- vise-validate: model-hash asterope2
    ["0X334A71C4C0F2E29E"]=true, -- vise-validate: model-hash primo
    ["0X6CA96923A869BA29"]=true, -- vise-validate: model-hash arcturus
    ["0XE72C86983FEF4C16"]=true, -- vise-validate: model-hash lowline
    ["0X2C53994D504CB073"]=true, -- vise-validate: model-hash reclaimer
    ["0X4BAA0F622BBAB2AD"]=true, -- vise-validate: model-hash xls
    ["0XAB8A9425D879B1C4"]=true, -- vise-validate: model-hash montagne
    ["0XAC66DA55BED1EB5F"]=true, -- vise-validate: model-hash baller2
    ["0X1226EFAFEE3CCE80"]=true, -- vise-validate: model-hash granger
    ["0X896C98E9E590C2EB"]=true, -- vise-validate: model-hash yosemite1500
    ["0XDEAC79748CD8CB2C"]=true, -- vise-validate: model-hash contender
    ["0X0969E976D376E60B"]=true, -- vise-validate: model-hash landstalker2
    ["0X72FF33CB56CBAFCB"]=true, -- vise-validate: model-hash caracara4x4
    ["0XCAD62DB35E82D608"]=true, -- vise-validate: model-hash vectre
    ["0X17E47FD641C94862"]=true, -- vise-validate: model-hash sultan
    ["0X096412BE222F408B"]=true, -- vise-validate: model-hash feroci
    ["0X3907B800D6180FB1"]=true, -- vise-validate: model-hash pmp700
    ["0X01A1AE9AB2380F78"]=true, -- vise-validate: model-hash dominator
    ["0XC9B18CF6B7CCF553"]=true, -- vise-validate: model-hash dominator7
    ["0X08B52B6B0C6D8F2C"]=true, -- vise-validate: model-hash chavosxs
    ["0X233129AD7F008CCF"]=true, -- vise-validate: model-hash astron
    ["0XA8F68CE7E46E0D83"]=true, -- vise-validate: model-hash impaler5
    ["0X40992EE4E6B8203D"]=true, -- vise-validate: model-hash baller8
    ["0X503D4B6178ED53FF"]=true, -- vise-validate: model-hash schafter3
    ["0XDA58F0E6EFC40711"]=true, -- vise-validate: model-hash animus
    ["0X4A107770FE63D53A"]=true, -- vise-validate: model-hash buffalo
    ["0XEBFC100021CE01E2"]=true, -- vise-validate: model-hash lasso
    ["0X4C4015FEB328AF2C"]=true, -- vise-validate: model-hash futo
    ["0X23C17EE8ED35894A"]=true, -- vise-validate: model-hash drafter
    ["0X541613F9417C82BA"]=true, -- vise-validate: model-hash infernus2
    ["0XD13C87879EDBAE35"]=true, -- vise-validate: model-hash cometretro
    ["0X98616824B640027A"]=true, -- vise-validate: model-hash thrax
    ["0X45F41128D3E3CCE2"]=true, -- vise-validate: model-hash growler
    ["0X96F79E5E3405B7E9"]=true, -- vise-validate: model-hash coquette4
    ["0XEAAF21F38026627D"]=true, -- vise-validate: model-hash coquette
    ["0XA01897A6CC17886A"]=true, -- vise-validate: model-hash toros
    ["0X9132B1FA6B156C7C"]=true, -- vise-validate: model-hash emerus
    ["0XE2DB600C92AC9F01"]=true, -- vise-validate: model-hash zorrusso
    ["0X2C2AED8CDC208C27"]=true, -- vise-validate: model-hash blista2
    ["0X910B1F8191B0BE04"]=true, -- vise-validate: model-hash jugular
    ["0XEAA63C6E490A96D5"]=true, -- vise-validate: model-hash granger3600lx
    ["0XAB50F48174204E80"]=true, -- vise-validate: model-hash carbonizzare
    ["0X090032E09079F6FE"]=true, -- vise-validate: model-hash bison1800
    ["0XD8AD81C94214C243"]=true, -- vise-validate: model-hash fr36
    ["0X321B763D05866BAD"]=true, -- vise-validate: model-hash cypher
    ["0X98DF87F7F6F8963D"]=true, -- vise-validate: model-hash reblagts
    ["0XFC18BB001EEEAB2F"]=true, -- vise-validate: model-hash schafters
    ["0XFD47A5EC186F2E11"]=true, -- vise-validate: model-hash vstr
    ["0X4892BE1F9E76DE37"]=true, -- vise-validate: model-hash banshee
    ["0XAB82B7E169E2278E"]=true, -- vise-validate: model-hash penumbraff
    ["0X4956E53AFB9AE09A"]=true, -- vise-validate: model-hash sentinelclassic2
    ["0XA7F6AF9F0637077C"]=true, -- vise-validate: model-hash cheetah2
    ["0XBF0A70C52349C98F"]=true, -- vise-validate: model-hash stanierg2
}
mine.rebuilt={}
for tip,tag in mine.pilotByTip do
    local model=EXHAUST_MODEL[tip]
    if model then mine.rebuilt[model]=tag end
end
mine.detail={
    [0xCB0F8735]={[2]="fxc0q",[3]="fxc0q",[4]="fxc0q"},
    [0xAFFE4D73]={[2]="fxc0q",[3]="fxc0q",[4]="fxc0q"},
    [0xC7AA7903]={[2]="fxa4r",[3]="fxa4r"},
    [0xCA817DD4]={[2]="fxa4r",[3]="fxa4r",[4]="fxa40"},
    [0xFFF1EEF1]={[2]="fxa4r",[3]="fxa4r",[4]="fxa40"},
    [0xE04C68F4]={[4]="fxb80"},
    [0x2B8B99DA]={[4]="fxb80"},
    [0xE3527878]={[2]="fxcvr",[3]="fxcvr",[4]="fxcv0"},
    [0x5E9EEE0F]={[2]="fxcvr",[3]="fxcvr",[4]="fxcv0"},
    [0xD91B1B50]={[2]="fxc0r",[3]="fxc0r"},
    [0xCC6F1F58]={[2]="fxc0r",[3]="fxc0r"},
    [0x8338A1AF]={[2]="fxb6i",[3]="fxb6i",[4]="fxb60"},
    [0xB47B81B0]={[2]="fxb6i",[3]="fxb6i",[4]="fxb60"},
    [0x47C0491F]={[4]="fxb80"},
    [0x6C66158A]={[4]="fxb80"},
    [0x36E47B47]={[2]="fxc0q",[3]="fxc0q",[4]="fxc8q"},
    [0x357E30D2]={[2]="fxc0q",[3]="fxc0q",[4]="fxc8q"},
    [0x1D447A70]={[2]="fxb0r",[3]="fxb0r"},
    [0x15090429]={[2]="fxb0r",[3]="fxb0r"},
    [0xA6D500E0]={[2]="fxb0r",[3]="fxb0r"},
    [0xE6EB834C]={[2]="fxb0r",[3]="fxb0r"},
    [0x755B506F]={[2]="fxc0r",[3]="fxc0r"},
    [0xA205D912]={[2]="fxa40",[3]="fxa40",[4]="fxa40"},
    [0xA385D9AE]={[2]="fxa40",[3]="fxa40",[4]="fxa40"},
    [0x4E0CDD8D]={[2]="fxa40",[3]="fxa40"},
    [0x88B0D6E8]={[2]="fxa40",[3]="fxa40"},
    [0xFE26AD38]={[4]="fxc80"},
    [0xED1E0D77]={[4]="fxc80"},
    [0xE3014FE5]={[4]="fxc80"},
    [0x87AD9847]={[4]="fxc80"},
    [0x2D8AA6DA]={[2]="fxb0q",[3]="fxb0q",[4]="fxb8q"},
    [0x32F73513]={[2]="fxb0q",[3]="fxb0q",[4]="fxb8q"},
    [0x5D4A0421]={[2]="fxc0r",[3]="fxc0r"},
    [0x2D0DAF2D]={[2]="fxc0r",[3]="fxc0r"},
    [0xB613C3D8]={[2]="fxbf0",[3]="fxbf0",[4]="fxbf0"},
    [0x50E6F638]={[2]="fxbf0",[3]="fxbf0",[4]="fxbf0"},
}
function mine.detailKey(model,tip,stage)
    local row=mine.detail[tip]
    if row and EXHAUST_MODEL[tip]==model then return row[stage] end
    return nil
end
function mine.pilotFile(model,tip,kind,cause,stage,v,inside)
    if model==EXHAUST_MODEL[0xBDBABCBD] and EXHAUST_MODEL[tip]==model then
        local event=cause=="upshift" and "u" or kind
        return "five_charger_"..event..stage.."_"..v
    end
    if model==EXHAUST_MODEL[0x11B61978] then
        local name,count=inside and "c" or "p",inside and 5 or 8
        if cause=="upshift" then name,count=inside and "g" or "u",inside and 10 or 4
        elseif cause=="limiter" or cause=="launch" then name,count=inside and "b" or "l",4 end
        mine.r33pick=((mine.r33pick or 0)+1)%120
        return "kcm_"..name..(mine.r33pick%count+1)
    end
    local key=mine.detailKey(model,tip,stage)
    if key then
        local code,event
        if cause=="lift" and (kind=="m" or kind=="l") then
            code,event=string.sub(key,4,4),kind
        elseif cause=="upshift" and (kind=="d" or (kind=="m" and stage>=3)) then
            code,event=string.sub(key,5,5),kind=="m" and "h" or "u"
        end
        if code and code~="0" then return string.sub(key,1,3)..code.."_"..event..stage.."_"..v end
    end
    local tag=mine.pilotByTip[tip]
    if not tag or EXHAUST_MODEL[tip]~=model then return nil end
    local event=kind
    if cause=="upshift" then event=kind=="m" and "h" or "u"
    elseif cause=="limiter" then event=kind=="m" and "j" or "q"
    elseif cause=="downshift" and tag=="demon" then event="b" end
    return "five_"..tag.."_"..event..stage.."_"..v
end
function mine.playerFX(car,stage,kind,v,group,retry)
    if (FLAMES_PER[kind] or 0) == 0 or (kind == "d" and stage < 3) then return end
    if not FLAMES or gain<=0 then return end
    local big=kind=="l" and bigFlames
    if mine.tipsFor~=car and (big or now>=(mine.retryTips or 0)) then
        local cached=mine.audioCar==car and mine.audioPart==mine.exhaust and mine.audioTips
        mine.tips=not mine.checkedTips and cached or findTips(car,true)
        mine.audioTips=mine.tips
        mine.offsets,mine.rear=rearOutlets(car,mine.model,mine.tips)
        -- One delayed recheck on a later pop if the part was still streaming.
        if #mine.tips>0 and (mine.tips.bilateral or mine.checkedTips) then
            mine.tipsFor=car
        else
            mine.checkedTips=true
            mine.retryTips=now+1
        end
        if not retry then
            local corrected=0
            if mine.offsets then for _ in mine.offsets do corrected+=1 end end
            log(string.format("FX model %s exhaust %08X: %d anchors, %d rear corrections, rear %.2f, left/right %s",
                tostring(mine.model),mine.exhaust or 0,#mine.tips,corrected,mine.rear or 0,
                mine.tips.bilateral and "paired" or "unconfirmed"))
        end
    end
    -- Only a missed player large burst gets a bounded visual retry. Never
    -- replay sound, alarms, heat, or the launch itself. Never invent a tip.
    if big and (#mine.tips==0 or not assetReady()) then
        if not retry then
            mine.pendingJet={car=car,part=mine.exhaust,stage=stage,v=v,group=group,at=now+.045,expires=now+.15}
        elseif now+.045<=retry.expires then
            retry.at=now+.045
            mine.pendingJet=retry
        else
            log(string.format("big FX missed %s part %08X: %s",tostring(mine.model),mine.exhaust or 0,
                #mine.tips==0 and "no exhaust anchors" or "particle asset unavailable"))
        end
        return
    end
    local flames = addFlames(car, mine.tips, mine.voice, stage, kind, v, 1, group, mine.offsets, mine.exhaust)
    if big and flames>0 and (mine.loggedJetCar~=car or mine.loggedJetPart~=mine.exhaust or retry) then
        mine.loggedJetCar,mine.loggedJetPart=car,mine.exhaust
        log(string.format("big FX queued %s part %08X stage %d %s: %d jets, %s%s",
            tostring(mine.model),mine.exhaust or 0,stage,group,flames,
            flames==2 and queue[#queue].at>queue[#queue-1].at and "staggered" or "simultaneous",retry and " after retry" or ""))
    end
    if big and flames > 0 and not watch then
        loudLogged += 1
        watch = { t = 0, n = 0, stop = now + LENGTH[stage + 1], flames = flames, quiet = loudLogged > 5 }
    end
end
function mine.retryJet()
    local f=mine.pendingJet
    if now<f.at then return end
    mine.pendingJet=nil
    if now>f.expires or mine.car~=f.car or mine.exhaust~=f.part or mine.stage~=f.stage
        or mine.map=="Quiet" or not FLAMES or not bigFlames or not alive(f.car)
        or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",f.car)~=true then return end
    mine.playerFX(f.car,f.stage,"l",f.v,f.group,f)
end
local function myPop(kind, pairedShift, cause)
    local group = cause or "lift"
    local car, stage = mine.car, mine.stage
    if kind ~= "r" then stopRapid() end
    if mine.map=="Quiet" then return end
    local x, y, z = read("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" or not listen() then
        -- Camera/listener state gates positional audio only.
        mine.playerFX(car,stage,kind,mine.last%4+1,group)
        return
    end
    local v = (mine.last + math.random(1, 3) - 1) % 4 + 1 -- never the same clip twice in a row
    mine.last = v
    local inside = read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE", "->b")
    mine.showTip=inside==false
    local trim = inside == false and 0.89125094 or 1 -- exterior only, -1 dB
    if mine.flow then trim*=.78 end
    local bank = POP_TRIM[mine.voice]
    local gain = bank and bank[stage + 1] or 1
    if kind == "s" then gain = 0.5 + 0.5 * gain end
    -- A linked double lands on the rev-match. Give that note room.
    if pairedShift and stage >= 2 then gain *= (stage == 4 and 0.48 or 0.63) end
    if mine.audioCar~=car or mine.audioPart~=mine.exhaust then
        mine.audioCar,mine.audioPart=car,mine.exhaust
        mine.audioTips=mine.tipsFor==car and mine.tips or findTips(car,true)
    end
    local old=mine.voice .. "_p" .. kind .. stage .. "_" .. v
    local file=mine.pilotFile(mine.model,mine.exhaust,kind,cause,stage,v,inside==true)
    local id = mine.popMix>0 and playAt(file or old, car, kind, stage, x, y, z, 40, 400, YOUR_VOLUME * mine.popMix * KIND_VOLUME[kind] * trim * gain, group, mine.audioTips, file and old)
    if (id or mine.popMix==0 or mine.masterMix==0) and YOUR_VOLUME>0 then mine.noteBurst(car,kind,group) end
    if kind == "r" then rapidVoice = id end
    bursts[kind] += 1
    if mine.PARKED_ALARMS and mine.localDriver and id and mine.masterMix>0 and mine.popMix>0 and stage>=2 and YOUR_VOLUME>0
        and ((group=="launch" and (kind=="r" or kind=="l" or kind=="m"))
            or ((group=="lift" or group=="overrun" or group=="limiter") and (kind=="l" or kind=="m"))) then
        mine.alarmBump(car,x,y,z,kind,group)
    end
    mine.playerFX(car,stage,kind,v,group)
end
local activeModel = nil
local function clearShift()
    mine.engine.shiftDue = nil
end
local shiftEnabled = nil
local function setMode(enabled, force)
    if not force and enabled == shiftEnabled then return end
    if not enabled then clearShift() end
    if vise.events and vise.events.emit then
        local ok = pcall(vise.events.emit, "overrun.mode", enabled)
        if ok then shiftEnabled = enabled end
    end
end
if vise.events and vise.events.on and vise.events.emit then
    vise.events.on("redline.turboCar",function(key)
        mine.turboKey=type(key)=="string" and key or nil
        mine.checkAt=0
    end)
    vise.events.on("overrun.renderer", function()
        -- A restarted renderer must wait for a fresh check of the driver and part.
        setMode(false, true)
        mine.lookAt, mine.checkAt = 0, 0
    end)
    vise.events.on("overrun.profile", function(key)
        activeModel = type(key) == "string" and key or nil
        clearShift()
        mine.lookAt = 0
    end)
    vise.events.on("overrun.downshift", function(event)
        if not shiftEnabled or type(event) ~= "table" or event.model ~= activeModel
            or type(event.ms) ~= "number" or event.ms < 0 or event.ms > 500 then return end
        if not mine.stage or not mine.car or mine.model ~= activeModel or myCar() ~= mine.car then return end
        local e = mine.engine
        if e.shiftDue or now - e.lastShift < 0.4 then return end
        -- Put the optional exhaust reply just after the measured rev crest.
        e.shiftDue = now + event.ms * 0.001 + (event.coast and 0.055 or 0.030)
        mine.lookAt = 0
    end)
    setMode(false)
    vise.on_unload(function() setMode(false, true) end)
end
local drivingPops,shiftPops,limiterPops=true,true,true
local launchQuietUntil=0
local pausedBySuite,releaseFirst=false,false
local defaults={LAUNCH_POPS,FLAMES,TRAFFIC}
local function sampleMine(dt)
    -- Car exit already cleared voices, smoke and audience. Do not repeat those
    -- resets on every on-foot tick between the original half-second lookups.
    if not mine.car and now<mine.lookAt and not shiftEnabled then return end
    local sampledCar
    if now >= mine.lookAt then
        mine.lookAt = now + (mine.car and .12 or .5)
        local car = native.available() and myCar() or nil
        sampledCar=car
        if car ~= mine.car then
        drive.primary={}
        if mine.car then mine.previousDriverCar=mine.car end
        mine.showReset() mine.alarmClear() mine.clearContact()
        mine.flowOff()
            mine.resetAudience() mine.audioCar,mine.audioTips=nil,nil
            mine.resetHeat()
            launchQuietUntil,mine.mutedLaunchCar=0,nil
            stopRapid()
            mine.pendingJet,mine.loggedJetCar=nil,nil
            mine.exhaust,mine.idleCar=nil,nil
            mine.car, mine.engine, mine.checkAt = car, newEngine(6500), 0
            local model = car and read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
            mine.model = type(model) == "string" and string.upper(model) or nil
            mine.stage = nil
        end
    end
    local car = mine.car
    if not car or not alive(car) then
        mine.pendingJet=nil
        mine.flowOff()
        mine.resetAudience() mine.resetHeat()
        stopRapid()
        mine.engine.staged = 0
        if shiftEnabled then setMode(false) end
        mine.checkAt = 0
        return
    end
    if now >= mine.checkAt then -- follow the same half-second parts cadence as Spool
        if not mine.model then
            local id=read("ENTITY::GET_ENTITY_MODEL","h->u64",car)
            if type(id)=="string" then mine.model=string.upper(id) end
        end
        mine.checkAt = now + 0.5
        local stage, exhaust, voice, engine = stageOf(car, mine.model)
        -- A rebuild can reuse the handle. Never borrow the donor's exhaust entitlement.
        local modelChanged=false
        if not stage and exhaust and EXHAUST_MODEL[exhaust] and mine.model~=EXHAUST_MODEL[exhaust]
            and (mine.lastProbePart~=exhaust or now>=(mine.nextModelProbe or 0)) then
            mine.lastProbePart,mine.nextModelProbe=exhaust,now+2
            local id=read("ENTITY::GET_ENTITY_MODEL","h->u64",car)
            if type(id)=="string" and string.upper(id)~=mine.model then
                mine.model=string.upper(id)
                modelChanged=true
                stage,exhaust,voice,engine=stageOf(car,mine.model)
            end
        end
        if mine.model and not stage then engine=item(car,ENGINE_SLOT) end
        local engineChanged=engine~=nil and mine.lastEngine~=nil and mine.lastEngine~=engine
        if mine.lastFitCar~=car or mine.lastFitModel~=mine.model or mine.lastEngine~=engine or mine.exhaust~=exhaust then
            mine.lastFitCar,mine.lastFitModel,mine.lastEngine=car,mine.model,engine
            local reason=if stage~=nil then "matched" elseif not exhaust or exhaust==0 then "stock-or-unreadable" elseif not TOP_EXHAUST[exhaust] then "unknown-exhaust" else "model-mismatch"
            log(string.format("FX fit model=%s exhaust=%08X engine=%08X stage=%s reason=%s",tostring(mine.model),
                exhaust or 0,engine or 0,tostring(stage),reason))
        end
        if modelChanged then mine.resetHeat() clearShift() stopRapid() mine.engine=newEngine(6500) end
        if modelChanged or engineChanged or mine.exhaust~=exhaust or mine.tipsFor and mine.tipsFor~=car then
            mine.audioCar,mine.audioTips=nil,nil
            mine.pendingJet=nil
            mine.exhaust,mine.tipsFor,mine.offsets,mine.retryTips,mine.checkedTips=exhaust,nil,nil,0,false
            mine.tips={}
            for i=#queue,1,-1 do if queue[i].group~="traffic" then table.remove(queue,i) end end
        end
        local changed = stage ~= mine.stage or voice ~= mine.voice
        if mine.stage ~= nil and stage == nil then
            clearShift()
            stopRapid()
            mine.engine = newEngine(6500)
        end
        mine.stage, mine.voice = stage, voice
        if mine.prep.enabled then
            local tag=mine.pilotByTip[exhaust]
            local key=stage and (mine.model==EXHAUST_MODEL[0x11B61978] and "r33"
                or (mine.model==EXHAUST_MODEL[0xBDBABCBD] and "five_charger"..stage)
                or ((mine.detailKey(mine.model,exhaust,stage) or tag and EXHAUST_MODEL[exhaust]==mine.model and ("five_"..tag) or voice)..stage))
            if key and (key~=mine.prep.key or now>=(mine.prep.again or 0)) then
                mine.popEvent("W"..key)
                mine.prep.again=now+10
            end
            mine.prep.key=key
        end
        local level=stage or ENGINE_STAGE[engine or 0] or 0
        local turbo=mine.turboKey~=nil and mine.turboKey==mine.model
        mine.showGrade=level
        mine.thermalSetup(car,level,turbo)
        mine.standout=mine.interest(mine.model,level,stage~=nil,turbo)
        mine.fittedTint=stage and mine.colors[item(car,0x2A1B3FE0)] or nil
        mine.map=mine.MAPS[mine.model] or mine.MAP
        mine.nosAllowed=mine.NITROUS and mine.model~=nil and (stage~=nil or mine.rebuilt[mine.model]~=nil) and
            read("VEHICLE::_HAS_NITROUS","h->b",car)==true
        mine.engine.afterfire=turbo and (stage or 0)>=2 and
            (mine.map=="Race" or mine.map=="Show")
        -- Keep the suite switch authoritative even on a rebuilt stock car.
        setMode(AGGRESSIVE_DOWNSHIFTS and (stage ~= nil or mine.rebuilt[mine.model] ~= nil or mine.soloShift[mine.model] or mine.model==EXHAUST_MODEL[0x11B61978]))
        local key = tostring(exhaust)
        if not stage and not told[key] then
            told[key] = true
            log(string.format("no exhaust pops: exhaust item %s is not eligible",
                type(exhaust) == "number" and string.format("%08X", exhaust) or "(stock)"))
        end
        if stage and changed then
            if FLAMES then assetReady() end
        end
    end
    mine.slow=dt>.055
    if not (REV_BATTLES and mine.supportedPipe) and not mine.wantsAudience() and not mine.stage and not mine.standout and not mine.nosAllowed and not (FLAMES and mine.heatEnabled and gain>0 and mine.supportedPipe) then
        if mine.idleCar~=car then
            mine.idleCar=car
            if mine.flow then mine.flowOff() end
            mine.resetAudience() mine.resetHeat() clearShift()
        end
        return
    end
    mine.idleCar=nil
    local linked = shiftEnabled and activeModel ~= nil and activeModel == mine.model
    if mine.engine.shiftDue and (myCar() ~= car
        or bit32.band(read("MISC::_GET_PAUSE_STATE_FLAGS", "->i32") or 0, 3) ~= 0) then
        clearShift()
        return
    end
    local rpm = read(RPM, "h->f32", car)
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", car)
    if mine.away then
        if mine.flow then mine.flowOff() end
        local x,y,z=read(CAM_POS,"->v3")
        local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        if not (x and y and z and a and b and c) or (a-x)^2+(b-y)^2+(c-z)^2>38^2 then
            mine.heatHitch(dt) stopRapid() clearShift() mine.engine.staged=0 return
        end
        if speed and speed<1 and (not rpm or rpm<150) and read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)==true then rpm=IDLE end
    end
    if type(rpm) ~= "number" or type(speed) ~= "number" or rpm < 300 then
        mine.flowOff()
        mine.resetAudience()
        mine.heatHitch(dt)
        mine.engine.staged = 0
        stopRapid()
        return
    end
    local running=read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",car)
    if running==false or read("ENTITY::IS_ENTITY_DEAD","h->b",car)==true then
        mine.pendingJet=nil
        stopRapid() mine.flowOff() mine.resetHeat() clearShift() mine.engine.staged=0 return
    end
    local gas=drive.sample(drive.primary,car,rpm,speed,mine.away and not valid(read(SEAT,"h,i32->h",car,-1)))
    local chord=mine.launchChord(speed,gas)
    mine.flowStep(car,rpm,gas,dt)
    mine.exhaustHeat(dt,car,rpm,speed,gas,chord,sampledCar,running)
    mine.audience(car,rpm,speed,gas,dt)
    if mine.PARKED_ALARMS then mine.alarmRev(car,rpm,speed,gas,dt,chord) end
    if not mine.stage then
        if REV_BATTLES and mine.localDriver and mine.supportedPipe then mine.battleSample(car,rpm,speed,gas,dt,chord) end
        clearShift() return
    end
    if not (REV_BATTLES or drivingPops or shiftPops or limiterPops or LAUNCH_POPS or AGGRESSIVE_DOWNSHIFTS) then return end
    if releaseFirst then
        if chord then return end
        releaseFirst=false
        mine.engine.lastLift=now
        return
    end
    -- Holding the controls through ignition must not bank launch time.
    -- Check an active launch on release too, so engine shutdown cannot fire the exit bang.
    if (chord or mine.engine.staged > 0 or rapidVoice) and
        read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", car) ~= true then
        mine.engine.staged = 0
        stopRapid()
        clearShift()
        return
    end
    -- Muting launch also bypasses limiter pops while staged. Clear the
    -- pedal history so releasing any control cannot cause a delayed shot.
    -- Either brake can be released a frame (or seconds) before the pedal.
    -- Keep the same parked pull quiet, then re-arm normal driving and free revs.
    if not LAUNCH_POPS then
        if chord then
            if mine.mutedLaunchCar~=car and gas>=0.5 then
                log("launch muted: brake + handbrake + throttle")
                mine.mutedLaunchCar=car
            end
            launchQuietUntil=now+0.42
        elseif mine.mutedLaunchCar==car then
            if speed>=4 or gas<=0.15 then
                mine.mutedLaunchCar=nil
            end
            launchQuietUntil=now+0.42
        end
    end
    if not LAUNCH_POPS and now<launchQuietUntil then
        if REV_BATTLES and mine.localDriver then mine.battleSample(car,rpm,speed,gas,dt,chord) end
        local e=mine.engine
        e.staged,e.sinceGas,e.limiter,e.tail,e.lastLift=0,9,0,0,now
        table.clear(e.hist)
        clearShift()
        stopRapid()
        return
    end
    local kind, cause = engineStep(mine.engine, mine.stage, mine.voice, rpm, speed, gas, dt, chord, linked)
    if mine.map=="Quiet" or kind == "stop" or (cause=="launch" and not LAUNCH_POPS) then
        stopRapid()
    elseif kind and (cause=="launch" or
        (drivingPops and (cause=="lift" or cause=="overrun")) or
        (shiftPops and (cause=="upshift" or cause=="downshift")) or
        (limiterPops and cause=="limiter")) then
        why[cause] += 1
        myPop(kind, linked and cause == "downshift", cause)
    end
    if REV_BATTLES and mine.localDriver then mine.battleSample(car,rpm,speed,gas,dt,chord) end
end

---------------------------------------------------------------- traffic
local ownCar -- the car you are in: not traffic
local known, knownCount = {}, 0 -- every car already looked at: handle -> true
local fresh = {}                -- handles waiting to be looked at
local tuned = {}                -- cars with their top exhaust fitted
local roamers = {}              -- drivers further out, used to see past the 60 m the game lists
local scanAt, scanFar, sampleAt = 4, false, 0
local checked, found, heard, street = 0, 0, 0, 0
local lastPlay = -9
local out = buffer.create(16)
local hopProven = vise.storage.get("far_scan") == "ok"
local canHop = true -- if the game ever crashed inside the first far scan, it stays off
if vise.storage.get("far_scan") == "testing" then vise.storage.set("far_scan", "off") end
if vise.storage.get("far_scan") == "off" then canHop = false log("far scan off: it did not return last time") end

local function carsNear(ped,localScan)
    buffer.fill(out, 0, 0)
    local ok = pcall(native.call, "PED::GET_PED_NEARBY_VEHICLES", "h,buf->", ped, out)
    if not ok then return end
    local at = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 4294967296
    if at < 65536 then return end
    -- checked read: nil instead of a fault. The list holds 32 cars, so one read covers it.
    local list = vise.memory.read(at, 0x28 + 32 * 16)
    if not list or buffer.readu32(list, 0x10) ~= 0x10 then return end
    local count = math.min(buffer.readu32(list, 0x08), 32)
    if localScan and mine.PARKED_ALARMS and mine.localDriver and (not mine.showList or mine.showIndex>=mine.showCount or now>=mine.showUntil) then
        mine.showList,mine.showIndex,mine.showCount,mine.showUntil=list,0,count,now+2.3
    end
    if not TRAFFIC then return end -- Show can read the local list without enabling ambient pops.
    for i = 0, count - 1 do
        local h = buffer.readstring(list, 0x28 + i * 16, 16)
        if not known[h] and valid(h) then
            known[h] = true
            knownCount += 1
            table.insert(fresh, h)
        end
    end
end
local function distance(car, cx, cy, cz)
    local x, y, z = read("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
    if type(x) ~= "number" or type(z) ~= "number" then return nil end
    return math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2 + (z - cz) ^ 2), x, y, z
end
-- Street events use the traffic scan. Probe a single nearby offset only after
-- a loud miss while stopped. No alarm writes during discovery.
-- Fail closed when a runner cannot confirm the current scene and vehicle state.
do
    local target,source,expires,closest,nextAt=nil,nil,0,0,0
    local pressure,pressureAt,checkAlarm,alarmHint=0,-10,nil,0
    local burstCar,bx,by,bz,burstGroup,attempt,review=nil,0,0,0,nil,nil,0
    -- Three staggered requests per rolling 20 s, and two minutes per vehicle.
    local recent,slots={},{}
    local revAt,revHold,revOwner,firstBurst=0,0,nil,0
    local function cooling(h) return recent[h] and recent[h]>now end
    local function reserve(h)
        for key,t in recent do if now>=t then recent[key]=nil end end
        recent[h]=now+120
        if #slots==3 then table.remove(slots,1) end
        table.insert(slots,now)
        nextAt=math.max(now+2.25,#slots==3 and slots[1]+20 or 0)
    end
    local function clearPath(h,own,d)
        if read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,own,false,true)==true then return true end
        -- A bumper or pillar may occlude only one endpoint. Never accept two blocked traces.
        return d<=10 and read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",own,h,false,true)==true
    end
    local recheck
    local parkedAt,probeUntil,probeAt,probeSide={},0,0,0
    local lastReason,nearMiss,reasonAt="no empty candidate",1e6,0
    local function missed(reason,d)
        if now>=reasonAt or d<=nearMiss then
            lastReason,nearMiss,reasonAt=reason,d,now+3
        end
        return false
    end
    -- The two private flags are estimates. Their disagreement is not proof of
    -- ownership. Keep player, occupant and scripted exclusions independent.
    local function parked(h,d,final)
        if h==mine.previousDriverCar or h==read("PLAYER::GET_PLAYERS_LAST_VEHICLE","->h") then return missed("recent player vehicle",d) end
        if read("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
            or read("ENTITY::_ENTITY_IS_IN_ANY_SCRIPTED_SCENE","h->b",h)~=false then return missed("protected scene",d) end
        if read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",h)~=false
            or read("VEHICLE::IS_VEHICLE_SEAT_FREE","h,i32->b",h,-1)~=true
            or read("VEHICLE::GET_VEHICLE_NUMBER_OF_PASSENGERS","h->i32",h)~=0 then
            parkedAt[h]=nil return missed("running or occupied",d)
        end
        local tagged=read("VEHICLE::_GET_IS_VEHICLE_PARKED","h->b",h)
        local unclaimed=read("VEHICLE::_GET_IS_VEHICLE_PARKED_AND_UNCLAIMED","h->b",h)
        if tagged==true and unclaimed==true then return true end
        if type(tagged)~="boolean" or type(unclaimed)~="boolean" or unclaimed then return missed("invalid flags",d) end
        -- A tagged car with the second flag clear must also have a stable
        -- population ID, no theft flag and two stationary observations.
        local pop
        if tagged then
            pop=read("ENTITY::GET_ENTITY_POPULATION_TYPE","h->u32",h)
            if type(pop)~="number" or pop==0 or read("VEHICLE::IS_VEHICLE_STOLEN","h->b",h)~=false then
                return missed("unknown population or stolen",d)
            end
        end
        local v=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
        if type(v)~="number" or not (v>=0 and v<.08) or read("VEHICLE::IS_VEHICLE_STOPPED","h->b",h)~=true then
            parkedAt[h]=nil return missed("not stopped",d)
        end
        local px,py,pz=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if type(px)~="number" or type(py)~="number" or type(pz)~="number" then return missed("no position",d) end
        local sample=parkedAt[h]
        if not sample or sample.pop~=pop or now-sample.last>4 or (px-sample.x)^2+(py-sample.y)^2+(pz-sample.z)^2>.04 then
            if not final then
                local count=0
                for car,row in parkedAt do
                    if now-row.last>4 then parkedAt[car]=nil else count+=1 end
                end
                if count<12 then
                    parkedAt[h]={x=px,y=py,z=pz,at=now,last=now,pop=pop}
                    if not recheck or d<recheck.d or now>recheck.at+1 then
                        recheck={h=h,at=now+.68,d=d,own=mine.car}
                    end
                end
            end
            return missed("checking stationary",d)
        end
        sample.last=now
        if now-sample.at<.65 then return missed("checking stationary",d) end
        return true
    end
    local function audible() return mine.masterMix>0 and (mine.popMix>0 or (mine.revEnabled and mine.revMix>0)) end
    mine.alarmAudible=audible
    function mine.alarmRev(car,rpm,speed,gas,dt,chord)
        if revOwner~=car then revOwner,revHold,revAt=car,0,0 end
        if not mine.localDriver or chord or rapidVoice or mine.engine.staged>=.25 or not mine.stage or mine.stage<2
            or not mine.revEnabled or mine.revMix<=0 or mine.masterMix<=0 or pausedBySuite or releaseFirst
            or dt>.12 or dt<=0 or math.abs(speed)>1 or gas<.35 or rpm<math.max(3300,.65*mine.engine.red)
            or now<nextAt then revHold=0 return end
        revHold+=dt
        if revHold<.15 or now<revAt or now-pressureAt<.30 then return end
        revAt=now+.4
        local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        mine.alarmBump(car,x,y,z,"rev","rev")
    end
    function mine.alarmProbe()
        if now>=probeUntil or now<probeAt or now<nextAt or (target and now<expires)
            or not mine.localDriver or not mine.car or not audible() then return false end
        probeAt=now+.42
        local v=read("ENTITY::GET_ENTITY_SPEED","h->f32",mine.car)
        if type(v)~="number" or not (v>=0 and v<.65) then probeUntil=0 return false end
        probeSide=probeSide%4+1
        local dx=probeSide==1 and -5 or probeSide==2 and 5 or 0
        local dy=probeSide==3 and -6 or probeSide==4 and 6 or 0
        local x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",mine.car,dx,dy,0)
        if type(x)~="number" or type(y)~="number" or type(z)~="number" then return false end
        local h=read("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",x,y,z,6.5,"0x0",70)
        if h~=mine.car and alive(h) and not valid(read(SEAT,"h,i32->h",h,-1)) then
            local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",mine.car,true)
            if type(a)=="number" and type(b)=="number" and type(c)=="number" then mine.alarmObserve(h,a,b,c) end
        end
        return true
    end
    function mine.alarmCheck()
        if burstCar and (now-pressureAt>1.05 or not mine.localDriver or mine.car~=burstCar) then burstCar,pressure=nil,0 end
        if burstCar and not (target and now<expires) and recheck and now>=recheck.at then
            local r=recheck
            recheck=nil
            if r.own==burstCar and mine.car==burstCar and now-r.at<1.1 and alive(r.h) then
                mine.alarmObserve(r.h,bx,by,bz)
            end
        end
        if burstCar and target and now>=review and now>=nextAt and mine.localDriver and mine.car==burstCar then
            review=now+.15
            if mine.masterMix>0 and (if burstGroup=="rev" then mine.revEnabled and mine.revMix>0 else mine.popMix>0) then
                attempt(burstCar,bx,by,bz,burstGroup)
            end
        end
        if not checkAlarm or now<checkAlarm.at then return end
        local h=checkAlarm.h
        checkAlarm=nil
        local on=alive(h) and read("VEHICLE::IS_VEHICLE_ALARM_ACTIVATED","h->b",h)
        log("parked alarm active="..tostring(on))
        -- A failed request remains isolated to that vehicle for the same cooldown.
    end
    function mine.alarmClear()
        revOwner,revHold,revAt=nil,0,0
        target,source,expires,closest=nil,nil,0,0
        pressure,pressureAt,checkAlarm=0,-10,nil
        recheck=nil
        table.clear(parkedAt) probeUntil,reasonAt,burstCar,review=0,0,nil,0
    end
    function mine.alarmObserve(car,cx,cy,cz)
        if cooling(car) then return end
        if not mine.car or not mine.localDriver or now<nextAt or not audible() then return end
        local d,_,_,z=distance(car,cx,cy,cz)
        if not d or car==mine.car then return end
        if d<=1.5 or d>22 or math.abs(z-cz)>2.5 then return missed("range or elevation",d) end
        if now<expires and source==mine.car and target~=car and d>=closest then return end
        if not parked(car,d,false) then return end
        if not clearPath(car,mine.car,d) then return missed("blocked",d) end
        if target~=car and now>=alarmHint then
            log(string.format("parked candidate %.1fm %s",d,parkedAt[car] and "stationary" or "tagged"))
            alarmHint=now+3
        end
        -- Evidence belongs to the source and location, not the order of the scan.
        if target~=car or source~=mine.car then review=now end
        target,source,expires,closest=car,mine.car,now+5,d
    end
    function mine.alarmBump(car,x,y,z,kind,group)
        if not mine.PARKED_ALARMS or now<nextAt or not mine.localDriver or mine.masterMix<=0 or mine.car~=car then return end
        if group=="rev" then
            if not mine.revEnabled or mine.revMix<=0 then return end
        elseif mine.popMix<=0 then return end
        if type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
        if burstCar~=car or now-pressureAt>1.05 or (x-bx)^2+(y-by)^2+(z-bz)^2>9 then pressure=0 firstBurst=now end
        pressure=math.max(0,pressure-.17*(now-pressureAt))+(group=="rev" and .49 or kind=="r" and .70 or kind=="m" and .86 or 1.4)
        burstCar,bx,by,bz,burstGroup,pressureAt=car,x,y,z,group,now
        if not target or now>=expires or source~=car then
            probeUntil=now+3.8
            if now>=alarmHint then
                alarmHint=now+6
                log("parked alarm scan: "..(now<reasonAt and string.format("%s %.1fm",lastReason,nearMiss) or "no empty candidate"))
            end
            return
        end
        attempt(car,x,y,z,group)
    end
    attempt=function(car,x,y,z,group)
        local h=target
        if not h or h==car or source~=car or now>=expires or now<nextAt or cooling(h) then return end
        local function threshold(d)
            return d<=8 and 1.12 or d<=14 and 1.64 or d<=18 and 2.1 or 2.7
        end
        -- Give the rotating nearby list time to find a closer parked car.
        if closest>8 and now<firstBurst+.42 then review=firstBurst+.42 return end
        if pressure<threshold(closest) then review=now+1.06 return end
        local function reject(reason)
            target,source=nil,nil
            if now>=alarmHint then alarmHint=now+3 log("parked alarm skipped: "..reason) end
        end
        if not alive(h) or myCar()~=car or not mine.localDriver then return reject("vehicle changed") end
        local ax,ay,az=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",car,true)
        if type(ax)~="number" or type(ay)~="number" or type(az)~="number"
            or (ax-x)^2+(ay-y)^2+(az-z)^2>9 then return reject("source moved") end
        local d,_,_,hz=distance(h,x,y,z)
        if not d or d<=1.5 or d>22 or math.abs(hz-z)>2.5 then return reject("range") end
        if pressure<threshold(d) then closest=d review=now+1.06 return end
        if not parked(h,d,true) then return reject(lastReason) end
        if not clearPath(h,car,d) then return reject("blocked") end
        if read("VISE::_IS_MISSION_ACTIVE","->b")~=false
            or read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")~=0
            or read("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")~=false then return reject("mission or pause") end
        if read("ENTITY::IS_ENTITY_DEAD","h->b",h)~=false
            or read("VEHICLE::IS_VEHICLE_ALARM_ACTIVATED","h->b",h)~=false then return reject("dead or alarm busy") end
        local model=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
        local ped=mine.playerPed()
        if type(model)~="string" or read("VEHICLE::IS_THIS_MODEL_A_CAR","u64->b",model)~=true
            or type(speed)~="number" or not (speed>=0 and speed<.10)
            or NOT_IN_TRAFFIC[item(h,EXHAUST_SLOT)] then return reject("restricted type or moving") end
        if not valid(ped) or read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",ped)~=0 then return reject("wanted or unavailable") end
        -- Consume this burst only. Keep the other stationary observations.
        reserve(h)
        target,source,expires,closest,pressure,pressureAt,burstCar,review=nil,nil,0,0,0,-10,nil,0
        parkedAt[h]=nil
        if recheck and recheck.h==h then recheck=nil end
        -- One request only. No forced rearming, ownership edits, alarm timer, or wanted writes.
        read("VEHICLE::START_VEHICLE_ALARM","h->",h)
        checkAlarm={at=now+.42,h=h}
        log(string.format("parked alarm requested source=%s distance=%.1fm model=%s",group or "lift",d,model))
    end
end
local function inspect(car, cx, cy, cz)
    if car==mine.car or not alive(car) then return end
    checked += 1
    local driver = read(SEAT, "h,i32->h", car, -1)
    if valid(driver) then
        local d = distance(car, cx, cy, cz)
        if d and d > 35 and d < TRAFFIC_RANGE * 0.7 then
            table.insert(roamers, { ped = driver, at = now })
            if #roamers > 12 then table.remove(roamers, 1) end
        end
    end
    -- The local Show scan handles parking using the driver position, never the distant traffic camera.
    local stage, exhaust, voice = stageOf(car)
    if stage and NOT_IN_TRAFFIC[exhaust] then return end
    if stage then
        found += 1
    elseif STREET_CARS > 0 and valid(driver) and math.random() < STREET_CARS then
        local model = read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
        voice = type(model) == "string" and SPORTY[string.upper(model)]
        if not voice then return end
        stage = math.max(ENGINE_STAGE[item(car, ENGINE_SLOT) or 0] or 0, math.random(1, 3))
        street += 1
    end
    if not stage then return end
    if #tuned >= 8 then table.remove(tuned, 1) end
    table.insert(tuned, { car = car, exhaust=exhaust, stage = stage, voice = voice, engine = newEngine(5200), gas = 0, last = 0 })
end
local function scan()
    if knownCount > 400 then -- forget old cars now and then
        table.clear(known) table.clear(fresh) knownCount = 0
        for _, t in tuned do known[t.car] = true knownCount += 1 end
    end
    scanFar = not scanFar
    if scanFar and canHop then
        while #roamers > 0 do
            local r = table.remove(roamers, math.random(#roamers))
            if now - r.at < 12 and alive(r.ped) then
                if not hopProven then
                    vise.storage.set("far_scan", "testing")
                    carsNear(r.ped)
                    vise.storage.set("far_scan", "ok")
                    hopProven = true
                else
                    carsNear(r.ped)
                end
                return
            end
        end
    end
    local ped = mine.playerPed()
    if not valid(ped) then return end
    local own = mine.rideOf(ped)
    if valid(own) then
        for k = #tuned, 1, -1 do if tuned[k].car == own then table.remove(tuned, k) end end
        if not known[own] then known[own] = true knownCount += 1 end
        ownCar = own
    elseif ownCar then
        known[ownCar] = nil -- you left it: anyone who drives it off counts as traffic
        ownCar = nil
    end
    carsNear(ped,true)
end
local pending = {} -- far bangs arrive late, like real sound
-- Show mode. Only the alarm feature needs its own parked-vehicle pass.
do
    local scanned=0
    local arm,revCar,priorRPM,peakUntil,peakRPM=nil,nil,0,0,0
    local launchLock,readyAt=false,0
    function mine.showReset()
        mine.showList=nil scanned=0
    end
    function mine.showStep()
        if mine.PARKED_ALARMS then mine.alarmCheck() if mine.alarmProbe() then return end end
        if not mine.showList or now>mine.showUntil or not mine.localDriver or not mine.car or now<scanned
            or mine.showIndex>=mine.showCount or mine.masterMix<=0 then return end
        scanned=now+.031
        local h=buffer.readstring(mine.showList,40+16*mine.showIndex,16)
        mine.showIndex+=1
        if h==mine.car or not alive(h) then return end
        local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",h)
        if type(speed)~="number" or speed<0 or speed>=.10 then return end
        local x,y,z=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",mine.car,true)
        if type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
        local driver=read(SEAT,"h,i32->h",h,-1)
        if not valid(driver) then
            if mine.PARKED_ALARMS and speed<.10 then mine.alarmObserve(h,x,y,z) end
            return
        end
    end
    function mine.battleReset()
        arm,revCar,peakUntil,peakRPM,launchLock=nil,nil,0,0,false
    end
    local function freeDrive(own)
        local mission=vise.story and vise.story.is_mission_active or (vise.gameui and vise.gameui.mission_flag)
        local ok,on
        if type(mission)=="function" then ok,on=pcall(mission)
        else ok,on=true,read("VISE::_IS_MISSION_ACTIVE","->b") end
        if not ok or on~=false or myCar()~=own or not mine.localDriver then return end
        local me=mine.playerPed()
        if not valid(me) or read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)~=0
            or read("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")~=false
            or read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")~=0
            or read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",own)~=true
            or read("PED::IS_PED_DEAD_OR_DYING","h,b->b",me,true)~=false then return end
        return me
    end
    -- Only a player's released blip may ask for a reply. The existing nearby
    -- engine channel picks a real vehicle. No traffic-pop WAV or game task.
    function mine.battleSample(own,rpm,speed,gas,dt,chord)
        mine.battleBeat=now
        if revCar~=own or speed>.65 then
            if revCar and revCar~=own then launchLock=false arm=nil end
            revCar,priorRPM,peakUntil,peakRPM=own,rpm,0,0
        end
        if drive.primary.estimated and speed<=.65 then
            if rpm>=1550 and rpm>priorRPM+50 then peakUntil=now+.26 peakRPM=rpm end
            if rpm<peakRPM*.76 then peakUntil=0 end
            if now<peakUntil then gas=math.max(gas,.27) end
        end
        priorRPM=rpm
        if chord or rapidVoice or mine.engine.staged>=.25 then launchLock=true end
        if launchLock and gas<.16 and not rapidVoice and mine.engine.staged==0 then launchLock=false arm=nil end
        if mine.masterMix<=0 or not mine.revEnabled or mine.revMix<=0 or pausedBySuite or releaseFirst
            or launchLock or math.abs(speed)>1.25 or dt>.16 or now<readyAt then arm=nil return end
        local a
        -- Start at pedal onset, then allow the tach to catch up after a short tap.
        if gas>.16 or (gas>.10 and ((arm and arm.pedal<=.16) or (not arm and rpm>=math.max(1650,mine.engine.red*.25)))) then
            if not arm then arm={own=own,exhaust=mine.exhaust,peak=0,hold=0,pedal=0} end
            arm.peak,arm.hold,arm.pedal,arm.last=math.max(arm.peak,rpm),arm.hold+dt,math.max(arm.pedal,gas),now
        elseif arm then
            a=arm
            if a.own~=own or now-a.last>.22 then arm=nil return end
            a.peak=math.max(a.peak,rpm)
            if gas>math.min(.16,a.pedal*.7) or a.peak<math.clamp(mine.engine.red*.22,1400,1850) then return end
            arm=nil
            if (a.hold<.049 and a.pedal<.48) or a.hold>5 then return end
            if not freeDrive(own) or a.exhaust~=mine.exhaust or #own~=16 then return end
            if vise.events and vise.events.emit then
                local effort=math.floor(100*math.clamp(a.peak/math.max(4000,mine.engine.red),.25,1)+.5)
                local id=own:gsub(".",function(c)return string.format("%02X",string.byte(c))end)
                pcall(vise.events.emit,"redline.reply",id..tostring(effort))
                readyAt=now+1.8
            end
        end
    end
end
-- End Show response

local function popTraffic(t, kind, d, x, y, z)
    if mine.other.car==t.car then mine.other.noteBurst(t.car,kind) end
    lastPlay = now
    heard += 1
    local v = t.last % 2 + 1
    t.last = v
    local bank = d < 45 and "n" or d < 130 and "m" or "f"
    if d<70 and (not t.tips or (#t.tips==0 and now>=(t.retryTips or 0))) then
        t.tips=findTips(t.car,true)
        if #t.tips==0 then t.retryTips=now+2 end
    end
    table.insert(pending, {tips=t.tips,
        at = now + d / 343, car = t.car, x = x, y = y, z = z, kind = kind, stage = t.stage,
        file = t.voice .. "_" .. bank .. kind .. t.stage .. "_" .. v,
        volume = 10 ^ ((TRAFFIC_LEVEL - TRAFFIC_FADE * math.log(math.max(d, 15) / 15, 2)) / 20) * KIND_VOLUME[kind],
    })
    -- Use only the existing speed-of-sound interval. A cold miss never postpones playback.
    if mine.prep.enabled and mine.masterMix>0 then mine.popEvent("T"..pending[#pending].file) end
    if d < 70 and (kind == "m" or kind == "l") then
        addFlames(t.car, t.tips, t.voice, t.stage, kind, v, 0.7, nil, nil, t.exhaust)
    end
end
local function playPending()
    for k = #pending, 1, -1 do
        local p = pending[k]
        if now >= p.at then
            table.remove(pending, k)
            playAt(p.file, p.car, p.kind, p.stage, p.x, p.y, p.z, TRAFFIC_RANGE + 100, TRAFFIC_RANGE + 200, p.volume,nil,p.tips)
        end
    end
end
local topRevs = 0
local function sampleTuned(t, cx, cy, cz, dt)
    if t.car==mine.car or not alive(t.car) then known[t.car]=nil return false end
    if t.asleep and now<t.asleep then return true end
    local rpm = read(RPM, "h->f32", t.car)
    -- A parked traffic car with a stopped engine cannot produce a pop. Recheck
    -- before its distance expiry. Do not downsample moving or running engines.
    if type(rpm)=="number" and rpm<1 and t.v==0 and now<(t.checkAt or 0) then
        t.asleep=math.min(now+.12,t.checkAt)
        return true
    end
    t.asleep=nil
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", t.car)
    if type(rpm) ~= "number" or type(speed) ~= "number" then return false end
    if t.v and rpm>=300 and rpm<=15000 and speed>=0 and speed<300 then
        if now>=(t.poll or 0) then
            t.poll=now+.065
            if read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING","h->b",t.car)~=true or read("ENTITY::IS_ENTITY_DEAD","h->b",t.car)==true then
                t.v=nil t.gas=0 t.control=nil t.asleep=now+.25 t.engine=newEngine(5200) return true
            end
            t.control=t.control or {}
            t.gas=drive.sample(t.control,t.car,rpm,speed,false)
        end
        if speed > 2 then topRevs = math.max(topRevs, rpm) end
        local kind = engineStep(t.engine, t.stage, t.voice, rpm, speed, t.gas, dt)
        if kind == "s" then kind = "d" end -- single ticks would be lost in the street noise
        if kind and now - lastPlay > 0.25 then
            if not cx then cx,cy,cz=mine.camera() end
            if type(cx)~="number" or type(cz)~="number" then return true end
            local d, x, y, z = distance(t.car, cx, cy, cz)
            if d and d <= TRAFFIC_RANGE then popTraffic(t, kind, d, x, y, z) end
        end
    end
    t.v = speed
    if now >= (t.checkAt or 0) then
        t.checkAt = now + 5
        if not cx then cx,cy,cz=mine.camera() end
        if type(cx)~="number" or type(cz)~="number" then return true end
        local d = distance(t.car, cx, cy, cz)
        if not d or d > TRAFFIC_RANGE + 80 then known[t.car] = nil return false end
    end
    return true
end
local function traffic(dt,probeClock)
    clipCost.scan,clipCost.inspect,clipCost.sample=0,0,0
    if not TRAFFIC and mine.PARKED_ALARMS and now>=scanAt
        and mine.localDriver and mine.car and mine.alarmAudible() and native.available() then
        scanAt=now+.9
        local ped=mine.playerPed()
        if valid(ped) then carsNear(ped,true) end
    end
    local listening = now < soundUntil or #pending > 0
    local busy = #fresh > 0 or listening or #voices > 0 or (TRAFFIC and now >= scanAt) or #tuned > 0
    if not busy or not native.available() then return end
    if TRAFFIC and now >= scanAt then
        scanAt = now + 0.9
        local t=probeClock and probeClock()
        scan()
        if t then clipCost.scan=(probeClock()-t)*1000 end
    end
    local cx, cy, cz
    if listening or #fresh>0 or (#voices>0 and now>=sampleAt) then
        if listening then cx,cy,cz=listen() else cx,cy,cz=mine.camera() end
        if type(cx)~="number" or type(cz)~="number" then return end
    end
    if #pending > 0 then playPending() end
    if #fresh > 0 then
        local t=probeClock and probeClock()
        inspect(table.remove(fresh),cx,cy,cz)
        if t then clipCost.inspect=(probeClock()-t)*1000 end
    end
    local sampling=#tuned>0 and probeClock and probeClock()
    for k = #tuned, 1, -1 do
        if not sampleTuned(tuned[k], cx, cy, cz, dt) then table.remove(tuned, k) end
    end
    if sampling then clipCost.sample=(probeClock()-sampling)*1000 end
    if now >= sampleAt then
        sampleAt = now + 0.2
        for k = #voices, 1, -1 do
            local v = voices[k]
            if now >= v.stop then
                table.remove(voices, k)
            elseif moveWorks and alive(v.car) then
                local d, x, y, z = distance(v.car, cx, cy, cz)
                if d then x,y,z=mine.atBones(v.car,v.tips,x,y,z) end
                if d and not pcall(mine.moveClip, v.id, x, y, z) then moveWorks = false end
            end
        end
    end
end

---------------------------------------------------------------- frame loop
local reportAt = 60
local function report()
    local mean, worst = -1, -1
    local ok, snap = pcall(function() return (vise :: any).perf.stats() end)
    if ok and type(snap) == "table" and type(snap.scripts) == "table" then
        local rows={}
        for _,s in snap.scripts do
            if type(s)~="table" then continue end
            local key=string.lower(tostring(s.name)):gsub("\\","/"):match("([^/]+)$")
            if not key then continue end
            key=key:gsub("%.luau?$","")
            if key=="overrun" or key=="enginetone" or key=="redline" then
                local avg,peak=tonumber(s.avg_ms),tonumber(s.max_ms)
                if key=="overrun" then mean,worst=avg or -1,peak or -1 end
                if avg and peak then table.insert(rows,string.format("%s %.4f/%.3f",key,avg,peak)) end
            end
        end
        if #rows>0 then log("VISE script avg/max ms | "..table.concat(rows," | ")) end
    end
    log(string.format("cost %.3f ms average, %.2f ms worst | yours: %d big triggers, %d bursts, %d doubles, %d singles, %d launch runs (lift %d, upshift %d, downshift %d, limiter %d, overrun %d; redline %d)",
        mean, worst, bursts.l, bursts.m, bursts.d, bursts.s, bursts.r, why.lift, why.upshift, why.downshift, why.limiter, why.overrun,
        mine.engine.red // 1))
    mine.heatReport()
    if mine.prep.hit+mine.prep.miss>0 then
        log(string.format("player PCM prepared %d, direct %d, prepared peak %.3f ms",mine.prep.hit,mine.prep.miss,mine.prep.worst))
    end
    local trafficStats=mine.prep.street
    if trafficStats.hit+trafficStats.miss>0 then
        log(string.format("traffic PCM prepared %d, direct %d, peaks %.3f/%.3f ms",trafficStats.hit,trafficStats.miss,trafficStats.worst,trafficStats.direct))
    end
    log(string.format("audio max play %.2f ms, silent warm-up off | FX calls %d, stale %d, errors %d | traffic checked %d, top exhaust %d, street %d, pops %d, top revs %d",
        clipCost.play,sent,skipped,failed,checked,found,street,heard,topRevs // 1))
end
if vise.events and vise.events.on and vise.events.emit then
    vise.events.on("redline.level",function(v)
        if type(v)~="string" or not v:match("^[0-9A]$") then return end
        mine.masterMix=tonumber(v,16)/10
        if mine.masterMix==0 then
            mine.alarmClear()
            if REV_BATTLES then mine.battleReset() end
            mine.resetAudience()
            for i=#voices,1,-1 do
                local voice=voices[i]
                if voice.id==rapidVoice then rapidVoice=nil end
                if now<voice.stop then pcall(mine.stopClip,voice.id) end
                voices[i]=nil
            end
            stopRapid()
        end
    end)
    vise.events.on("redline.mix",function(v)
        if type(v)~="string" or #v~=8 or not v:match("^[01][01][0-9A]+$") then return end
        mine.revMix,mine.scMix=tonumber(v:sub(3,3),16)/10,tonumber(v:sub(6,6),16)/10
        mine.popMix=tonumber(v:sub(4,4),16)/10
        if mine.popMix==0 then
            if mine.PARKED_ALARMS then mine.alarmClear() end
            for i=#voices,1,-1 do
                local voice=voices[i]
                if voice.group~="traffic" then
                    if voice.id==rapidVoice then rapidVoice=nil end
                    if now<voice.stop then pcall(mine.stopClip,voice.id) end
                    table.remove(voices,i)
                end
            end
            stopRapid()
        end
        mine.mixHeat(v:sub(1,1)=="1",v:sub(2,2)=="1")
    end)
    local hues={nil,{1,.37,.07},{.22,.47,1},{.64,.22,1},{1,.10,.03},{.16,1,.20},{1,1,1}}
    local sizes={1,.55,.80,1.20}
    vise.events.on("redline.style",function(v)
        if type(v)~="string" or #v~=12 or not v:match("^[0-3][0-6][0-3][0-2][01]+$") then return end
        local function yes(i)return v:sub(i,i)=="1" end
        local show=v:sub(1,1)=="3"
        local mode=({"Street","Quiet","Race","Show"})[tonumber(v:sub(1,1))+1]
        if mode=="Quiet" then mine.pendingJet=nil end
        if mine.MAP~=mode then
            mine.MAP,mine.map,mine.checkAt=mode,mode,0
            mine.engine.afterfire=false
        end
        local battles,alarms=show and yes(8),show and yes(9)
        if REV_BATTLES and not battles then mine.battleReset() end
        if mine.PARKED_ALARMS and not alarms then mine.alarmClear() end
        if battles~=REV_BATTLES or alarms~=mine.PARKED_ALARMS then
            mine.showReset()
            log("Show events battles="..tostring(battles).." alarms="..tostring(alarms))
        end
        REV_BATTLES,mine.PARKED_ALARMS=battles,alarms
        mine.setAudience(yes(5),yes(6),show and yes(6) and yes(7))
        mine.CUSTOM_FLAME_TINT=hues[tonumber(v:sub(2,2))+1]
        mine.PLAYER_FLAME_SIZE=sizes[tonumber(v:sub(3,3))+1]
        if mine.NITROUS~=yes(10) then
            mine.NITROUS=yes(10)
            mine.nosAllowed=false
            mine.checkAt=0
            if mine.flow then mine.flowOff() end
        end
    end)
    vise.events.on("redline.options",function(bits)
        if type(bits)~="string" or #bits~=17 or bits:find("[^01]") then return end
        local function enabled(i) return bits:sub(i,i)=="1" end
        mine.nosSound=enabled(13)
        if not mine.nosSound and mine.nosSent then
            if vise.events and vise.events.emit then pcall(vise.events.emit,"redline.boost","N0") end
            mine.nosSent=nil
        end
        local launch=defaults[1] and enabled(1)
        local pops=enabled(2)
        local flames=defaults[2] and enabled(3)
        local trafficOn=defaults[3] and enabled(4)
        local shifts=enabled(5)
        if launch then mine.mutedLaunchCar,launchQuietUntil=nil,0 end
        if not launch and LAUNCH_POPS then
            local e=mine.engine
            if e.staged>0 or rapidVoice then
                mine.mutedLaunchCar=mine.car
                launchQuietUntil=now+0.42
                e.staged,e.sinceGas,e.tail,e.limiter,e.lastLift=0,9,0,0,now
                table.clear(e.hist)
            end
            if rapidVoice then
                for i=#voices,1,-1 do if voices[i].id==rapidVoice then table.remove(voices,i) end end
                stopRapid()
            end
        end
        if not trafficOn and TRAFFIC then
            table.clear(known) table.clear(tuned) table.clear(fresh)
            table.clear(roamers) table.clear(pending)
            knownCount=0
        end
        if shifts~=AGGRESSIVE_DOWNSHIFTS then
            if not shifts then setMode(false) end
            mine.checkAt,mine.lookAt=0,0
        end
        shiftPops,limiterPops,bigFlames=enabled(15),enabled(16),enabled(17)
        local allow={nos=flames and mine.NITROUS,launch=launch,lift=pops,overrun=pops,traffic=trafficOn,upshift=shiftPops,downshift=shiftPops,limiter=limiterPops}
        for i=#voices,1,-1 do
            local v=voices[i]
            if not allow[v.group] then
                if now<v.stop then pcall(mine.stopClip,v.id) end
                table.remove(voices,i)
            end
        end
        if mine.pendingJet and (not flames or not bigFlames or not allow[mine.pendingJet.group]) then mine.pendingJet=nil end
        for i=#queue,1,-1 do
            if not flames or (queue[i].big and not bigFlames) or not allow[queue[i].group] then table.remove(queue,i) end
        end
        mine.revEnabled,mine.scEnabled=enabled(6),enabled(12)
        if not (pops or launch or limiterPops or mine.revEnabled or mine.scEnabled) then mine.resetAudience() end
        if not flames then watch=nil mine.resetHeat() end
        LAUNCH_POPS,drivingPops,FLAMES,TRAFFIC,AGGRESSIVE_DOWNSHIFTS=launch,pops,flames,trafficOn,shifts
        if mine.appliedOptions~=bits then
            mine.appliedOptions=bits
            log("applied launch="..tostring(LAUNCH_POPS).." lift="..tostring(drivingPops).." limiter="..tostring(limiterPops).." flags="..bits)
        end
    end)
    pcall(vise.events.on,"redline.heat",function(v)
        if v=="H0" or v=="H1" or v=="H2" then
            local rate=if v=="H2" then .50 elseif v=="H1" then .75 else 1
            if mine.warmup~=rate then mine.warmup=rate log(string.format("pipe warm-up %.0f%%",rate*100)) end
        end
    end)
    pcall(vise.events.emit,"redline.request",true)
end
-- Optional Show effect. Each big burst visits at most twelve nearby peds,
-- two per tick. No projectile, scripted fire pool, damage native or AI task.
do
    local pendingHit,previous,lit,nextFire=nil,nil,nil,0
    local function cool()
        local a=lit
        lit=nil
        if a and alive(a.h) and read("ENTITY::GET_ENTITY_MODEL","h->u64",a.h)==a.model
            and read("FIRE::IS_ENTITY_ON_FIRE","h->b",a.h)==true then
            read("FIRE::STOP_ENTITY_FIRE","h,b,b->",a.h,false,false)
        end
    end
    function mine.clearContact()
        pendingHit,previous=nil,nil
        cool()
    end
    local function context(car)
        if not mine.contact or not FLAMES or not bigFlames or mine.map~="Show" or pausedBySuite
           or not mine.localDriver or mine.away or mine.flow or mine.car~=car or not alive(car) then return end
        local me=mine.playerPed()
        local speed=read("ENTITY::GET_ENTITY_SPEED","h->f32",car)
        if not valid(me) or read(SEAT,"h,i32->h",car,-1)~=me or not (speed and speed>=0 and speed<=.85)
           or read("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)~=0
           or read("VISE::_IS_MISSION_ACTIVE","->b")~=false
           or read("MISC::_GET_PAUSE_STATE_FLAGS","->i32")~=0
           or read("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")~=false then return end
        return me
    end
    function mine.contactTip(f)
        local q=f.contact
        if q.closed or lit or now<nextFire then return end
        if not q.tips then
            local me=context(f.car)
            if not me or not vise.memory or not vise.memory.read then return end
            local out=buffer.create(1024)
            if not pcall(native.call,"PED::GET_PED_NEARBY_PEDS","h,buf,i32->",me,out,-1) then return end
            local addr=buffer.readu32(out,0)+4294967296*buffer.readu32(out,4)
            if addr<65536 or addr>=140737488351232 then return end
            local ok,head=pcall(vise.memory.read,addr,40)
            if not ok or typeof(head)~="buffer" or buffer.len(head)<40 or buffer.readu32(head,16)~=16 then return end
            q.n=math.min(12,buffer.readu32(head,8))
            if q.n==0 then return end
            local got,list=pcall(vise.memory.read,addr+40,16*q.n)
            if not got or typeof(list)~="buffer" or buffer.len(list)<16*q.n then return end
            q.car,q.me,q.items,q.i,q.tips,q.at=f.car,me,list,0,{},now
            q.partner=read("PLAYER::_GET_PARTNER_PED","->h")
            pendingHit=q
        end
        local x,y,z
        if f.offset then x,y,z=f.offset[1],f.offset[2],f.offset[3]
        else
            local a,b,c=read("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",f.car,f.bone)
            if a and b and c then x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS","h,v3->v3",f.car,a,b,c) end
        end
        if x and y and z and y<-.65 then table.insert(q.tips,{x,y,z,math.min(1.65,.12*f.scale)}) end
    end
    local function exposed(q,h)
        if h==q.me or h==q.partner or not alive(h) then return end
        local a,b,c=read("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if not(a and b and c)then return end
        local x,y,z=read("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS","h,v3->v3",q.car,a,b,c)
        if not(x and y and z)then return end
        local hit=false
        for _,p in q.tips do
            local back=p[2]-y
            if back>=0 and back<=p[4] and math.abs(x-p[1])<.30+.09*back
                and z-p[3]>-.55 and z-p[3]<1.1 then hit=true break end
        end
        if not hit or read("PED::IS_PED_HUMAN","h->b",h)~=true
            or read("PED::IS_PED_A_PLAYER","h->b",h)~=false or read("PED::_IS_PED_A_COP","h->b",h)~=false
            or read("PED::IS_PED_ON_FOOT","h->b",h)~=true or read("PED::IS_PED_DEAD_OR_DYING","h,b->b",h,true)~=false
            or read("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
            or read("ENTITY::_ENTITY_IS_IN_ANY_SCRIPTED_SCENE","h->b",h)~=false
            or read("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,q.car,false,true)~=true
            or read("FIRE::IS_ENTITY_ON_FIRE","h->b",h)~=false then return end
        local model=read("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if type(model)=="string" then return model end
    end
    function mine.contactTick()
        if lit and (now>=lit.untilAt or not mine.contact or mine.map~="Show" or not FLAMES or not bigFlames) then cool() end
        if previous and (now-previous.at>32 or mine.car~=previous.car or not mine.localDriver or not FLAMES or not bigFlames) then previous=nil end
        local q=pendingHit
        if not q then return end
        if now-q.at>.35 or not mine.localDriver or mine.car~=q.car or not FLAMES or not bigFlames then
            q.closed=true pendingHit,previous=nil,nil return
        end
        q.hits=q.hits or {}
        for _=1,2 do
            if q.i>=q.n then break end
            local h=buffer.readstring(q.items,q.i*16,16)
            q.i+=1
            local model=exposed(q,h)
            if model then
                q.hits[h]=model
                if previous and previous.car==q.car and previous.hits[h]==model and now-previous.at>=1
                    and context(q.car)==q.me and read("PLAYER::_GET_PARTNER_PED","->h")~=h then
                    if pcall(native.call,"FIRE::START_ENTITY_FIRE","h,f32,i32,i32->",h,10,-1,0) then
                        lit={h=h,model=model,untilAt=now+1.65}
                        nextFire=now+35
                        log("Show flame contact: second burst, fire requested")
                    end
                    q.closed=true pendingHit,previous=nil,nil return
                end
            end
        end
        if q.i>=q.n then
            q.closed=true pendingHit=nil
            previous=next(q.hits) and {car=q.car,at=q.at,hits=q.hits} or nil
            if previous then log("Show flame contact: first burst") end
        end
    end
    if vise.events and vise.events.on then
        vise.events.on("redline.contact",function(v)
            mine.contact=v=="1" and mine.map=="Show"
            if not mine.contact then mine.clearContact() end
        end)
    end
    if vise.on_unload then vise.on_unload(function(why) if why~="shutdown" then mine.clearContact() end end) end
end
local function cutAudio(gap)
    mine.clearContact()
    mine.dropOther()
        mine.flowOff()
    mine.showReset()
    if REV_BATTLES then mine.battleReset() end
    if mine.PARKED_ALARMS then mine.alarmClear() end
    mine.heatHitch(math.clamp(gap or 0,0,30))
    mine.resetAudience()
    releaseFirst=releaseFirst or mine.engine.staged>0 or rapidVoice~=nil
    local rapid=rapidVoice
    stopRapid()
    for _,v in voices do
        if v.id~=rapid and now<v.stop then pcall(mine.stopClip,v.id) end
    end
    mine.pendingJet=nil
    table.clear(voices) table.clear(queue) table.clear(pending)
    watch,soundUntil=nil,now
    mine.cameraAt,mine.heardAt=nil,nil
    mine.engine=newEngine(mine.engine.red)
    mine.lookAt,mine.checkAt=0,0
    for _,t in tuned do
        t.v=nil
        t.engine=newEngine(t.engine.red)
    end
end
if vise.events and vise.events.on then
    vise.events.on("redline.pause",function(value)
        if type(value)~="boolean" or value==pausedBySuite then return end
        pausedBySuite=value
        if value then cutAudio() setMode(false) end
    end)
end
-- A map can suspend the script thread between two ticks. Stop only our
-- tracked VISE voices, once. Leave events, state reset and natives to tick.
local heartbeat,stalled,lastWall=nil,false,nil
local clock=vise.time and vise.time.clock
if clock and vise.ui and vise.ui.on_hud then
    pcall(vise.ui.on_hud,function()
        if not heartbeat or stalled or pausedBySuite then return end
        if not (rapidVoice or #voices>0 or #queue>0 or #pending>0 or mine.engine.staged>0 or mine.engine.shiftDue) then return end
        if clock()-heartbeat<.40 then return end
        stalled=true
        for i=#voices,1,-1 do
            local voice=voices[i]
            local ok,removed=pcall(mine.stopClip,voice.id)
            if ok and removed~=false then
                if voice.id==rapidVoice then releaseFirst=true rapidVoice=nil end
                table.remove(voices,i)
            end
        end
        if rapidVoice then releaseFirst=true stopRapid() end
    end)
end
-- Private probe. Emit after gameplay work and outside the timed block.
local peakMs,peakRow,nextTrace=2,nil,0
vise.on_tick(function(dt)
    mine.inTick,mine.pedSample,mine.carSample=false,nil,nil
    clipCost.window=0
    heartbeat=clock and clock()
    local elapsed=heartbeat and lastWall and heartbeat-lastWall or 0
    local interrupted=stalled or elapsed>=.40
    if interrupted then
        stalled=false
        cutAudio(elapsed)
        setMode(false)
    end
    lastWall=heartbeat
    if pausedBySuite then return end
    if type(dt) ~= "number" or dt <= 0 then cutAudio() return end
    if dt > 0.50 then if not interrupted then cutAudio(dt) end return end
    if dt > 0.16 then -- pause, loading or a long hitch: start clean
        mine.showReset() mine.alarmClear() mine.clearContact()
        mine.flowOff()
        if REV_BATTLES then mine.battleReset() end
        if not interrupted then mine.heatHitch(dt) mine.other.heatHitch(dt) end
        mine.resetAudience()
        watch = nil
        mine.engine.hist = {}
        clearShift()
        mine.pendingJet=nil
        table.clear(queue) table.clear(pending)
        return
    end
    now += dt
    mine.inTick=true
    guard(dt)
    local p0=clock and clock()
    if REV_BATTLES or mine.wantsAudience(true) or drivingPops or shiftPops or limiterPops or LAUNCH_POPS or AGGRESSIVE_DOWNSHIFTS or (FLAMES and mine.heatEnabled) or (mine.NITROUS and mine.nosSound) then
        sampleMine(dt)
    elseif mine.car then
        mine.flowOff()
        mine.resetAudience() mine.resetHeat()
        mine.car,mine.stage,mine.engine,mine.checkAt,mine.lookAt=nil,nil,newEngine(6500),0,0
    end
    if REV_BATTLES and mine.battleBeat~=now then mine.battleReset() end
    local p1=clock and clock()
    traffic(dt,clock)
    local p2=clock and clock()
    if mine.PARKED_ALARMS and dt<.090 then mine.showStep() end
    local afterAlarm=clock and clock()
    mine.nearFX(dt)
    local afterNear=clock and clock()
    if mine.pendingJet then mine.retryJet() end
    local afterJet=clock and clock()
    if #queue > 0 then runQueue() end
    local afterQueue=clock and clock()
    if mine.contact then mine.contactTick() end
    if clipCost.when==now and heartbeat then
        clipCost.tick=(clock()-heartbeat)*1000
    end
    mine.inTick,mine.pedSample,mine.carSample=false,nil,nil
    local p3=clock and clock()
    if now >= reportAt then
        if clipCost.tick then
            log(string.format("peak playback %.2f ms in %.2f ms Overrun tick, %s %s",clipCost.play,clipCost.tick,
                tostring(clipCost.group),tostring(clipCost.path)))
            clipCost.tick=nil
        end
        reportAt = now + 120
        report()
    end
    if p3 then
        local finish=clock()
        local ms=(finish-heartbeat)*1000
        if ms>peakMs then
            peakMs=ms
            peakRow=string.format("slow tick %.3f ms %s | guard %.3f player %.3f traffic %.3f effects %.3f report %.3f (playback included %.3f; traffic scan %.3f inspect %.3f sample %.3f)",
                ms,tostring(mine.model),(p0-heartbeat)*1000,(p1-p0)*1000,(p2-p1)*1000,(p3-p2)*1000,(finish-p3)*1000,clipCost.window,clipCost.scan,clipCost.inspect,clipCost.sample)
            peakRow..=string.format(" | alarm %.3f nearFX %.3f jet %.3f queue %.3f contact %.3f",
                (afterAlarm-p2)*1000,(afterNear-afterAlarm)*1000,(afterJet-afterNear)*1000,(afterQueue-afterJet)*1000,(p3-afterQueue)*1000)
        end
        if peakRow and now>=nextTrace then
            log(peakRow)
            peakMs,peakRow,nextTrace=2,nil,now+10
        end
    end
end)
log("2.16-road.12 audience director 7 brake and sight ready | rebuilt blips follow suite setting at all trims, pops require a supported exhaust")
