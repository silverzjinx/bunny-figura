-- Morrowbells pre-MIDI music system
-- Original note-based scores and playback logic, split out of script.lua.
local data = {}

data.gravityFallsEvents = {
    {0, 44},
    {2, 41},
    {4, 36},
    {6, 41},
    {8, 44},
    {10, 41},
    {12, 36},
    {14, 41},
    {16, 44},
    {18, 39},
    {20, 36},
    {22, 39},
    {24, 44},
    {26, 39},
    {28, 36},
    {30, 39},
    {32, 43},
    {34, 40},
    {36, 36},
    {38, 40},
    {40, 43},
    {42, 40},
    {44, 36},
    {46, 40},
    {48, 43},
    {50, 40},
    {52, 36},
    {54, 40},
    {56, 43},
    {58, 40},
    {60, 36},
    {62, 40},
    {64, 41},
    {76, 43},
    {80, 44},
    {96, 48},
    {102, 46},
    {108, 48},
    {112, 39},
    {128, 41},
    {140, 43},
    {144, 44},
    {152, 43},
    {160, 46},
    {168, 48},
    {176, 46},
    {184, 44},
    {196, 44},
    {200, 44},
    {204, 44},
    {208, 48},
    {212, 48},
    {216, 46},
    {220, 44},
    {228, 48},
    {232, 48},
    {236, 48},
    {240, 46},
    {244, 48},
    {248, 46},
    {252, 44},
    {260, 44},
    {264, 44},
    {268, 44},
    {272, 48},
    {276, 48},
    {280, 46},
    {284, 44},
    {292, 48},
    {296, 48},
    {300, 48},
    {308, 52},
    {312, 52},
    {316, 52},
    {324, 44},
    {328, 44},
    {332, 44},
    {336, 48},
    {340, 48},
    {344, 46},
    {348, 44},
    {356, 49},
    {360, 49},
    {364, 49},
    {368, 48},
    {376, 51},
    {384, 48},
    {392, 52},
}
data.gravityFallsTempo = 10.75
data.gravityFallsLength = 424
data.gravityFallsClock = 0
data.gravityFallsEventIndex = 1

-- Pop Goes the Weasel: traditional G-major, 6/8 arrangement.
-- Events are measured in eighth-note units from the ABC folk-tune transcription.
data.popGoesEvents = {
    {0, 67},
    {2, 67},
    {3, 69},
    {5, 69},
    {6, 71},
    {7, 74},
    {8, 71},
    {9, 67},
    {12, 67},
    {14, 67},
    {15, 69},
    {17, 72},
    {18, 71},
    {21, 67},
    {24, 67},
    {26, 67},
    {27, 69},
    {29, 69},
    {30, 71},
    {31, 74},
    {32, 71},
    {33, 67},
    {36, 76},
    {39, 69},
    {41, 72},
    {42, 71},
    {45, 67},
    {48, 79},
    {51, 76},
    {53, 79},
    {54, 78},
    {55, 81},
    {56, 78},
    {57, 74},
    {60, 79},
    {62, 79},
    {63, 76},
    {65, 79},
    {66, 78},
    {69, 74},
    {71, 71},
    {72, 72},
    {74, 71},
    {75, 72},
    {77, 74},
    {78, 76},
    {80, 78},
    {81, 79},
    {84, 76},
    {87, 69},
    {89, 72},
    {90, 71},
    {93, 67},
}
data.popGoesTempo = 160
data.popGoesLengthEighths = 96
data.popGoesClock = 0
data.popGoesEventIndex = 1
data.popGoesEighthTicks = 20 * 60 / (data.popGoesTempo * 2)

-- Amazing Digital Circus: pitches follow the user's E-flat letter-note list.
-- Intro/transition/main-section timing is a practical reconstruction because
-- the supplied letter notes do not include note values or rests.
data.digitalCircusEvents = {
    {0, "eb"},
    {12, "g"},
    {24, "bb"},
    {36, "D"},
    {48, "Eb"},
    {60, "D"},
    {72, "bb"},
    {84, "g"},
    {96, "ab"},
    {106, "c"},
    {116, "eb"},
    {126, "G"},
    {136, "Ab"},
    {146, "G"},
    {156, "eb"},
    {166, "c"},
    {176, "bb"},
    {196, "eb"},
    {206, "bb"},
    {216, "g"},
    {226, "g"},
    {236, "f"},
    {246, "eb"},
    {256, "bb"},
    {266, "g"},
    {276, "g"},
    {286, "f"},
    {296, "f#"},
    {306, "g"},
    {316, "C"},
    {326, "ab"},
    {336, "ab"},
    {346, "g"},
    {356, "f"},
    {366, "eb"},
    {376, "d"},
    {386, "eb"},
    {396, "f"},
    {406, "g"},
    {416, "ab"},
    {426, "bb"},
    {436, "C"},
    {446, "D"},
    {456, "Eb"},
    {466, "Bb"},
    {476, "G"},
    {486, "G"},
    {496, "F"},
    {506, "Eb"},
    {516, "Bb"},
    {526, "G"},
    {536, "G"},
    {546, "F"},
    {556, "F#"},
    {566, "G"},
    {576, "Eb"},
    {586, "C"},
    {596, "Bb"},
    {606, "Ab"},
    {616, "G"},
    {626, "F"},
    {636, "Eb"},
    {646, "D"},
    {656, "C"},
    {666, "Bb"},
    {676, "Ab"},
    {686, "G"},
    {696, "F"},
    {706, "Eb"},
}
data.digitalCircusLength = 716
data.digitalCircusTempo = 115
data.digitalCircusClock = 0
data.digitalCircusEventIndex = 1

-- Entry of the Gladiators: melody-only circus march, in a bright bell register.
-- One note slot is three game state.ticks; dots in the transcription are rests.
data.gladiatorsEvents = {
    {0, 72},
    {3, 71},
    {6, 70},
    {9, 71},
    {12, 70},
    {15, 69},
    {18, 68},
    {21, 67},
    {24, 66},
    {30, 67},
    {33, 69},
    {36, 68},
    {39, 67},
    {42, 68},
    {45, 67},
    {48, 66},
    {51, 65},
    {54, 64},
    {57, 63},
    {60, 64},
    {63, 67},
    {66, 65},
    {69, 65},
    {72, 61},
    {81, 62},
    {90, 67},
    {93, 65},
    {96, 65},
    {99, 61},
    {108, 62},
    {117, 71},
    {120, 60},
    {123, 61},
    {126, 62},
    {129, 63},
    {132, 64},
    {135, 65},
    {138, 66},
    {141, 67},
    {144, 68},
    {147, 69},
    {150, 70},
    {153, 71},
    {156, 69},
    {165, 67},
    {174, 72},
    {177, 71},
    {180, 70},
    {183, 71},
    {186, 70},
    {189, 69},
    {192, 68},
    {195, 67},
    {198, 66},
    {204, 67},
    {207, 69},
    {210, 68},
    {213, 67},
    {216, 68},
    {219, 67},
    {222, 66},
    {225, 65},
    {228, 64},
    {231, 63},
    {234, 64},
    {237, 63},
    {246, 63},
    {249, 63},
    {252, 66},
    {255, 67},
    {258, 69},
    {261, 67},
    {264, 66},
    {267, 64},
    {270, 71},
    {273, 71},
    {282, 71},
    {285, 71},
    {288, 71},
    {297, 71},
    {306, 71},
    {309, 71},
    {312, 71},
    {315, 71},
    {318, 71},
    {321, 71},
    {324, 71},
    {327, 72},
    {330, 71},
    {333, 70},
    {336, 71},
    {339, 70},
    {342, 69},
    {345, 68},
    {348, 67},
    {351, 66},
    {357, 67},
    {360, 69},
    {363, 68},
    {366, 67},
    {369, 68},
    {372, 67},
    {375, 66},
    {378, 65},
    {381, 64},
    {384, 63},
    {387, 64},
    {390, 67},
    {393, 65},
    {396, 65},
    {399, 61},
    {408, 62},
    {417, 67},
    {420, 65},
    {423, 65},
    {426, 61},
    {435, 62},
    {444, 71},
    {447, 60},
    {450, 61},
    {453, 62},
    {456, 63},
    {459, 64},
    {462, 65},
    {465, 66},
    {468, 67},
    {471, 68},
    {474, 69},
    {477, 70},
    {480, 71},
    {483, 69},
    {492, 67}
}
data.gladiatorsLength = 501
data.gladiatorsClock = 0
data.gladiatorsEventIndex = 1

-- Lavender Town, from the current avatar score transcription.
data.lavenderTownEvents = {
    {0, 72}, {10, 79}, {20, 83}, {30, 78},
    {40, 72}, {50, 79}, {60, 83}, {70, 78},
    {80, 72}, {90, 79}, {100, 83}, {110, 78},
    {120, 72}, {130, 79}, {140, 83}, {150, 78}
}
data.lavenderTownLength = 160
data.lavenderTownClock = 0
data.lavenderTownEventIndex = 1

-- Low-register, irregular Eldritch Horror motif.
data.eldritchHorrorEvents = {
    {0, 31}, {12, 43}, {23, 32}, {37, 61},
    {52, 34}, {64, 46}, {79, 33}, {93, 59},
    {108, 31}, {121, 44}, {136, 30}, {150, 63},
    {166, 32}, {179, 45}, {194, 29}, {209, 60},
    {225, 30}, {240, 47}, {256, 28}, {272, 62},
    {288, 29}, {304, 43}, {320, 27}, {337, 59},
    {353, 28}, {369, 49}, {386, 26}, {402, 64},
    {418, 27}, {434, 55}, {450, 25}, {468, 63}
}
data.eldritchHorrorLength = 500
data.eldritchHorrorClock = 0
data.eldritchHorrorEventIndex = 1


-- EPIC-inspired note-block arrangements for Morrowbells.
-- These are original bell/harp interpretations, not note-for-note transcriptions.
-- Open Arms: warm A-major color, relaxed ~99 BPM pulse, and a lilting mallet feel.
-- Keep Your Friends Close: F-minor color, 80 BPM pulse,
-- building from a sparse low ostinato into a brighter, denser upper line.
data.epicMusicTracks = {
    openArms = {
        events = {
        {0, 42},
        {0, 54},
        {0, 69},
        {1, 71},
        {2, 57},
        {2, 73},
        {4, 42},
        {4, 61},
        {4, 76},
        {6, 57},
        {6, 73},
        {8, 40},
        {8, 52},
        {8, 71},
        {10, 56},
        {10, 73},
        {12, 40},
        {12, 59},
        {12, 76},
        {14, 56},
        {14, 78},
        {16, 45},
        {16, 57},
        {16, 76},
        {18, 61},
        {18, 73},
        {20, 45},
        {20, 64},
        {20, 71},
        {22, 61},
        {22, 69},
        {24, 38},
        {24, 50},
        {24, 68},
        {26, 54},
        {26, 69},
        {28, 38},
        {28, 57},
        {28, 73},
        {30, 54},
        {30, 71},
        {32, 42},
        {32, 54},
        {32, 69},
        {34, 57},
        {34, 73},
        {36, 42},
        {36, 61},
        {36, 76},
        {38, 57},
        {38, 78},
        {40, 40},
        {40, 52},
        {40, 76},
        {42, 56},
        {42, 73},
        {44, 40},
        {44, 59},
        {44, 71},
        {46, 56},
        {46, 73},
        {48, 47},
        {48, 59},
        {48, 76},
        {50, 63},
        {50, 78},
        {52, 47},
        {52, 66},
        {52, 81},
        {54, 63},
        {54, 78},
        {56, 40},
        {56, 52},
        {56, 76},
        {58, 56},
        {58, 73},
        {60, 40},
        {60, 59},
        {60, 71},
        {62, 56},
        {62, 69},
        {64, 45},
        {64, 57},
        {64, 69},
        {66, 61},
        {66, 71},
        {67, 73},
        {68, 45},
        {68, 64},
        {68, 76},
        {70, 61},
        {70, 81},
        {72, 40},
        {72, 52},
        {72, 78},
        {74, 56},
        {74, 76},
        {76, 40},
        {76, 59},
        {76, 73},
        {78, 56},
        {78, 71},
        {80, 38},
        {80, 50},
        {80, 76},
        {82, 54},
        {82, 73},
        {84, 38},
        {84, 57},
        {84, 71},
        {86, 54},
        {86, 69},
        {88, 45},
        {88, 57},
        {88, 68},
        {90, 61},
        {90, 71},
        {92, 45},
        {92, 64},
        {92, 73},
        {94, 61},
        {94, 76},
        {96, 42},
        {96, 54},
        {96, 73},
        {98, 57},
        {98, 76},
        {100, 42},
        {100, 61},
        {100, 78},
        {102, 57},
        {102, 81},
        {104, 38},
        {104, 50},
        {104, 78},
        {106, 54},
        {106, 76},
        {108, 38},
        {108, 57},
        {108, 73},
        {110, 54},
        {110, 71},
        {112, 45},
        {112, 57},
        {112, 76},
        {114, 61},
        {114, 73},
        {116, 45},
        {116, 64},
        {116, 71},
        {118, 61},
        {118, 69},
        {120, 40},
        {120, 52},
        {120, 68},
        {122, 56},
        {122, 69},
        {124, 40},
        {124, 59},
        {124, 71},
        {126, 56},
        {126, 73}
        },
        ticksPerEighth = 20 * 60 / (99 * 2),
        lengthEighths = 660,
        phraseEighths = 128,
        clock = 0,
        elapsed = 0,
        eventIndex = 1,
        section = 0,
        step = 0,
        lastStep = -1
    },
    keepFriendsClose = {
        events = {
        {0, 44},
        {0, 56},
        {0, 63},
        {2, 60},
        {4, 44},
        {4, 60},
        {4, 63},
        {6, 58},
        {6, 60},
        {8, 49},
        {8, 56},
        {8, 61},
        {10, 58},
        {10, 65},
        {12, 49},
        {12, 60},
        {12, 68},
        {14, 63},
        {14, 65},
        {16, 44},
        {16, 56},
        {16, 68},
        {18, 60},
        {18, 67},
        {20, 44},
        {20, 63},
        {20, 63},
        {22, 60},
        {22, 60},
        {24, 51},
        {24, 58},
        {24, 63},
        {26, 60},
        {26, 67},
        {28, 51},
        {28, 63},
        {28, 70},
        {30, 67},
        {30, 67},
        {32, 41},
        {32, 53},
        {32, 68},
        {33, 70},
        {34, 56},
        {34, 72},
        {36, 41},
        {36, 60},
        {36, 75},
        {38, 56},
        {38, 72},
        {40, 49},
        {40, 61},
        {40, 70},
        {42, 65},
        {42, 68},
        {44, 49},
        {44, 67},
        {44, 68},
        {46, 63},
        {46, 65},
        {48, 44},
        {48, 56},
        {48, 72},
        {50, 60},
        {50, 75},
        {52, 44},
        {52, 63},
        {52, 77},
        {54, 60},
        {54, 75},
        {56, 51},
        {56, 63},
        {56, 72},
        {58, 67},
        {58, 68},
        {60, 51},
        {60, 67},
        {60, 70},
        {62, 63},
        {62, 67},
        {64, 44},
        {64, 56},
        {64, 68},
        {65, 70},
        {66, 60},
        {66, 72},
        {67, 73},
        {68, 44},
        {68, 63},
        {68, 75},
        {69, 77},
        {70, 60},
        {70, 75},
        {71, 72},
        {72, 49},
        {72, 61},
        {72, 70},
        {74, 65},
        {74, 72},
        {75, 73},
        {76, 49},
        {76, 68},
        {76, 75},
        {78, 65},
        {78, 77},
        {80, 48},
        {80, 60},
        {80, 80},
        {82, 63},
        {82, 77},
        {84, 48},
        {84, 67},
        {84, 75},
        {86, 63},
        {86, 73},
        {88, 51},
        {88, 63},
        {88, 72},
        {89, 73},
        {90, 67},
        {90, 75},
        {92, 51},
        {92, 70},
        {92, 77},
        {94, 67},
        {94, 80},
        {96, 41},
        {96, 53},
        {96, 75},
        {98, 56},
        {98, 77},
        {100, 41},
        {100, 60},
        {100, 80},
        {102, 56},
        {102, 77},
        {104, 49},
        {104, 61},
        {104, 75},
        {106, 65},
        {106, 73},
        {108, 49},
        {108, 68},
        {108, 72},
        {110, 65},
        {110, 70},
        {112, 44},
        {112, 56},
        {112, 68},
        {114, 60},
        {114, 72},
        {116, 44},
        {116, 63},
        {116, 75},
        {118, 60},
        {118, 77},
        {120, 51},
        {120, 63},
        {120, 75},
        {122, 67},
        {122, 73},
        {124, 51},
        {124, 70},
        {124, 70},
        {126, 67},
        {126, 68}
        },
        ticksPerEighth = 20 * 60 / (80 * 2),
        lengthEighths = 661,
        phraseEighths = 128,
        clock = 0,
        elapsed = 0,
        eventIndex = 1,
        section = 0,
        step = 0,
        lastStep = -1
    }
}


function data.reset()
    data.gravityFallsClock = 0
    data.gravityFallsEventIndex = 1
    data.popGoesClock = 0
    data.popGoesEventIndex = 1
    data.digitalCircusClock = 0
    data.digitalCircusEventIndex = 1
    data.gladiatorsClock = 0
    data.gladiatorsEventIndex = 1
    data.lavenderTownClock = 0
    data.lavenderTownEventIndex = 1
    data.eldritchHorrorClock = 0
    data.eldritchHorrorEventIndex = 1
    data.epicMusicTracks.openArms.clock = 0
    data.epicMusicTracks.openArms.elapsed = 0
    data.epicMusicTracks.openArms.eventIndex = 1
    data.epicMusicTracks.openArms.section = 0
    data.epicMusicTracks.openArms.step = 0
    data.epicMusicTracks.openArms.lastStep = -1
    data.epicMusicTracks.keepFriendsClose.clock = 0
    data.epicMusicTracks.keepFriendsClose.elapsed = 0
    data.epicMusicTracks.keepFriendsClose.eventIndex = 1
    data.epicMusicTracks.keepFriendsClose.section = 0
    data.epicMusicTracks.keepFriendsClose.step = 0
    data.epicMusicTracks.keepFriendsClose.lastStep = -1
end

function data.tick(state, player, speed, onGround)
    local function clamp(value, minimum, maximum)
        return math.max(minimum, math.min(maximum, value))
    end
-- The EPIC-inspired tracks use separate note-block instruments as voices.
    -- Other tracks retain their original bell/chime sound.
    local function playMusicBell(pitch, noteIndex)
        local soundPos = player:getPos() + vec(0, 1.65, 0)
        if state.musicTrack == 7 then
            -- Open Arms: warm harp foundation, guitar harmony, flute melody,
            -- and bright bell/chime accents that build through later sections.
            sounds:playSound("block.note_block.harp", soundPos, 0.38, pitch, false)
            if pitch < 0.58 then
                sounds:playSound("block.note_block.bass", soundPos, 0.30,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
            elseif pitch < 1.25 then
                sounds:playSound("block.note_block.guitar", soundPos, 0.19, pitch, false)
            else
                sounds:playSound("block.note_block.flute", soundPos, 0.27, pitch, false)
            end
            if noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.17,
                    math.min(pitch * 1.5, 2.0), false)
            elseif noteIndex % 3 == 0 then
                sounds:playSound("block.note_block.bell", soundPos, 0.18, pitch, false)
            end
            if state.epicMusicTracks.openArms.section >= 3
                and pitch > 1.3 and noteIndex % 2 == 0 then
                sounds:playSound("block.note_block.pling", soundPos, 0.11, pitch, false)
            end
        elseif state.musicTrack == 8 then
            -- Keep Your Friends Close: banjo/guitar drive, deep didgeridoo and
            -- bass, with iron-xylophone and cowbell accents for a nautical,
            -- theatrical ensemble texture.
            sounds:playSound("block.note_block.banjo", soundPos, 0.34, pitch, false)
            if pitch < 0.58 then
                sounds:playSound("block.note_block.didgeridoo", soundPos, 0.25,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
                sounds:playSound("block.note_block.bass", soundPos, 0.22,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
            elseif pitch < 1.25 then
                sounds:playSound("block.note_block.guitar", soundPos, 0.18, pitch, false)
            else
                sounds:playSound("block.note_block.iron_xylophone", soundPos, 0.28, pitch, false)
            end
            if noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.cow_bell", soundPos, 0.18, pitch, false)
            elseif noteIndex % 3 == 0 then
                sounds:playSound("block.note_block.bell", soundPos, 0.18, pitch, false)
            end
            if state.epicMusicTracks.keepFriendsClose.section >= 2
                and pitch > 1.25 and noteIndex % 2 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.13,
                    math.min(pitch * 1.5, 2.0), false)
            end
        else
            sounds:playSound("block.note_block.bell", soundPos, 0.48, pitch, false)
            if noteIndex % 8 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.26,
                    math.min(pitch * 2, 2.0), false)
            elseif noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.harp", soundPos, 0.30, pitch * 0.5, false)
            end
        end
    end

    local function bellNotePitch(note)
        local letter = note:sub(1, 1):upper()
        local accidental = note:sub(2)
        -- Pitch is relative to F#4, the note-block pitch at 1.0.
        local semitones = {
            C = -6, ["C#"] = -5, Db = -5, D = -4,
            ["D#"] = -3, Eb = -3, E = -2, F = -1,
            ["F#"] = 0, Gb = 0, G = 1, ["G#"] = 2,
            Ab = 2, A = 3, ["A#"] = 4, Bb = 4, B = 5
        }
        local offset = semitones[letter .. accidental] or semitones[letter] or 0
        -- Lowercase = lower octave; uppercase = higher octave.
        if note:sub(1, 1) == note:sub(1, 1):lower() then
            offset = offset - 12
        end
        return 2 ^ (offset / 12)
    end

    -- The six original tracks remain movement-gated by Ear Bells.
    -- EPIC tracks 7 and 8 start when selected and continue through standing,
    -- walking, sprinting, and jumping until Stop EPIC Music is selected.
    local musicMoving = speed > 0.025 or not onGround or state.gestureType == 10
        or ((state.musicTrack == 7 or state.musicTrack == 8) and state.epicMusicPlaying)
    if (((state.bellSoundsEnabled and state.musicTrack ~= 7 and state.musicTrack ~= 8)
        or state.gestureType == 10 or state.epicMusicPlaying)
        and musicMoving and state.gestureType ~= 5) then
        if state.musicTrack == 2 then
            -- Gravity Falls: exact event positions from the public NBS arrangement.
            data.gravityFallsClock = data.gravityFallsClock + data.gravityFallsTempo / 20
            while data.gravityFallsEventIndex <= #data.gravityFallsEvents do
                local event = data.gravityFallsEvents[data.gravityFallsEventIndex]
                if event[1] > data.gravityFallsClock then break end
                playMusicBell(2 ^ ((event[2] - 45) / 12), data.gravityFallsEventIndex)
                data.gravityFallsEventIndex = data.gravityFallsEventIndex + 1
            end
            if data.gravityFallsClock >= data.gravityFallsLength then
                data.gravityFallsClock = 0
                data.gravityFallsEventIndex = 1
            end

        elseif state.musicTrack == 1 then
            -- Pop Goes the Weasel: eighth-note rhythm in 6/8, approximately 157 BPM.
            data.popGoesClock = data.popGoesClock + 1
            while data.popGoesEventIndex <= #data.popGoesEvents do
                local event = data.popGoesEvents[data.popGoesEventIndex]
                local eventTick = event[1] * data.popGoesEighthTicks
                if eventTick > data.popGoesClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), data.popGoesEventIndex)
                data.popGoesEventIndex = data.popGoesEventIndex + 1
            end
            if data.popGoesClock >= data.popGoesLengthEighths * data.popGoesEighthTicks then
                data.popGoesClock = 0
                data.popGoesEventIndex = 1
            end

        elseif state.musicTrack == 3 then
            -- Amazing Digital Circus: note order from the supplied score.
            -- Timing uses a slower intro and a brighter, quicker main section.
            data.digitalCircusClock = data.digitalCircusClock + 1
            while data.digitalCircusEventIndex <= #data.digitalCircusEvents do
                local event = data.digitalCircusEvents[data.digitalCircusEventIndex]
                -- Event spacing was drafted at 120 BPM; scale it to the
                -- 115 BPM tempo listed for the original theme.
                local eventTick = event[1] * 120 / data.digitalCircusTempo
                if eventTick > data.digitalCircusClock then break end
                playMusicBell(bellNotePitch(event[2]), data.digitalCircusEventIndex)
                data.digitalCircusEventIndex = data.digitalCircusEventIndex + 1
            end
            if data.digitalCircusClock >= data.digitalCircusLength * 120 / data.digitalCircusTempo then
                data.digitalCircusClock = 0
                data.digitalCircusEventIndex = 1
            end

        elseif state.musicTrack == 4 then
            -- Entry of the Gladiators: fast chromatic circus-march melody.
            data.gladiatorsClock = data.gladiatorsClock + 1
            while data.gladiatorsEventIndex <= #data.gladiatorsEvents do
                local event = data.gladiatorsEvents[data.gladiatorsEventIndex]
                if event[1] > data.gladiatorsClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), data.gladiatorsEventIndex)
                data.gladiatorsEventIndex = data.gladiatorsEventIndex + 1
            end
            if data.gladiatorsClock >= data.gladiatorsLength then
                data.gladiatorsClock = 0
                data.gladiatorsEventIndex = 1
            end

        elseif state.musicTrack == 5 then
            data.lavenderTownClock = data.lavenderTownClock + 1
            while data.lavenderTownEventIndex <= #data.lavenderTownEvents do
                local event = data.lavenderTownEvents[data.lavenderTownEventIndex]
                if event[1] > data.lavenderTownClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), data.lavenderTownEventIndex)
                data.lavenderTownEventIndex = data.lavenderTownEventIndex + 1
            end
            if data.lavenderTownClock >= data.lavenderTownLength then
                data.lavenderTownClock = 0
                data.lavenderTownEventIndex = 1
            end

        elseif state.musicTrack == 6 then
            data.eldritchHorrorClock = data.eldritchHorrorClock + 1
            while data.eldritchHorrorEventIndex <= #data.eldritchHorrorEvents do
                local event = data.eldritchHorrorEvents[data.eldritchHorrorEventIndex]
                if event[1] > data.eldritchHorrorClock then break end
                playMusicBell(2 ^ ((event[2] - 45) / 12), data.eldritchHorrorEventIndex)
                data.eldritchHorrorEventIndex = data.eldritchHorrorEventIndex + 1
            end
            if data.eldritchHorrorClock >= data.eldritchHorrorLength then
                data.eldritchHorrorClock = 0
                data.eldritchHorrorEventIndex = 1
            end

        elseif state.musicTrack == 7 then
            state.epicMusicTracks.openArms.clock = state.epicMusicTracks.openArms.clock + 1
            state.epicMusicTracks.openArms.elapsed = state.epicMusicTracks.openArms.elapsed + 1
            if state.epicMusicTracks.openArms.clock
                >= state.epicMusicTracks.openArms.phraseEighths * state.epicMusicTracks.openArms.ticksPerEighth then
                state.epicMusicTracks.openArms.clock = 0
                state.epicMusicTracks.openArms.eventIndex = 1
                state.epicMusicTracks.openArms.section = state.epicMusicTracks.openArms.section + 1
                state.epicMusicTracks.openArms.lastStep = -1
            end
            state.epicMusicTracks.openArms.step =
                math.floor(state.epicMusicTracks.openArms.clock / state.epicMusicTracks.openArms.ticksPerEighth)
            if state.epicMusicTracks.openArms.step > state.epicMusicTracks.openArms.lastStep then
                state.epicMusicTracks.openArms.lastStep = state.epicMusicTracks.openArms.step
                if state.epicMusicTracks.openArms.step % 2 == 0 then
                    sounds:playSound("block.note_block.hat", player:getPos(), 0.085, 1.12, false)
                end
                if state.epicMusicTracks.openArms.step % 8 == 0
                    or state.epicMusicTracks.openArms.step % 8 == 4 then
                    sounds:playSound("block.note_block.basedrum", player:getPos(), 0.22, 0.92, false)
                elseif state.epicMusicTracks.openArms.step % 8 == 2
                    or state.epicMusicTracks.openArms.step % 8 == 6 then
                    sounds:playSound("block.note_block.snare", player:getPos(), 0.11, 1.08, false)
                end
                if state.epicMusicTracks.openArms.section >= 2
                    and state.epicMusicTracks.openArms.step % 16 == 15 then
                    sounds:playSound("block.note_block.chime", player:getPos(), 0.16, 1.45, false)
                end
            end
            while state.epicMusicTracks.openArms.eventIndex <= #state.epicMusicTracks.openArms.events do
                if state.epicMusicTracks.openArms.events[state.epicMusicTracks.openArms.eventIndex][1]
                    * state.epicMusicTracks.openArms.ticksPerEighth > state.epicMusicTracks.openArms.clock then break end
                playMusicBell(
                    2 ^ ((state.epicMusicTracks.openArms.events[state.epicMusicTracks.openArms.eventIndex][2] - 66) / 12),
                    state.epicMusicTracks.openArms.eventIndex
                )
                state.epicMusicTracks.openArms.eventIndex = state.epicMusicTracks.openArms.eventIndex + 1
            end
            if state.epicMusicTracks.openArms.elapsed >= state.epicMusicTracks.openArms.lengthEighths
                * state.epicMusicTracks.openArms.ticksPerEighth then
                state.epicMusicTracks.openArms.clock = 0
                state.epicMusicTracks.openArms.elapsed = 0
                state.epicMusicTracks.openArms.eventIndex = 1
                state.epicMusicTracks.openArms.section = 0
                state.epicMusicTracks.openArms.step = 0
                state.epicMusicTracks.openArms.lastStep = -1
            end

        elseif state.musicTrack == 8 then
            state.epicMusicTracks.keepFriendsClose.clock = state.epicMusicTracks.keepFriendsClose.clock + 1
            state.epicMusicTracks.keepFriendsClose.elapsed = state.epicMusicTracks.keepFriendsClose.elapsed + 1
            if state.epicMusicTracks.keepFriendsClose.clock
                >= state.epicMusicTracks.keepFriendsClose.phraseEighths * state.epicMusicTracks.keepFriendsClose.ticksPerEighth then
                state.epicMusicTracks.keepFriendsClose.clock = 0
                state.epicMusicTracks.keepFriendsClose.eventIndex = 1
                state.epicMusicTracks.keepFriendsClose.section = state.epicMusicTracks.keepFriendsClose.section + 1
                state.epicMusicTracks.keepFriendsClose.lastStep = -1
            end
            state.epicMusicTracks.keepFriendsClose.step =
                math.floor(state.epicMusicTracks.keepFriendsClose.clock / state.epicMusicTracks.keepFriendsClose.ticksPerEighth)
            if state.epicMusicTracks.keepFriendsClose.step > state.epicMusicTracks.keepFriendsClose.lastStep then
                state.epicMusicTracks.keepFriendsClose.lastStep = state.epicMusicTracks.keepFriendsClose.step
                sounds:playSound("block.note_block.hat", player:getPos(), 0.10, 1.18, false)
                if state.epicMusicTracks.keepFriendsClose.step % 8 == 0
                    or state.epicMusicTracks.keepFriendsClose.step % 8 == 4 then
                    sounds:playSound("block.note_block.basedrum", player:getPos(), 0.25, 0.86, false)
                elseif state.epicMusicTracks.keepFriendsClose.step % 8 == 2
                    or state.epicMusicTracks.keepFriendsClose.step % 8 == 6 then
                    sounds:playSound("block.note_block.snare", player:getPos(), 0.16, 1.02, false)
                end
                if state.epicMusicTracks.keepFriendsClose.section >= 1
                    and state.epicMusicTracks.keepFriendsClose.step % 8 == 7 then
                    sounds:playSound("block.note_block.cow_bell", player:getPos(), 0.15, 1.32, false)
                end
            end
            while state.epicMusicTracks.keepFriendsClose.eventIndex <= #state.epicMusicTracks.keepFriendsClose.events do
                if state.epicMusicTracks.keepFriendsClose.events[state.epicMusicTracks.keepFriendsClose.eventIndex][1]
                    * state.epicMusicTracks.keepFriendsClose.ticksPerEighth > state.epicMusicTracks.keepFriendsClose.clock then break end
                playMusicBell(
                    2 ^ ((state.epicMusicTracks.keepFriendsClose.events[state.epicMusicTracks.keepFriendsClose.eventIndex][2] - 66) / 12),
                    state.epicMusicTracks.keepFriendsClose.eventIndex
                )
                state.epicMusicTracks.keepFriendsClose.eventIndex = state.epicMusicTracks.keepFriendsClose.eventIndex + 1
            end
            if state.epicMusicTracks.keepFriendsClose.elapsed >= state.epicMusicTracks.keepFriendsClose.lengthEighths
                * state.epicMusicTracks.keepFriendsClose.ticksPerEighth then
                state.epicMusicTracks.keepFriendsClose.clock = 0
                state.epicMusicTracks.keepFriendsClose.elapsed = 0
                state.epicMusicTracks.keepFriendsClose.eventIndex = 1
                state.epicMusicTracks.keepFriendsClose.section = 0
                state.epicMusicTracks.keepFriendsClose.step = 0
                state.epicMusicTracks.keepFriendsClose.lastStep = -1
            end
        end

        -- Tiny rabbit footfalls: soft wooden taps, less frequent than real footsteps.
        if onGround and speed > 0.10 and state.ticks % 18 == 0 then
            local tapPitch = player:isSprinting() and 1.18 or 1.04
            sounds:playSound("block.wood.step", player:getPos(), 0.42, tapPitch, false)
        end

        -- A gentle rabbit squeak now and then, like the little musician between phrases.
        if state.ticks >= state.rabbitSqueakNext then
            sounds:playSound("entity.rabbit.ambient", player:getPos() + vec(0, 1.1, 0),
                1.0, 0.92 + (state.ticks % 7) * 0.035, false)
            state.rabbitSqueakNext = state.ticks + 260 + (state.ticks % 180)
        end
    end

        return musicMoving
end

return data
