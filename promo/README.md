# Screminder promotional video

A 40-second film with five genuine native app recording sequences, animated reminder artwork, a stepped background filmstrip, and an animated closing composition. English and Simplified Chinese captions are burned in. The final MP4 and GIF are in `out/`.

## Audio

This edition is silent. The requested generated narration requires the Sound plugin, which was unavailable. `docs/NARRATION.md` provides timed English and Chinese voiceover scripts. Separate English, Chinese, and bilingual SRT files are in `out/`.

## Reproduce

Use Node.js and Google Chrome on macOS.

```sh
npm ci
npm run typecheck
npm run bundle
npm run render
python3 scripts/export-gif.py
python3 scripts/check-media.py
```

The Python export and checking scripts require Pillow and imageio-ffmpeg. The render command points to the standard macOS Google Chrome installation. Adjust the browser executable for another machine.

## Edit

`src/timeline.ts` defines shots and captions. `src/scenes.tsx` contains the scene components. `src/workbench.ts` exposes headings, subtitle text, colors and sizes to the video-shotcraft workbench. Open it with the skill's `workbench/scripts/open.mjs` command and this project path. The timeline exposes shot and caption tracks. Native recorded UI is footage and its internal controls are edited in the app before recapturing.

The workbench preview includes a one-second editing margin. Export uses the exact 40-second content duration. Browser preview uses VP9 WebM recordings for playback compatibility. Final output is H.264 MP4.

Workbench comparison matched six of eight sampled frames pixel-for-pixel. Two transformed-image scenes have small rasterization differences, affecting 0.355% and 0.878% of pixels above a per-channel tolerance of two. The final MP4 is rendered directly from the original composition. Exact workbench pixel parity remains unverified for these two scenes.

## Product claims

Keep awake requests prevention of idle sleep and screen savers. Requests continue after remote disconnection when the same desktop session remains running. macOS can override requests and turn off a locked display. The app cannot cover the secure lock interface. Optional wallpaper is shown in the native options panel. Physical lock and actual remote disconnection were not tested for this film.

## Assets and recording

Native captures use a separate demo bundle with invented phrases. User app preferences and wallpaper were preserved. `public/recordings` contains only selected isolated demo recordings. Recordings are shortened for pace. The failed foreground-app capture and raw session recordings are excluded from the editable archive.

The two animated recipes are word-relay-filmstrip and outro-group-photo-launch from video-shotcraft. Exact copied implementations and source reference renders are retained for review. Reference assets are separate from the Screminder composition. No Gallery music or recordings were downloaded.

The copyright and call to action use the requested developer profile, https://github.com/leyuwei.
