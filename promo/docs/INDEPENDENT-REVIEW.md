# Screminder independent final review

Reviewed the current `promo/out/Screminder.mp4` and `Screminder.gif`, contact sheet and extracted frames under `promo/out/qa/`, `promo/docs/PRODUCTION.md`, `promo/docs/NARRATION.md`, `promo/src/timeline.ts`, `promo/src/scenes.tsx`, the isolated SwiftUI capture sources, the selected recipe docs and TSX, Gallery entries, and the video-shotcraft final-review and aesthetic rules.

Current MP4 SHA-256 is `40f0acfd626c8875af3535401128a4fdeadd2f9b687c1fd6b7fb5f6ef41f7bdf`. `promo/out/media-check.json` reports H.264, 1920×1080, 30 fps, 1200 frames, 40 seconds, and no audio stream. The GIF is 960×540, 480 frames, 40 seconds, looping. Workbench parity PNGs for f60, f220, f440, f575, f720, f855, f1005, and f1160 compare byte-for-byte between imported and original frames.

## Product and function

- P1 ✓ Screminder and its full-screen reminder use are clear in the opening, feature sequence, and closing. The product name, macOS context, and developer URL are visible.
- P2 ✓ The eight shots follow the documented feature priorities, with the feature examples receiving most of the runtime.
- P3 ✗ At rendered frames f800 and f850–f875, the Keep awake switch in the recorded native editor is visibly off while the shot says “Prevent idle sleep and screen savers” and “Power requests continue after disconnect.” It appears on by f900. The remote behavior is conditional on Keep awake already being enabled and the same desktop session continuing. The small “Same desktop session” note covers only one condition. Re-record or trim/recompose the shot so the enabled control is visible throughout the related claims, and state the enabled-control condition in the caption or adjacent text.
- P4 ✓ The documented choices—isolated native demo, moving recordings, bilingual captions, no generated audio, and the same-session limitation—are reflected in the sequence and assets.
- F1 ✓ The film gives distinct time to full-screen reminders, editing, backgrounds, phrases, languages, Keep awake/remote behavior, lock-screen options, and the brand CTA.
- F2 ✓ Each shot advances a different feature. The three-step background sequence is one feature demonstration, not three repeated claims.
- F3 ✗ The Keep awake demonstration has a visible-state contradiction during the frames noted under P3. The other reviewed native states and feature labels are understandable.

## Visual direction and recipes

- V1 ✓ Purple/lavender accents, dark ink, rounded UI framing, native system controls, and the selected mountain artwork stay coherent.
- V2 ✓ Opening reveal is a single-subject 90-frame arc. Motion is stable and restrained through the feature sections, then builds for the closing assembly.
- V3 ✓ No unrelated neon or metallic visual direction observed.
- V4 ✓ No repeated card glints or prohibited palette treatment observed.
- S1 ✓ The background shot uses the selected `word-relay-filmstrip` method and the outro uses `outro-group-photo-launch`.
- S2 ✓ Gallery style keys, exact local recipe TSX sources, and production mapping identify the same two variants. The original Gallery MP4s are not present locally, so exact comparison to the published animated media cannot be made.
- S3 ✓ Filmstrip card steps and word relay retain the recipe's switch windows and vertical alignment. The outro retains the staggered four-direction flights, overshoot easing, crane, and delayed wordmark assembly. The filmstrip typography and product colors are deliberately adapted to the documented Screminder brand direction.
- S4 ✓ No known recipe pitfall was observed in the supplied frames.
- S5 ✓ Native UI imagery and cutouts are crisp and placed consistently with the frame grid.
- S6 ✓ Neither selected recipe is marked as preview-missing in the reviewed mapping. Reference evidence is the local demo render, not the unavailable Gallery media.

## Storyboard, data, and sound

- B1 ✓ Timeline shot boundaries add to 1200 frames and match the media check's 40-second output.
- B2 ✓ Captions and scene order match the timeline and production notes. The Keep awake state mismatch is separately recorded under P3/F3.
- B3 ✓ The outro wordmark settles well before the end and holds over one second. The final CTA and credit remain visible during the settled hold.
- B4 ✓ No unexplained removed or added shot was found against the documented storyboard.
- D1 ✓ The recorded demo uses isolated native-app fixture preferences and fictional phrases.
- D2 ✓ No personal, client, internal, or secret data is visible in reviewed frames. The public developer URL and credit are intentional.
- D3 ✓ Existing editor UI is shown with native captures. No handmade editor replica appears.
- D4 ✓ Reviewed native screenshots and assets are loaded, sharp, and legible at 1920×1080.
- D5 ✓ Fictional demo content and the visible lock-screen / remote caveats are documented. Remote disconnect and actual lock behavior remain an isolated-demo representation, not a test of the user's live session.
- A1 △ The output is silent and has no audio stream, consistent with the production notes. No voice recording is included. `NARRATION.md` is a timed script and the on-screen bilingual captions are the delivered narrative.
- A2–A10 △ No BGM or SFX was used, so sync, audibility, licensing, and audio-offset checks do not apply.

## Visual technical quality

- Q1 ✓ Product UI comes from native captures; no handmade recreation of the editor is present.
- Q2 ✓ The sampled frames show sharp native UI text without visible raster pixelation.
- Q3 ✓ No unintended camera shake observed.
- Q4 ✓ No repeated sheen treatment or visible rounded-mask spill observed.
- Q5 ✓ The opening gives the reminder image a single clear visual focus.
- Q6 ✓ Information-dense editor shots are front-facing.
- Q7 △ No object/asset hero close-up requiring the four-part orbit treatment is used.
- Q8 ✓ Closing assembly recalls the app icon, backgrounds, phrase sheet, editor controls, and Keep awake control, and is the visual energy peak.
- Q9 ✓ Outro elements settle into defined positions around the wordmark.
- Q10 △ No document/report-style mock-content shot is used.
- Q11 △ Burned captions appear comfortably legible in the reviewed 480px contact sheet. At f1199, the visible English CTA glyph height is about 48px in the 1920×1080 output, below the 56px short-edge criterion. The Chinese CTA is about 57px. The small credit is about 30px, just under the 32px auxiliary-text criterion. Increase the English CTA and credit slightly if the outro is expected to pass the stated phone-size thresholds.

## Required fix

1. Resolve the Keep awake control / claim mismatch. Show the switch enabled for the relevant claims, and make the same-session plus enabled-control conditions explicit. Re-render both MP4 and GIF and recheck the affected frames.

## Recommended improvement

1. Increase the rendered English outro CTA and credit glyph heights to at least 56px and 32px, respectively, then check the final hold at reduced size.

## Unverified / source-record note

- Original Gallery animated MP4s were unavailable in the local skill tree. Recipe semantics were checked against the exact TSX source and local reference renders, and the eight named workbench frames pass byte-for-byte parity.
- The current media check says the MP4 has no audio stream. The older `promo/out/qa/final-review.md` describes an empty AAC stream, different output hash, and failed parity. Those statements are stale for the current artifact and should not be relied on for this review.
- No audible narration, music, or SFX exists in this edition. The timed narration document is not evidence of a recorded voice track.
