-- The game starts in a small level that shows the epilepsy warning, the logos and the autosave warning, then opens the
-- main menu. Its game mode has a function for each step, so as soon as the first screen is created, call the last one.
local BOOTSTRAP = "BP_jRPG_GM_Bootstrap_C"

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

local opened = false

local function openMainMenu(screen)
    screen:SetRenderOpacity(0.0)
    if opened then return end
    opened = true
    -- The game is still setting up the screen, so wait for the next frame
    ExecuteInGameThreadAfterFrames(1, function()
        local bootstrap = FindFirstOf(BOOTSTRAP)
        if not bootstrap:IsValid() then return end
        -- In case the mod loaded too late for the hook above
        useBigShaderBatches(bootstrap)
        bootstrap:OnSaveWarningSplashScreenCompleted()
        print("[SkipIntro] Opened the main menu\n")
    end)
end

NotifyOnNewObject("/Game/UI/Widgets/SplashScreens/WBP_SplashScreen_Epilepsy.WBP_SplashScreen_Epilepsy_C", openMainMenu)

-- UE4SS holds back NotifyOnNewObject for a screen created before the first frame until a mod uses ExecuteInGameThread,
-- so this call is needed even when there's nothing to find. It also covers the mod loading late: the first screen still
-- exists while the later ones are showing.
ExecuteInGameThread(function()
    local screen = FindFirstOf("WBP_SplashScreen_Epilepsy_C")
    if screen:IsValid() then openMainMenu(screen) end
end)

-- Put the normal shader settings back at the title screen. No frame runs until the loading screen is over, so waiting
-- for one keeps the big batches until then.
NotifyOnNewObject("/Game/UI/Widgets/MainMenu/WBP_MM_TitleScreen.WBP_MM_TitleScreen_C", function(title)
    ExecuteInGameThreadAfterFrames(1, function()
        if not normalSize or not title:IsValid() then return end
        setShaderBatches(title, normalSize, normalTime)
        normalSize = nil
    end)
end)