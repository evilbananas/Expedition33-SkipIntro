-- Each boot screen tells the game it's done by calling its own finish function, and the game then shows the next
-- one. Hide each screen as it's created and call that function, so the game moves straight on.
local SCREENS = {
    WBP_SplashScreen_Epilepsy = "OnMainAnimationFinished",
    WBP_SplashScreens_Logos = "OnPlayAnimationFinished",
    WBP_SplashScreen_SaveWarning = "OnMainAnimationFinished",
}

for name, finish in pairs(SCREENS) do
    NotifyOnNewObject("/Game/UI/Widgets/SplashScreens/" .. name .. "." .. name .. "_C", function(screen)
        screen:SetRenderOpacity(0.0)
        -- The game listens for the screen finishing only after creating it, so finish it on the next frame
        ExecuteInGameThreadAfterFrames(1, function()
            if not screen:IsValid() then return end
            screen[finish](screen)
            print("[SkipIntro] Skipped " .. name .. "\n")
        end)
    end)
end
