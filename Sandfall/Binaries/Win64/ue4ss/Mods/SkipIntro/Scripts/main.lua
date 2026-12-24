-- Each boot screen tells the game it's done by calling its own finish function, and the game then shows the next
-- one. Hide each screen as it's created and call that function once the game has finished compiling shaders. The
-- main menu can't open before that, and compiling is many times slower once the menu starts loading.
local SCREENS = {
    WBP_SplashScreen_Epilepsy = "OnMainAnimationFinished",
    WBP_SplashScreens_Logos = "OnPlayAnimationFinished",
    WBP_SplashScreen_SaveWarning = "OnMainAnimationFinished",
}

local skipped = {}
local cancelPrevious = function() end

local function skip(name, screen)
    if skipped[name] then return end
    skipped[name] = true
    -- A screen can end by itself before the shaders are done. Finishing it again would show the next one twice.
    cancelPrevious()
    screen:SetRenderOpacity(0.0)
    -- The game listens for the screen finishing only after creating it, so wait for the next frame
    ExecuteInGameThreadAfterFrames(1, function()
        if not screen:IsValid() then return end
        local waiter = StaticFindObject("/Script/SandFall.Default__SF_WaitForPSOCachingAsyncAction")
        local wait = waiter:WaitForPSOCaching(screen, 0.0)
        wait.OnCachingDone:Add(screen, SCREENS[name])
        wait:Activate()
        cancelPrevious = function()
            if wait:IsValid() and screen:IsValid() then wait.OnCachingDone:Remove(screen, SCREENS[name]) end
        end
        print("[SkipIntro] Skipping " .. name .. " once shaders are compiled\n")
    end)
end

for name in pairs(SCREENS) do
    NotifyOnNewObject("/Game/UI/Widgets/SplashScreens/" .. name .. "." .. name .. "_C", function(screen)
        skip(name, screen)
    end)
end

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
