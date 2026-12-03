# Artwall

![The Night-Hag Visiting Lapland Witches, Henry Fuseli, 1796](screenshots/night-hag.jpg)

A KDE Plasma 6 wallpaper that hangs a public-domain painting from the [Metropolitan Museum of Art](https://www.metmuseum.org/) on your desktop and changes it on a schedule. You choose what it looks for: by default, dark and moody European paintings (storms, shipwrecks, moonlight, vanitas, martyrs, nocturnes).

- **Pick by subject:** comma-separated words. One is chosen at random each time. Leave it empty for anything.
- **Pick a collection:** any of the Met's 19 departments (European Paintings, Asian Art, Islamic Art, Drawings and Prints, Photographs, Arms and Armor…) or everything, optionally only the Met's highlights.
- **Change every** 1 to 720 hours. A new painting fades in. It survives restarts and suspend, and each screen gets its own.
- **Show it whole** on a background colour of your choice, or **fill the screen** (cropped).
- **A museum-style caption** with the title, artist and date, in your own accent colour. Can be turned off.
- **Darken** it so icons and text stay readable.
- **Right-click the desktop** for *Next Painting* and *About This Painting* (opens it on metmuseum.org).

| Whole painting | Fill screen |
|---|---|
| ![Moonlight, Strandgade 30, Vilhelm Hammershøi](screenshots/moonlight.jpg) | ![A Shipwreck in a Storm, Jean Pillement](screenshots/crop.jpg) |

No API key, no account, nothing to run in the background: the wallpaper asks the Met's [Collection API](https://metmuseum.github.io/) directly and only uses works the Met marks as public domain.

## Install

Needs Plasma 6.

```sh
git clone https://github.com/sarwar-uddin/plasma-artwall
cd plasma-artwall
kpackagetool6 -t Plasma/Wallpaper -i package     # first install
kpackagetool6 -t Plasma/Wallpaper -u package     # update
systemctl --user restart plasma-plasmashell      # let Plasma see a new wallpaper type
```

Then right-click the desktop → **Configure Desktop and Wallpaper** → Wallpaper type: **Artwall**.

Remove it with `kpackagetool6 -t Plasma/Wallpaper -r com.github.sarwaruddin.artwall`.

## Notes

- Paintings load at full resolution from images.metmuseum.org (usually 1–10 MB each), so the first one takes a moment on a slow connection.
- Some museum scans include the frame edge or a colour calibration strip. That's the photograph, not a bug.
- The images are public domain ([Met Open Access](https://www.metmuseum.org/hubs/open-access)). This project is not affiliated with the Met.

## License

GPL-2.0-or-later
