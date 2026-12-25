# Release checks

- `npm run typecheck` passed.
- `npm run bundle` passed.
- `npm run render` passed. It uses Remotion 4.0.484 with Google Chrome and `--muted`.
- MP4 verified with ffprobe as H.264, 1920×1080, 30 fps, 1200 frames, 40 seconds and no audio stream.
- GIF verified as 960×540, 480 frames, 40 seconds and an infinite loop.
- Complete 80-frame half-second contact sheets in `out/qa/film-1.jpg` and `film-2.jpg`.
- Workbench imported/source parity passed on frames 60, 220, 440, 575, 720, 855, 1005 and 1160.
- Bilingual SRT and separate language SRT files are included.
- Full raw screen recordings, system wallpaper and original user preferences are not in the release archive.
