# Motion & Code — Instagram posting folder

## Posting status

All six clips in this folder (01–06) are posted to Instagram (user confirmed 2026-12-02).
AirDrop-Style Transfer went up on 2026-11-05; exact dates for the others were not recorded.

The profile grid (screenshot shared 2026-12-02) also shows these posted, all recorded by hand
outside this folder: Liquid Submit (MOTION / 017, pinned), Wallet Card Stack (pinned),
Send Rocket (018), Like Explosion (019), Magnetic Button (020), Hold to Confirm (021) and
Elastic Toggle. Add to Cart is MOTION / 022.

`code/05-airdrop-transfer-code.mp4` is a re-render of AirDrop over its source code in Zed
(`recordings/code_backdrop.py`), made as a test of the new code-backdrop format.

**Next up (not yet posted):** `code/07-delete-button-code.mp4` — Delete Button, MOTION / 023
(Flutter, 16 s / two 8-second loops, 1080×1920, 60 fps). Raw capture:
`recordings/2026-12-02/07-delete-button-screen-recording.mp4`, trimmed from 1.3 s.

**After that:** `code/08-morphing-play-code.mp4` — Morphing Play Button, MOTION / 024
(Flutter, 16 s / two 8-second loops, 1080×1920, 60 fps). Raw capture:
`recordings/2026-12-02/08-morphing-play-screen-recording.mp4`, trimmed from 1.2 s.

**Then:** `code/09-jelly-button-code.mp4` — Jelly Button, MOTION / 025
(Flutter, 16 s / two 8-second loops, 1080×1920, 60 fps). Raw capture:
`recordings/2026-12-02/09-jelly-button-screen-recording.mp4`, trimmed from 1.25 s.

**Then:** `code/10-liquid-blob-loader-code.mp4` — Liquid Blob Loader, MOTION / 026
(Flutter, 16 s / two 8-second loops, 1080×1920, 60 fps). Raw capture:
`recordings/2026-12-03/10-liquid-blob-loader-screen-recording.mp4`, trimmed from 1.4 s.

**Then:** `code/11-scramble-text-code.mp4` — Scramble Text, MOTION / 027
(Flutter, 16 s / two 8-second loops, 1080×1920, 60 fps). Raw capture:
`recordings/2026-12-03/11-scramble-text-screen-recording.mp4`, trimmed from 8.8 s
(second loop; the app's clock starts before its first frame is shown).

**Then:** `code/12-year-in-sound-code.mp4` — Year in Sound, MOTION / 028
(Flutter, 15 s / one 15-second loop of six story cards, 1080×1920, 60 fps). A Wrapped-style
year-end recap with fictional artists and songs and no Spotify branding; post while the
trend is live. Raw capture: `recordings/2026-12-03/12-year-in-sound-screen-recording.mp4`,
trimmed from 15.95 s (second loop).

**Then:** `code/13-minimap-gps-code.mp4` — Minimap GPS, MOTION / 029
(Flutter, 12 s / one 12-second loop, 1080×1920, 60 fps). Open-world game HUD riding the
GTA VI hype; original art and names only. Raw capture:
`recordings/2026-12-03/13-minimap-gps-screen-recording.mp4`, trim from 12.73 s.

**Then:** `code/14-neon-coast-code.mp4` — Neon Coast, MOTION / 030
(Flutter, 10 s / one 10-second loop, 1080×1920, 60 fps). Synthwave sunset loading screen,
pairs with Minimap GPS. Raw capture:
`recordings/2026-12-03/14-neon-coast-screen-recording.mp4`, trim from 11.07 s.

**Then:** `code/15-last-light-code.mp4` — Last Light, MOTION / 031
(Web canvas, 16 s, 1080×1920, 60 fps). ASCII-art lighthouse on a moonlit headland, the
beam sweeping once every ~12 s. Source: `web/ascii-coast/index.html`. A web piece, not an
app demo: shown in a plain desktop window over its source in Zed, no phone frame. Frames
were rendered in headless Chromium with the animation clock stepped at 60 fps.

**Then:** `code/16-backrooms-code.mp4` — Level 0, MOTION / 032
(Web canvas, 16 s, 1080×1920, 60 fps). Hazy, grainy ASCII-art creep through Backrooms-style
yellow rooms. A tall figure stands far down the hall; from ~10 s the lights die one by one
toward the camera, and in the last second the overhead light stutters on with the figure
much closer. Ends on black.
Source: `web/backrooms/index.html`. Same format as Last Light: plain desktop window over
its source in Zed.

## Clips for review

| File | Animation | Framework |
| --- | --- | --- |
| `01-add-to-cart-two-loops.mp4` | Add-to-Cart Button | Flutter |
| `02-vinyl-record-player-two-loops.mp4` | Vinyl Record Player | SwiftUI |
| `03-portal-navigation-two-loops.mp4` | Portal Navigation | Flutter |
| `04-rain-to-flower-two-loops.mp4` | Rain-to-Flower | SwiftUI |
| `05-airdrop-transfer-two-loops.mp4` | AirDrop-Style Transfer | Flutter |
| `06-listening-pulse-two-loops.mp4` | Listening Pulse | SwiftUI |

All clips are actual iPhone 17 simulator screen recordings, exported as silent H.264 MP4 at **1080 × 2190, 60 fps**. The first five run for **16 seconds / two 8-second loops**; Listening Pulse runs for **22 seconds / two 11-second loops**. Launch transitions and the top status bar are removed. The original Add-to-Cart clip is retained under `recordings/2026-09-28`; untrimmed native captures for the first five are archived under `recordings/2026-09-28/raw`, and Listening Pulse under `recordings/2026-11-05/`.


## Framed versions

The `framed/` folder contains all five animations with an iPhone-style bezel, side buttons, and a warm neutral backdrop. These use the full simulator recordings, including the status bar and Dynamic Island, composited into the device frame.

- `framed/01-add-to-cart-framed.mp4`
- `framed/02-vinyl-record-player-framed.mp4`
- `framed/03-portal-navigation-framed.mp4`
- `framed/04-rain-to-flower-framed.mp4`
- `framed/05-airdrop-transfer-framed.mp4`
- `framed/06-listening-pulse-framed.mp4`

Format: **1080 × 1920 (9:16), 60 fps, two loops**, silent H.264 MP4. Listening Pulse is 22 seconds; the first five are 16 seconds.

The AirDrop-style transfer was re-recorded from the updated animation on
**2026-10-28**. The current framed and unframed clips are the versions in this
folder; earlier exports are archived under `recordings/2026-10-28/previous/`.
