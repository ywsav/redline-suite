-- Redline Automotive Overhaul 1.0.7 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline suite 1.0.7 only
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
local LAUNCH_POPS = true                      -- hold the handbrake and rev while stopped for rapid pops
local bigFlames=true
local FLAMES = true
local FLAME_SIZE = { 2, 3.5, 7, 10.5, 14 }    -- the rare big flame: stock, stage 1, 2, 3, 4
local FLAME_SHARE = { d = 0.20, m = 0.33, l = 1, r = 0.24 } -- everyday pops only get a small one
local FLAMES_PER = { d = 1, m = 1, l = 2, r = 1 }
local FLAME_COST_LIMIT = 0.12                 -- flames shrink if a big one slows frames by more than 12%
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
    return ENGINE_STAGE[item(car, ENGINE_SLOT) or 0] or 0, exhaust, voice
end

local now = 0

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
local function rearOutlets(car, model, tips)
    if not model or #tips==0 or not buffer then return end
    local lo,hi=buffer.create(32),buffer.create(32)
    if not pcall(native.call, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", model,lo,hi) then return end
    local rear,width,bottom,roof
    for _,stride in {4,8} do
        local a,b=buffer.readf32(lo,stride),buffer.readf32(hi,stride)
        local w=buffer.readf32(hi,0)-buffer.readf32(lo,0)
        local z0,z1=buffer.readf32(lo,2*stride),buffer.readf32(hi,2*stride)
        if a < -.7 and a > -6 and b > .5 and b < 6 and w > .4 and w < 4
            and z1-z0 > .5 and z1-z0 < 5 then
            rear,width,bottom,roof=a,w,z0,z1
            break
        end
    end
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
local function runQueue()
    for k = #queue, 1, -1 do
        local f = queue[k]
        if now >= f.at then
            table.remove(queue, k)
            if now - f.at < 0.2 and alive(f.car) then
                read("GRAPHICS::USE_PARTICLE_FX_ASSET", "u32->", FX_ASSET)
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
                if f.group~="traffic" then
                    if ok then sent+=1 else failed+=1 end
                end
            elseif f.group~="traffic" then skipped+=1 end
        end
    end
end
local function addFlames(car, tips, voice, stage, kind, variant, size, group, offsets)
    if kind=="l" and not bigFlames then kind="m" end
    if not FLAMES or gain <= 0 or #tips == 0 or not assetReady() then return 0 end
    local list = kind == "l" and BANGS[voice][stage + 1][variant] or ONE_BANG
    -- Large bursts keep their existing two slots. Pair the player's smaller
    -- flashes only on confirmed left/right outlets. No extra pop audio.
    local limit = FLAMES_PER[kind] or 0
    local smallPair = limit==1 and group~=nil and group~="traffic" and tips.bilateral==true
    local paired = #tips>=2 and (kind=="l" or smallPair)
    local count = 0
    for i=1,(paired and 2 or math.min(limit,#list)) do
        local bang=list[paired and 1 or i]
        if not bang then break end

        count += 1
        local bone=tips[paired and i or 1]
        table.insert(queue, {
            big = kind=="l", group = group or "traffic", at = now + bang[1], car = car, bone = bone, offset = offsets and offsets[bone],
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
    w.t += dt
    w.n += 1
    if now < w.stop then return end
    watch = nil
    if not baseline or w.n < 5 then return end
    local cost = (w.t / w.n) / baseline - 1
    if cost > FLAME_COST_LIMIT then
        badBursts += 1
        gain *= 0.65
        if badBursts >= 4 then gain = 0 end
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
-- Everything goes through play_at: it opens a clip in under 1 ms. vise.audio.play stalled the game for 11 ms.
local voices, soundUntil = {}, 0
local moveWorks = type(vise.audio.move) == "function"
local function listen()
    local cx, cy, cz = read(CAM_POS, "->v3")
    local _, _, yaw = read(CAM_ROT, "i32->v3", 2)
    if type(cx) ~= "number" or type(cz) ~= "number" or type(yaw) ~= "number" then return nil end
    pcall(vise.audio.listener, cx, cy, cz, yaw)
    return cx, cy, cz
end
local warm, warmed, warmAt = {}, {}, 0
local slowest = 0 -- slowest clip to open, for the log
local function warmUp(banks, stage, voice)
    for _, bank in banks do
        for _, kind in { "s", "d", "m", "l", "r" } do
            local id = voice .. "_" .. bank .. kind .. stage
            if not warmed[id] and not ((kind == "s" or kind == "r") and bank ~= "p") and not (kind == "l" and stage < 2) then
                warmed[id] = true
                for v = 1, bank == "p" and 4 or 2 do table.insert(warm, id .. "_" .. v) end
            end
        end
    end
end
local function warmStep()
    if #warm == 0 or now < warmAt then return end
    warmAt = now + 0.25
    local t = vise.time.clock()
    pcall(vise.audio.play_at, "OverrunAudio/" .. table.remove(warm) .. ".wav", 0, 0, -900, { near = 1, far = 2, volume = 0 })
    slowest = math.max(slowest, (vise.time.clock() - t) * 1000)
end
local function playAt(file, car, kind, stage, x, y, z, near, far, volume, group)
    local ok, id = pcall(vise.audio.play_at, "OverrunAudio/" .. file .. ".wav", x, y, z,
        { near = near, far = far, volume = math.min(4, volume) })
    if not ok or not id then return end
    local stop = now + (kind == "l" and LENGTH[stage + 1] or 0.85) + 0.8
    table.insert(voices, { id = id, car = car, stop = stop, group = group or "traffic" })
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
local function newEngine(redline)
    return { red = redline, heat = 0, tail = 0, age = 9, sinceGas = 9, limiter = 0, nextPop = 0,
        lastShift = -9, lastLift = -9, lastLoud = -9, lastPop = -9, staged = 0, hist = {} }
end
-- Returns what the car should do right now: a kind (s, d, m, l) and why, or nil.
local function engineStep(e, stage, voice, rpm, speed, gas, dt, handbrake, linked)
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
    e.tail = math.max(0, e.tail - dt / OFF_GAS[voice][2])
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
        if not linked or gas > 0.2 or speed < 5 or handbrake or now > due + 0.12 then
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

    -- 0. launch control: handbrake held, stopped, on the gas. Rapid fire until you let go
    if handbrake and onGas and speed < 4 and share >= 0.28 then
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
local mine = { car = nil, stage = nil, checkAt = 0, lookAt = 0, engine = newEngine(6500), last = 0, tipsFor = nil, tips = {} }
local bursts, told = { s = 0, d = 0, m = 0, l = 0, r = 0 }, {}
local rapidVoice -- the launch clip playing now
local why = { lift = 0, upshift = 0, downshift = 0, limiter = 0, overrun = 0, launch = 0 }
local loudLogged = 0
local function myCar()
    local ped = read("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then return nil end
    local car = read("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not valid(car) or read(SEAT, "h,i32->h", car, -1) ~= ped then return nil end
    return car
end
local function stopRapid()
    if rapidVoice then pcall(vise.audio.stop, rapidVoice) end
    rapidVoice = nil
end
-- Player-only trims from the loudest 50 ms in each upgraded exhaust bank.
-- Index is engine stage + 1. Preserve the stock and stage-one dynamics.
local POP_TRIM = {
    a = {1, 1, 1,    0.91, 0.77},
    b = {1, 1, 0.96, 0.86, 0.71},
    c = {1, 1, 0.89, 0.74, 0.63},
}
local function myPop(kind, pairedShift, cause)
    local group = cause or "lift"
    local car, stage = mine.car, mine.stage
    if kind ~= "r" then stopRapid() end
    local x, y, z = read("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
    if type(x) ~= "number" or type(z) ~= "number" or not listen() then return end
    local v = (mine.last + math.random(1, 3) - 1) % 4 + 1 -- never the same clip twice in a row
    mine.last = v
    local inside = read("CAMERA::_IS_IN_FULL_FIRST_PERSON_MODE", "->b")
    local trim = inside == false and 0.89125094 or 1 -- exterior only, -1 dB
    local bank = POP_TRIM[mine.voice]
    local gain = bank and bank[stage + 1] or 1
    if kind == "s" then gain = 0.5 + 0.5 * gain end
    -- A linked double lands on the rev-match. Give that note room.
    if pairedShift and stage >= 2 then gain *= (stage == 4 and 0.48 or 0.63) end
    local id = playAt(mine.voice .. "_p" .. kind .. stage .. "_" .. v, car, kind, stage, x, y, z, 40, 400, YOUR_VOLUME * KIND_VOLUME[kind] * trim * gain, group)
    if kind == "r" then rapidVoice = id end
    bursts[kind] += 1
    if (FLAMES_PER[kind] or 0) == 0 or (kind == "d" and stage < 3) then return end
    if not FLAMES or gain<=0 then return end
    if mine.tipsFor~=car and now>=(mine.retryTips or 0) then
        mine.tips=findTips(car,true)
        mine.offsets,mine.rear=rearOutlets(car,mine.model,mine.tips)
        -- One delayed recheck on a later pop if the part was still streaming.
        if #mine.tips>0 and (mine.tips.bilateral or mine.checkedTips) then
            mine.tipsFor=car
        else
            mine.checkedTips=true
            mine.retryTips=now+1
        end
        local corrected=0
        if mine.offsets then for _ in mine.offsets do corrected+=1 end end
        log(string.format("FX model %s exhaust %08X: %d anchors, %d rear corrections, rear %.2f, left/right %s",
            tostring(mine.model),mine.exhaust or 0,#mine.tips,corrected,mine.rear or 0,
            mine.tips.bilateral and "paired" or "unconfirmed"))
    end
    local flames = addFlames(car, mine.tips, mine.voice, stage, kind, v, 1, group, mine.offsets)
    if kind == "l" and flames > 0 and not watch then
        loudLogged += 1
        watch = { t = 0, n = 0, stop = now + LENGTH[stage + 1], flames = flames, quiet = loudLogged > 5 }
    end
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
    if now >= mine.lookAt then
        mine.lookAt = now + 0.5
        local car = native.available() and myCar() or nil
        if car ~= mine.car then
            launchQuietUntil,mine.mutedLaunchCar=0,nil
            stopRapid()
            mine.exhaust=nil
            mine.car, mine.engine, mine.checkAt = car, newEngine(6500), 0
            local model = car and read("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
            mine.model = type(model) == "string" and string.upper(model) or nil
            mine.stage = nil
        end
    end
    local car = mine.car
    if not car or not alive(car) then
        stopRapid()
        mine.engine.staged = 0
        if shiftEnabled then setMode(false) end
        mine.checkAt = 0
        return
    end
    if now >= mine.checkAt then -- follow the same half-second parts cadence as Spool
        mine.checkAt = now + 0.5
        local stage, exhaust, voice = stageOf(car, mine.model)
        if mine.exhaust~=exhaust or mine.tipsFor and mine.tipsFor~=car then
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
        -- Stage zero with a qualifying exhaust is eligible. Engine level alone never is.
        setMode(AGGRESSIVE_DOWNSHIFTS and stage ~= nil)
        local key = tostring(exhaust)
        if not stage and not told[key] then
            told[key] = true
            log(string.format("no pops or aggressive downshifts: exhaust item %s is not eligible",
                type(exhaust) == "number" and string.format("%08X", exhaust) or "(stock)"))
        end
        if stage and changed then
            warmUp({ "p" }, stage, voice)
            if FLAMES then assetReady() end
        end
    end
    if not mine.stage then clearShift() return end
    local linked = shiftEnabled and activeModel ~= nil and activeModel == mine.model
    if mine.engine.shiftDue and (myCar() ~= car
        or bit32.band(read("MISC::_GET_PAUSE_STATE_FLAGS", "->i32") or 0, 3) ~= 0) then
        clearShift()
        return
    end
    local rpm = read(RPM, "h->f32", car)
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", car)
    if type(rpm) ~= "number" or type(speed) ~= "number" or rpm < 300 then
        mine.engine.staged = 0
        stopRapid()
        return
    end
    local gas = vise.input.is_down("W") and 1 or (vise.input.pad_axis("RT") or 0)
    local handbrake = (not LAUNCH_POPS or gas >= 0.5) and speed < 4 and read("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, HANDBRAKE) == true
    if releaseFirst then
        if handbrake then return end
        releaseFirst=false
        mine.engine.lastLift=now
        return
    end
    -- Holding the controls through ignition must not bank launch time.
    -- Check an active launch on release too, so engine shutdown cannot fire the exit bang.
    if (handbrake or mine.engine.staged > 0 or rapidVoice) and
        read("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", car) ~= true then
        mine.engine.staged = 0
        stopRapid()
        clearShift()
        return
    end
    -- Muting launch also bypasses limiter pops while staged. Clear the
    -- pedal history so releasing either control cannot cause a delayed shot.
    -- The handbrake can be released a frame (or seconds) before the pedal.
    -- Keep the same parked pull quiet, then re-arm normal driving and free revs.
    if not LAUNCH_POPS then
        if handbrake then
            if mine.mutedLaunchCar~=car and gas>=0.5 then
                log("launch muted: handbrake + throttle")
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
        local e=mine.engine
        e.staged,e.sinceGas,e.limiter,e.tail,e.lastLift=0,9,0,0,now
        table.clear(e.hist)
        clearShift()
        stopRapid()
        return
    end
    local kind, cause = engineStep(mine.engine, mine.stage, mine.voice, rpm, speed, gas, dt, handbrake, linked)
    if kind == "stop" or (cause=="launch" and not LAUNCH_POPS) then
        stopRapid()
    elseif kind and (cause=="launch" or
        (drivingPops and (cause=="lift" or cause=="overrun")) or
        (shiftPops and (cause=="upshift" or cause=="downshift")) or
        (limiterPops and cause=="limiter")) then
        why[cause] += 1
        myPop(kind, linked and cause == "downshift", cause)
    end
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

local function carsNear(ped)
    buffer.fill(out, 0, 0)
    local ok = pcall(native.call, "PED::GET_PED_NEARBY_VEHICLES", "h,buf->", ped, out)
    if not ok then return end
    local at = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 4294967296
    if at < 65536 then return end
    -- checked read: nil instead of a fault. The list holds 32 cars, so one read covers it.
    local list = vise.memory.read(at, 0x28 + 32 * 16)
    if not list or buffer.readu32(list, 0x10) ~= 0x10 then return end
    local count = math.min(buffer.readu32(list, 0x08), 32)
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
local function inspect(car, cx, cy, cz)
    if not alive(car) then return end
    checked += 1
    local driver = read(SEAT, "h,i32->h", car, -1)
    if valid(driver) then
        local d = distance(car, cx, cy, cz)
        if d and d > 35 and d < TRAFFIC_RANGE * 0.7 then
            table.insert(roamers, { ped = driver, at = now })
            if #roamers > 12 then table.remove(roamers, 1) end
        end
    end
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
    warmUp({ "n", "m", "f" }, stage, voice)
    if #tuned >= 8 then table.remove(tuned, 1) end
    table.insert(tuned, { car = car, stage = stage, voice = voice, engine = newEngine(5200), gas = 0, last = 0 })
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
    local ped = read("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then return end
    local own = read("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if valid(own) then
        for k = #tuned, 1, -1 do if tuned[k].car == own then table.remove(tuned, k) end end
        if not known[own] then known[own] = true knownCount += 1 end
        ownCar = own
    elseif ownCar then
        known[ownCar] = nil -- you left it: anyone who drives it off counts as traffic
        ownCar = nil
    end
    carsNear(ped)
end
local pending = {} -- far bangs arrive late, like real sound
local function popTraffic(t, kind, d, x, y, z)
    lastPlay = now
    heard += 1
    local v = t.last % 2 + 1
    t.last = v
    local bank = d < 45 and "n" or d < 130 and "m" or "f"
    table.insert(pending, {
        at = now + d / 343, car = t.car, x = x, y = y, z = z, kind = kind, stage = t.stage,
        file = t.voice .. "_" .. bank .. kind .. t.stage .. "_" .. v,
        volume = 10 ^ ((TRAFFIC_LEVEL - TRAFFIC_FADE * math.log(math.max(d, 15) / 15, 2)) / 20) * KIND_VOLUME[kind],
    })
    if d < 70 and (kind == "m" or kind == "l") then
        t.tips = t.tips or findTips(t.car)
        addFlames(t.car, t.tips, t.voice, t.stage, kind, v, 0.7)
    end
end
local function playPending()
    for k = #pending, 1, -1 do
        local p = pending[k]
        if now >= p.at then
            table.remove(pending, k)
            playAt(p.file, p.car, p.kind, p.stage, p.x, p.y, p.z, TRAFFIC_RANGE + 100, TRAFFIC_RANGE + 200, p.volume)
        end
    end
end
local topRevs = 0
local function sampleTuned(t, cx, cy, cz, dt)
    if not alive(t.car) then return false end
    local rpm = read(RPM, "h->f32", t.car)
    local speed = read("ENTITY::GET_ENTITY_SPEED", "h->f32", t.car)
    if type(rpm) ~= "number" or type(speed) ~= "number" then return false end
    -- a driver's pedal cannot be read, so it is judged from what the car is doing
    if t.v and rpm >= 300 then
        local pull = (speed - t.v) / dt
        t.pull = (t.pull or 0) * 0.6 + pull * 0.4
        if t.pull > 0.5 then t.gas = 1 elseif t.pull < -0.3 then t.gas = 0 end
        if speed > 2 then topRevs = math.max(topRevs, rpm) end
        local kind = engineStep(t.engine, t.stage, t.voice, rpm, speed, t.gas, dt)
        if kind == "s" then kind = "d" end -- single ticks would be lost in the street noise
        if kind and now - lastPlay > 0.25 then
            local d, x, y, z = distance(t.car, cx, cy, cz)
            if d and d <= TRAFFIC_RANGE then popTraffic(t, kind, d, x, y, z) end
        end
    end
    t.v = speed
    if now >= (t.checkAt or 0) then
        t.checkAt = now + 5
        local d = distance(t.car, cx, cy, cz)
        if not d or d > TRAFFIC_RANGE + 80 then known[t.car] = nil return false end
    end
    return true
end
local function traffic(dt)
    local listening = now < soundUntil or #pending > 0
    local busy = #fresh > 0 or listening or #voices > 0 or (TRAFFIC and now >= scanAt) or #tuned > 0
    if not busy or not native.available() then return end
    if TRAFFIC and now >= scanAt then scanAt = now + 0.9 scan() end
    local cx, cy, cz
    if listening then cx, cy, cz = listen() else cx, cy, cz = read(CAM_POS, "->v3") end
    if type(cx) ~= "number" or type(cz) ~= "number" then return end
    if #pending > 0 then playPending() end
    if #fresh > 0 then inspect(table.remove(fresh), cx, cy, cz) end -- one car per frame at most
    for k = #tuned, 1, -1 do
        if not sampleTuned(tuned[k], cx, cy, cz, dt) then table.remove(tuned, k) end
    end
    if now >= sampleAt then
        sampleAt = now + 0.2
        for k = #voices, 1, -1 do
            local v = voices[k]
            if now >= v.stop then
                table.remove(voices, k)
            elseif moveWorks and alive(v.car) then
                local d, x, y, z = distance(v.car, cx, cy, cz)
                if d and not pcall(vise.audio.move, v.id, x, y, z) then moveWorks = false end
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
        for _, s in snap.scripts do
            if type(s) == "table" and string.find(tostring(s.name), "Overrun", 1, true) then
                mean, worst = tonumber(s.avg_ms) or -1, tonumber(s.max_ms) or -1
            end
        end
    end
    log(string.format("cost %.3f ms average, %.2f ms worst | yours: %d big triggers, %d bursts, %d doubles, %d singles, %d launch runs (lift %d, upshift %d, downshift %d, limiter %d, overrun %d; redline %d) | traffic: %d cars checked, %d with their top exhaust, %d street cars, %d pops, top revs %d | slowest clip %.1f ms | player FX calls %d, stale %d, errors %d",
        mean, worst, bursts.l, bursts.m, bursts.d, bursts.s, bursts.r, why.lift, why.upshift, why.downshift, why.limiter, why.overrun,
        mine.engine.red // 1, checked, found, street, heard, topRevs // 1, slowest, sent, skipped, failed))
end
if vise.events and vise.events.on and vise.events.emit then
    vise.events.on("redline.options",function(bits)
        if type(bits)~="string" or #bits~=17 or bits:find("[^01]") then return end
        local function enabled(i) return bits:sub(i,i)=="1" end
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
        local allow={launch=launch,lift=pops,overrun=pops,traffic=trafficOn,upshift=shiftPops,downshift=shiftPops,limiter=limiterPops}
        for i=#voices,1,-1 do
            local v=voices[i]
            if not allow[v.group] then
                if now<v.stop then pcall(vise.audio.stop,v.id) end
                table.remove(voices,i)
            end
        end
        for i=#queue,1,-1 do
            if not flames or (queue[i].big and not bigFlames) or not allow[queue[i].group] then table.remove(queue,i) end
        end
        if not flames then watch=nil end
        if not (pops or shiftPops or limiterPops or launch or trafficOn) then table.clear(warm) end
        LAUNCH_POPS,drivingPops,FLAMES,TRAFFIC,AGGRESSIVE_DOWNSHIFTS=launch,pops,flames,trafficOn,shifts
        if mine.appliedOptions~=bits then
            mine.appliedOptions=bits
            log("applied launch="..tostring(LAUNCH_POPS).." lift="..tostring(drivingPops).." limiter="..tostring(limiterPops).." flags="..bits)
        end
    end)
    pcall(vise.events.emit,"redline.request",true)
end
local function cutAudio()
    releaseFirst=releaseFirst or mine.engine.staged>0 or rapidVoice~=nil
    local rapid=rapidVoice
    stopRapid()
    for _,v in voices do
        if v.id~=rapid and now<v.stop then pcall(vise.audio.stop,v.id) end
    end
    table.clear(voices) table.clear(queue) table.clear(pending)
    watch,soundUntil=nil,now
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
            local ok,removed=pcall(vise.audio.stop,voice.id)
            if ok and removed~=false then
                if voice.id==rapidVoice then releaseFirst=true rapidVoice=nil end
                table.remove(voices,i)
            end
        end
        if rapidVoice then releaseFirst=true stopRapid() end
    end)
end
vise.on_tick(function(dt)
    heartbeat=clock and clock()
    if stalled or (heartbeat and lastWall and heartbeat-lastWall>=.40) then
        stalled=false
        cutAudio()
        setMode(false)
    end
    lastWall=heartbeat
    if pausedBySuite then return end
    if type(dt) ~= "number" or dt <= 0 then cutAudio() return end
    if dt > 0.50 then cutAudio() return end
    if dt > 0.16 then -- pause, loading or a long hitch: start clean
        watch = nil
        mine.engine.hist = {}
        clearShift()
        table.clear(queue) table.clear(pending)
        return
    end
    now += dt
    guard(dt)
    if drivingPops or shiftPops or limiterPops or LAUNCH_POPS or AGGRESSIVE_DOWNSHIFTS then
        sampleMine(dt)
    elseif mine.car then
        mine.car,mine.stage,mine.engine,mine.checkAt,mine.lookAt=nil,nil,newEngine(6500),0,0
    end
    traffic(dt)
    if drivingPops or shiftPops or limiterPops or LAUNCH_POPS or TRAFFIC then warmStep() end
    if #queue > 0 then runQueue() end
    if now >= reportAt then
        reportAt = now + 120
        report()
    end
end)
log("2.7-suite.9 ready | model and shop exhaust required for aggressive downshifts, anti-lag and pops")
