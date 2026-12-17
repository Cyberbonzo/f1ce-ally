# Formula One Championship Edition · Ally edition

Formula One Championship Edition on Linux. Vulkan presentation patches, analog pedals, autosave and profile recovery for ROG Ally.

**In progress** · Linux x86-64 · ROG Ally / Bazzite

## Getting started

Use your own game files. Keep originals outside this checkout and use a private directory for the build. Start in a Linux terminal.

~~~sh
git clone https://github.com/Cyberbonzo/f1ce-ally.git
cd f1ce-ally
~~~

## What changes

This patch kit targets the **US PS3 release BCUS98142** and [F1_CE_PS3 at 44a32bf](https://github.com/mauricristiano95-hub/F1_CE_PS3/tree/44a32bfbfe1407e34cb26b686f602a5cd1ffd777). The upstream project performs the PPU translation. The kit applies verified edits to eight runtime files and generates the local Lua frontend.

- Vulkan uses the correct mip count for non-power-of-two images and avoids a redundant copy when presentation dimensions match.
- The profile requests 1920 × 1080, 8× anisotropic filtering, higher car detail distance and staggered reflections. It caps menus and races at 60 FPS and disables LSFG-VK. The filter uses only the current frame.
- RT and LT provide analog acceleration and braking. The audio target and render queue depth are configured in `profile.sh`.
- Automatic loading targets P000. Progress saves use the game's single-player menu transitions. Wait for saving to finish before quitting. Continue resumes supported events from their saved progress, without preserving an arbitrary instant in a race.

## Build

Use Linux x86-64 with Vulkan, Python 3.10+, Bash, Git, util-linux, Clang, CMake and Ninja. Work on a new checkout. The preparation step checks the runtime revision before writing anything.

~~~sh
bash build.sh --prepare
bash source/linux/build.sh --deps
~~~

Review the upstream dependency list for your distribution. Supply the following files in the **local source checkout** before compiling.

| Path under source/ | Contents |
| --- | --- |
| input/EBOOT.elf | Decrypted game executable from your own supported release |
| third_party/SDL3-3.4.18 | SDL3 source |
| third_party/glslang | glslang source |
| third_party/imgui-1.93.0 | Dear ImGui source |
| third_party/exo2 | Exo2-BlackItalic.ttf, Exo2-SemiBoldItalic.ttf, Exo2-Medium.ttf |

Follow the [upstream build notes](https://github.com/mauricristiano95-hub/F1_CE_PS3/blob/44a32bfbfe1407e34cb26b686f602a5cd1ffd777/README.md) for dependencies. Building can take substantial RAM. Reduce JOBS if necessary.

~~~sh
JOBS=4 bash build.sh
python3 test_recovery.py
bash play.sh /path/to/PS3_GAME
~~~

## Saves and rollback

The launcher uses an isolated XDG data root in `private/data/`. To use an existing profile, back it up with the game closed, then copy its `f1ce-recomp` directory under that root. Keep the original until you have checked the imported data. The game must use a filesystem supporting Linux atomic directory exchange. Recovery checks the file sizes and keeps a damaged copy. It cannot detect every form of corruption. Backup history may grow over time.

To roll back, launch the unmodified port with its original profile. The patcher expects a clean source tree on each preparation. Preserve saves and move the old source checkout aside before starting over.

## Verification and limits

The eight patched runtime files and the generated frontend were compared with the source used on the Ally. Synthetic recovery tests exercised absent, truncated and intact profiles. A full new PS3 translation and race were not repeated for this publication. The installed build previously measured about 59.9 displayed FPS over 25 seconds at Indianapolis in dry weather and 23 seconds at Monaco in light rain. These short samples do not establish a minimum frame rate across the game.

## Publishing and support

Keep generated programs, extracted assets, saves, logs and images on your machine. Report the revision, build step, controller model and a short description of the problem. Remove personal paths from error messages.

The public tree is restricted by `publish-manifest.json`. Run `python3 audit.py` in a Git checkout to check the staged files and reachable history. A source change requires review and an updated SHA-256 digest in that manifest. Use UTF-8 and LF. The audit runs without game data.

This is an independent project. Game names identify compatible releases. Upstream software and user-supplied data retain their respective terms.
