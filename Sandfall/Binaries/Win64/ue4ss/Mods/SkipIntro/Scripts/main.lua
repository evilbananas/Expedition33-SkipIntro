-- Each boot screen tells the game it's done by calling its own finish function, and the game then shows the next
-- one. Hide each screen as it's created and call that function, so the game moves straight on.
local SCREENS = {
    WBP_SplashScreen_Epilepsy = "OnMainAnimationFinished",
    WBP_SplashScreens_Logos = "OnPlayAnimationFinished",
    WBP_SplashScreen_SaveWarning = "OnMainAnimationFinished",
}

-- The loading screen before the main menu waits until the game's shaders are compiled, but gets few chances to start
-- compiling more. With the normal batch size, skipping straight to it takes longer than watching the intro.
local BATCH_SIZE = "r.ShaderPipelineCache.BatchSize"
local BATCH_TIME = "r.ShaderPipelineCache.BatchTime"

local function setShaderBatches(context, size, time)
    local system = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    system:ExecuteConsoleCommand(context, BATCH_SIZE .. " " .. size, nil)
    system:ExecuteConsoleCommand(context, BATCH_TIME .. " " .. time, nil)
    -- The two settings are only read when the batch mode is set. Fast is the mode the game starts in.
    system:ExecuteConsoleCommand(context, "r.ShaderPipelineCache.SetBatchMode Fast", nil)
end

local normalSize, normalTime
local usedBigBatches = false

local function useBigShaderBatches(context)
    if usedBigBatches then return end
    usedBigBatches = true
    local system = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    normalSize = system:GetConsoleVariableIntValue(BATCH_SIZE)
    normalTime = system:GetConsoleVariableFloatValue(BATCH_TIME)
    setShaderBatches(context, 1000, 0)
end

-- As early as possible: waiting for the first boot screen sometimes left shaders for the loading screen. This runs on
-- every level load, but only the first one counts.
RegisterInitGameStatePostHook(function(context) useBigShaderBatches(context:get()) end)

local skipped = {}

local function skip(name, screen)
    if skipped[name] then return end
    skipped[name] = true
    screen:SetRenderOpacity(0.0)
    -- The game listens for the screen finishing only after creating it, so finish it on the next frame
    ExecuteInGameThreadAfterFrames(1, function()
        if not screen:IsValid() then return end
        -- In case the mod loaded too late for the hook above
        useBigShaderBatches(screen)
        screen[SCREENS[name]](screen)
        print("[SkipIntro] Skipped " .. name .. "\n")
    end)
end

for name in pairs(SCREENS) do
    NotifyOnNewObject("/Game/UI/Widgets/SplashScreens/" .. name .. "." .. name .. "_C", function(screen)
        skip(name, screen)
    end)
end

-- Put the normal shader settings back at the title screen. No frame runs until the loading screen is over, so waiting
-- for one keeps the big batches until then.
NotifyOnNewObject("/Game/UI/Widgets/MainMenu/WBP_MM_TitleScreen.WBP_MM_TitleScreen_C", function(title)
    ExecuteInGameThreadAfterFrames(1, function()
        if not normalSize or not title:IsValid() then return end
        setShaderBatches(title, normalSize, normalTime)
        normalSize = nil
    end)
end)

-- If the mod loads late, a screen may already be up, and NotifyOnNewObject only reports new ones. Screens that have
-- ended still exist until the main menu loads, so skip only the newest.
ExecuteInGameThread(function()
    for _, name in ipairs({ "WBP_SplashScreen_SaveWarning", "WBP_SplashScreens_Logos", "WBP_SplashScreen_Epilepsy" }) do
        local screen = FindFirstOf(name .. "_C")
        if screen:IsValid() then
            skip(name, screen)
            return
        end
    end
end)
