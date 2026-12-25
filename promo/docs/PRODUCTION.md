# Screminder promotional film

## Brief and execution decisions

Autonomous original creation was selected and the user authorized proceeding. The audience is Mac users who leave a machine working, step away, or use a remote desktop. The purpose is to explain the product through a short, approachable demonstration and invite viewers to discover its developer.

The deliverables are a 40-second 1920×1080 30 fps MP4 and a full-length GIF, an editable Remotion project, bilingual burned-in English and Simplified Chinese captions, separate subtitle files, and a timed narration script.

Spoken narration was requested. Sound is unavailable in this session. No generated speech, sound effects or music will be substituted. This edition is silent and includes the timed narration script for later recording. GIF is inherently silent.

| Requirement | Execution choice | Evidence |
| --- | --- | --- |
| Full-screen reminders | Open on one real native reminder image, with every-display caption | App.swift and Canvas.swift |
| Text, typeface, size, ink | Native editor plus enlarged native controls | Editor.swift |
| Many backgrounds | Native backgrounds in a stepped filmstrip, mention photo and color options | Reminder.swift and Artwork.swift |
| Custom presets | Real native phrase manager with fictional safe phrases | Phrases.swift and Editor.swift |
| Seven languages | English, Chinese and Japanese native editors plus all seven language names | Localization.swift |
| Continuous reminders | Native Keep awake toggle, explicit idle-power request claim | Session.swift |
| Remote disconnect and lock | Explain continued requests in the same session, optional wallpaper and macOS limitation | Session.swift and README.md |
| Copyright and destination | Outro © Github@leyuwei and github.com/leyuwei | Profile link only, no repository invented |

## Data and claims

All captures use original native SwiftUI/AppKit code in an isolated fixture executable with volatile demo preferences. No screenshots of the live user's reminder are used. No changes to wallpaper, power settings, user files or the main app preferences are permitted during capture. Demo phrases are “Be right back”, “Experiment running”, “Please leave this Mac on”, “Back at 3 PM” and “实验进行中，请勿关机”. These are invented promotional content.

The application cannot draw over the secure lock interface. Optional wallpaper can show behind clock/sign-in controls where macOS uses desktop wallpaper. macOS can dim or turn off a locked display and can override idle-power requests. An actual remote disconnect and physical lock have not been tested. Avoid universal visibility or guaranteed power claims.

## Visual direction

Three directions were considered. A dark technical direction would obscure the native light editor. A highly kinetic launch direction would compete with the reminder. The selected direction uses the app's calm purple-and-lavender surfaces, native mountain artwork, large rounded headings, readable feature demonstrations, and one energetic closing assembly.

Brand tokens are taken from Editor.swift. Accent #5947d9. Ink #18223c. Surface white. Canvas #f7f7fa. Secondary lavender #e9e6fb. Dark section #18223c. Accent for dark sections #b9adff. Artwork retains its original warm/cool palettes. Fonts use SF Pro/system sans and SF Pro Rounded style headings, PingFang SC for Chinese. Headings 100–124px, narration 78px English and 66px Chinese, auxiliary labels 42–48px. Rounded panels 24–32px. Alignment uses an 88px outer grid and 24/32/48px spacing. Native screenshot details are evidence texture, while key messages are restated as large readable text.

Motion is calm and friendly. Main changes take 30–42f with bezier(.4,0,.6,1) or bezier(.25,.46,.45,.94). Camera is stable, no shake. Native UI is front-facing. Opening has one image and a continuous 90f reveal/settle arc. The two borrowed recipes retain their source timing and easing. No repeated animation technique serves as the lead action twice. Closing is the energy peak. No neon, metallic texture, unrelated gold palette or decorative repeated glints.

Three static HTML/CSS styleframes establish opening, customization and outro compositions before Remotion implementation. They use safe native captures for direction validation.

## Shot mapping and references

Gallery names and style keys were validated in gallery/api/library.json on production day.

| Function | Selected method | Adaptation |
| --- | --- | --- |
| Full-screen reminder | Bespoke single-image reveal | Simple image reveal avoids distracting spotlights |
| Customization | PageCam over real native UI and control cutout | Front-facing for legibility |
| Background choice | word-relay-filmstrip, same-name style | Source demo timing, 18f steps, 940×530 cards, 635px pitch, y540 card/text center. Native light/dark/light themes. Rounded brand typography replaces demo serif to retain product identity |
| Saved phrases | Bespoke native sheet close-up | One settled panel, no fake interaction |
| Localization | Bespoke native editor cross-dissolve | Actual English, Chinese and Japanese UI, seven names separately |
| Awake and remote | Bespoke native control close-up | Requests stay active, conditional same desktop session |
| Lock wallpaper | Bespoke native lock-options close-up | Caveat prominent, no fabricated lock-screen demonstration |
| Brand | outro-group-photo-launch, same-name style | Nine native cutouts, cue4+3i, 12f flights, bezier(.34,1.4,.44,1), velocity blur .3 capped22, 1.5% landing, recede42–50, crane4° over40f, wordmark42+1.8i, rule58–70, tag68–80, hold through150 |

Exact recipe sources are references/shots/typography/word-relay-filmstrip.md and references/shots/outro/outro-group-photo-launch.md. Exact implementations are demos/typography/word-relay-filmstrip/WordRelayFilmstrip.tsx and demos/outro/outro-group-photo-launch/OutroGroupPhotoLaunch.tsx within the skill. PageCam.tsx is copied locally. The original Gallery MP4 paths are gallery/media/word-relay-filmstrip.mp4 and gallery/media/outro-group-photo-launch.mp4. If absent locally, render original demos as reference evidence and disclose the distinction.

## Final storyboard and release for production

| # | Frames / seconds | Visual and information | Main action / transition / captions |
| --- | --- | --- | --- |
| 1 | 0–149 / 0–5 | Native Daybreak “Be right back”, small Screminder identity | Single reminder fills the frame through a 90f smooth approach. EN/CN caption explains fullscreen on every connected display. Hard cut |
| 2 | 150–329 / 5–11 | Actual compact English editor, enlarged native size/color controls | Stable PageCam reveals editing controls. Caption explains words, font, size and color. Hard cut |
| 3 | 330–509 / 11–17 | Native Daybreak, Midnight, Glacier reminders | Filmstrip switches16/66/114, 18f step and word relay. One caption for 12 backgrounds plus color/photo. Hard cut |
| 4 | 510–644 / 17–21.5 | Real “My phrases” native sheet with saved fictional examples | Sheet settles in 30f and holds. Caption explains reuse. Hard cut |
| 5 | 645–779 / 21.5–26 | Real localized editors and seven language names | EN→简体中文→日本語 screenshot cross-dissolves. Caption explains immediate language switching. Hard cut |
| 6 | 780–929 / 26–31 | Native Keep awake control, remote/session explanatory labels | Control close-up. Captions explain prevention of idle sleep and continued requests after disconnect within the same session. No simulated guarantee |
| 7 | 930–1049 / 31–35 | Real lock-options panel | Main caveat “macOS controls the lock screen” and native wallpaper option. Caption explains optional wallpaper and macOS power limits. Hard cut |
| 8 | 1050–1199 / 35–40 | Nine native evidence cutouts around icon and Screminder wordmark | Group-photo launch motion as recipe. CTA “Make your next message full screen.” / “让下一条提醒，占满屏幕。” Profile URL and credit. No narration caption on brand hold |

Audio is omitted throughout. No sound is fetched. SFX and BGM tables remain empty. Storyboard is internally checked against the feature list and released for autonomous production.

## Verification plan

Render two settled/moving frames per shot, transitions, a 480px contact sheet and a complete MP4. Check video duration, geometry, framerate, streams and GIF frames. Independent clean-context reviewer receives the complete brief, native sources, final media, frames, mapping, exact recipe files, Gallery records, reference evidence and aesthetic rules. Workbench parity must compare imported and original frames. User settings stay untouched.

## User-directed recording update

The user explicitly requested multiple screen recordings and animations during production. The native demo app is now recorded with manual CUA interactions. The final sequence uses moving footage for text/style editing, phrase creation/reuse, language switching and keep-awake controls, plus animated fullscreen, stepped themes and closing assembly. Recordings are edited for pace. The remaining native stills serve as explanatory details. Window capture isolates the demo from other apps. A failed region capture was excluded from all delivery assets. Live product settings remain isolated.

## Final execution update

The five demonstration scenes use real moving native footage with front-facing framing. PageCam remains available as a helper. The language demonstration records English to Simplified Chinese. Japanese native stills remain supplementary assets. The final awake clip trims the genuine switch interaction and holds its on-state for clarity. A later attempted recording had no visible transition and was excluded. Final MP4 uses an explicit muted export.

Exact recipe implementation renders are supplied under out/qa/reference-filmstrip and reference-outro. They are rendered source evidence, and are not downloaded Gallery videos.
