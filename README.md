# Clair Obscur: Expedition 33 - Skip Intro

A [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) mod for **Clair Obscur: Expedition 33** that skips the epilepsy warning, studio logos and autosave warning at startup, so the game goes straight to the title screen.

> [!NOTE]
> The "press any button" title screen is left in. Skipping it left the controller unresponsive on the main menu.

## Requirements
- Clair Obscur: Expedition 33 (Steam or GOG; only Steam has been tested)

UE4SS v4.0.0 is included in the download, so you don't need to install it separately.

## Installation

Download the latest from [Releases](https://github.com/evilbananas/Expedition33-SkipIntro/releases) and extract it into the top-level game folder, the one containing the `Sandfall` folder.

You should end up with:
```
Sandfall\Binaries\Win64\
├── ue4ss\
│   ├── Mods\SkipIntro\
│   ├── UE4SS.dll
│   ├── UE4SS-settings.ini
│   └── UE4SS_LICENSE.txt
└── dwmapi.dll
```

> [!NOTE]
> If already using UE4SS, extract only the `ue4ss\Mods\SkipIntro` folder into your existing UE4SS `Mods` folder.

## Uninstall
- **Remove the mod:** delete the `Sandfall\Binaries\Win64\ue4ss\Mods\SkipIntro` folder.
- **Remove UE4SS:** delete `dwmapi.dll` and the `ue4ss` folder from `Sandfall\Binaries\Win64\`.

## Credits
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) v4.0.0 by the UE4SS-RE team, included under the MIT License (see `UE4SS_LICENSE.txt`)

## License
[MIT](LICENSE)
