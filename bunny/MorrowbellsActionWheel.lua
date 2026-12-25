local M = {}

function M.create(sendJesterEmote, pings)
    local emotePage = action_wheel:newPage("Morrowbells Emotes")
    action_wheel:setPage(emotePage)

    local function addEmoteAction(title, item, emote)
        emotePage:newAction()
            :title(title)
            :item(item)
            :onLeftClick(function()
                sendJesterEmote(emote)
            end)
    end

    addEmoteAction("Bow", "minecraft:golden_helmet", "bow")
    addEmoteAction("Juggle", "minecraft:slime_ball", "juggle")
    addEmoteAction("Ball Trick (Toggle)", "minecraft:snowball", "hop")
    addEmoteAction("Tumble", "minecraft:rabbit_foot", "tumble")
    addEmoteAction("Card Trick", "minecraft:gold_nugget", "cards")

    emotePage:newAction()
        :title("Stop Emote")
        :item("minecraft:barrier")
        :onLeftClick(function()
            sendJesterEmote("stop")
        end)

    local modesPage = action_wheel:newPage("Rabbit Modes")

    modesPage:newAction()
        :title("Burrow: Off")
        :toggleTitle("Burrow: On")
        :item("minecraft:dirt")
        :toggleItem("minecraft:rabbit_foot")
        :setOnToggle(pings.setBurrow)

    local sitAction = modesPage:newAction()
        :title("Sit: Off")
        :toggleTitle("Sit: On")
        :item("minecraft:rabbit_foot")
        :toggleItem("minecraft:carrot")
        :setOnToggle(pings.setSit)

    modesPage:newAction()
        :title("Eldritch Form: Off")
        :toggleTitle("Eldritch Form: On")
        :item("minecraft:ender_eye")
        :toggleItem("minecraft:sculk_catalyst")
        :setOnToggle(pings.setEldritch)

    modesPage:newAction()
        :title("Eye Glow: Off")
        :toggleTitle("Eye Glow: On")
        :item("minecraft:redstone_torch")
        :toggleItem("minecraft:glowstone")
        :setOnToggle(pings.setEyeGlow)

    modesPage:newAction()
        :title("Crit Coach: Off")
        :toggleTitle("Crit Coach: On")
        :item("minecraft:amethyst_shard")
        :toggleItem("minecraft:bell")
        :setOnToggle(pings.setCritCoach)

    modesPage:newAction()
        :title("Floating Cards: Off")
        :toggleTitle("Floating Cards: On")
        :item("minecraft:paper")
        :toggleItem("minecraft:map")
        :setOnToggle(pings.setFloatingCards)

    modesPage:newAction()
        :title("Climb Out of the Music Box")
        :item("minecraft:jukebox")
        :onLeftClick(function()
            sendJesterEmote("music_box")
        end)

    modesPage:newAction()
        :title("Back to Emotes")
        :item("minecraft:arrow")
        :onLeftClick(function()
            action_wheel:setPage(emotePage)
        end)

    local settingsPage = action_wheel:newPage("Morrowbells Settings")

    settingsPage:newAction()
        :title("Ear Bells: Off")
        :toggleTitle("Ear Bells: On")
        :item("minecraft:note_block")
        :toggleItem("minecraft:bell")
        :setOnToggle(pings.setBellSounds)

    settingsPage:newAction()
        :title("Idle Paw Taps: On")
        :toggleTitle("Idle Paw Taps: Off")
        :item("minecraft:rabbit_foot")
        :toggleItem("minecraft:barrier")
        :setOnToggle(pings.setIdlePawTaps)

    local function addMusicChoice(title, item, track)
        settingsPage:newAction()
            :title(title)
            :item(item)
            :onLeftClick(function()
                pings.setMusicTrack(track)
            end)
    end

    addMusicChoice("Pop Goes the Weasel", "minecraft:rabbit_foot", 1)
    addMusicChoice("Gravity Falls", "minecraft:spyglass", 2)
    addMusicChoice("Amazing Digital Circus (melody)", "minecraft:firework_rocket", 3)
    addMusicChoice("Entry of the Gladiators", "minecraft:music_disc_13", 4)
    addMusicChoice("Lavender Town", "minecraft:amethyst_shard", 5)
    addMusicChoice("ELDRITCH HORROR", "minecraft:sculk_catalyst", 6)

    settingsPage:newAction()
        :title("Back to Emotes")
        :item("minecraft:arrow")
        :onLeftClick(function()
            action_wheel:setPage(emotePage)
        end)

    emotePage:newAction()
        :title("Rabbit Modes")
        :item("minecraft:rabbit_foot")
        :onLeftClick(function()
            action_wheel:setPage(modesPage)
        end)

    emotePage:newAction()
        :title("Settings / Music")
        :item("minecraft:jukebox")
        :onLeftClick(function()
            action_wheel:setPage(settingsPage)
        end)

    action_wheel:setPage(emotePage)
    return sitAction
end

return M
