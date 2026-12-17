local isMuted = false
local uiVisible = false

-- Wait for config to load if it's not ready yet
Citizen.CreateThread(function()
    while APX == nil do
        Citizen.Wait(100)
    end
end)

-- Global function to check if player is muted (used in exports.lua)
function isPlayerMuted()
    return isMuted
end

Citizen.CreateThread(function()
    -- Wait until player is loaded and config is ready
    while not NetworkIsSessionStarted() or APX == nil do
        Citizen.Wait(500)
    end

    -- Initial state check
    Citizen.Wait(1000)
    SendNUIMessage({
        type = "hideUI"
    })

    -- Per-tick Mute Enforcement
    Citizen.CreateThread(function()
        while true do
            if isMuted and APX.voice == "pma" then
                MumbleSetAudioInputIntent(0)
                SetPlayerTalkingOverride(PlayerId(), false)
                NetworkSetTalkerProximity(-1.0) -- Set proximity to 0 to be sure
            end
            Citizen.Wait(0)
        end
    end)

    while true do
        Citizen.Wait(1000)
        local shouldShow = false
        local heading = ""
        local infoText = ""

        -- Check specific voice connection
        if APX.voice == "pma" then
            -- Check if Mumble (PMA) is connected
            if not MumbleIsConnected() then
                shouldShow = true
                heading = APX.DeactivatedHeading
                infoText = APX.InfoText
            elseif isMuted then
                -- Check if muted (only for PMA)
                shouldShow = true
                heading = APX.MutedHeading
                infoText = APX.MutedInfoText
            end
        elseif APX.voice == "salty" then
            -- SaltyChat connection check
            local saltyConnected = false
            local success, state = pcall(function()
                return exports["saltychat"]:GetPluginState()
            end)

            if success and state == 3 then -- 3 is "In Game" in SaltyChat
                saltyConnected = true
            end

            if not saltyConnected then
                shouldShow = true
                heading = APX.DeactivatedHeading
                infoText = APX.InfoText
            end
        end

        -- Update UI if visibility state changed
        if shouldShow ~= uiVisible then
            uiVisible = shouldShow
            if uiVisible then
                SendNUIMessage({
                    type = "showUI",
                    servername = APX.ServerName,
                    secondheading = APX.SmallHeading,
                    deactivatedtext = heading,
                    smalltext = infoText
                })
            else
                SendNUIMessage({
                    type = "hideUI"
                })
            end
        end
    end
end)

-- Mute Logic for PMA Voice (Separate thread to ensure config is ready)
Citizen.CreateThread(function()
    while APX == nil do Citizen.Wait(100) end
    
    if APX.voice == "pma" then
        local function toggleMute()
            isMuted = not isMuted
            
            -- Set player's talker state directly via FiveM
            MumbleSetAudioInputIntent(isMuted and 0 or GetHashKey('speech'))
            
            -- Ensure player cannot speak even with PTT
            SetPlayerTalkingOverride(PlayerId(), not isMuted)
            
            -- PMA-Voice compatible way to mute/unmute
            pcall(function()
                exports["pma-voice"]:setVoiceMuted(isMuted)
            end)

            -- Force UI update immediately when muting/unmuting
            if isMuted then
                SendNUIMessage({
                    type = "showUI",
                    servername = APX.ServerName,
                    secondheading = APX.SmallHeading,
                    deactivatedtext = APX.MutedHeading,
                    smalltext = APX.MutedInfoText
                })
                uiVisible = true
            else
                -- Restore proximity if unmuted
                NetworkSetTalkerProximity(3.0) -- Default, will be updated by pma-voice anyway
                
                -- Only hide if voice settings and connection are fine
                if MumbleIsConnected() then
                    SendNUIMessage({
                        type = "hideUI"
                    })
                    uiVisible = false
                end
            end
        end

        -- Mute Command
        if APX.MuteCommandEnabled then
            RegisterCommand(APX.MuteCommandName, function()
                toggleMute()
            end, false)

            -- Register Key Mapping for the mute command
            RegisterKeyMapping(APX.MuteCommandName, "Toggle Mute", "keyboard", APX.MuteKey)
        end
    end
end)
