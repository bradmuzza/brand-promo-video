---
name: brand-promo-video
description: Make a 15, 30 or 45 second branded promo video for a business from its website, Instagram and optional Google Drive assets, rendered locally with HyperFrames. Guides the user one question card at a time through brand check, storyline, visual style, length, format (Instagram reel or normal video) and an optional ElevenLabs voiceover. Use when asked for a promo, ad, reel or brand video for a business or website.
---

# Brand promo video

Turns a business's website and Instagram into a short promo in that business's own branding. Rendering is local and free with HyperFrames. The only paid step is the optional ElevenLabs voiceover.

This skill decides **what** to make (brand, story, style, script). The HyperFrames skills decide **how** to build it. Load `/hyperframes` before writing the composition and follow its render contract.

## Requirements

- HyperFrames skills: `/hyperframes`, `/hyperframes-cli`, `/hyperframes-registry`, `/media-use`.
  Claude Code: `npx skills add heygen-com/hyperframes`. Codex: the HyperFrames plugin.
  If they are missing, tell the user the install command; don't install it yourself.
- Node 18+ and ffmpeg. Optional: `yt-dlp` for Instagram reels, ElevenLabs (connector or `ELEVENLABS_API_KEY`).
- Optional `config.json` beside this file (copy `config.example.json`): output folder, default voice, music folder, the user's own brand.

## Budget rules (read first)

The point of this skill is speed. Target: a draft in under ~20 tool calls and ~10 minutes.

- Write data files and one composition. After the first draft, patch files; never rewrite them whole.
- One website capture call, one Instagram call, one contact sheet across all assets, one reference-video sheet.
- Pipe command output through `| tail -20`. Don't re-read `index.html` or logs in full.
- At most 4 snapshot frames before the draft render, and one look at the draft.
- Generate the voiceover once per approved script. Never repeat an ElevenLabs call that already started.
- Read `references/storylines.md` only at stage 5 and `references/styles.md` only at stage 6.

## Asking the user

Every decision is a card, one stage at a time. Use the host's native question tool: `AskUserQuestion` in Claude, `request_user_input` or the `interactive-workflow` skill in Codex.

- Put the position in the question: "Promo video · Step 5 of 9 · Storyline".
- Always recommend an action: every card's first option is marked "(Recommended)" with a one-line reason drawn from the brand or earlier answers. Never show a card without a recommendation, and say what you recommend when asking in plain text too.
- Up to 4 options, each with a one-line description. Use previews where the tool supports them (palette hex codes, beat list, scene table).
- Multi-select for lists (which proof points or offers to feature).
- Reuse earlier answers; never ask the same thing twice.
- With no question tool, ask in short text with numbered options and accept plain replies.

## Stages

**1. Instagram first, then the website, then inputs.** Before any capture, card or other question:
1. Ask, in plain text, for the business's **Instagram page** (link or @handle). If the user has only given a website, find the Instagram link in its header or footer and ask them to confirm it ("Is this their Instagram: @handle?"), recommending yes. Don't start capture until the Instagram page is confirmed, or the user says the business has none.
2. Then ask for the website link if you don't have it.
3. Then one card (prefill from `config.json` when it's the user's own business):
- Goal: enquiries / bookings / sales / awareness / an offer.
- Call to action (optional): call, book, visit the site, DM a keyword, or none. If none, end on the logo and website.

**2. Assets and audience** (one card). Skim the home page first so you can guess audiences. Ask who the video is for (3 likely audiences from the site, plus Other), and a multi-select of extras, all optional, on top of what the skill scrapes from the website and Instagram:
- **Google Drive folder**: the user pastes a folder link. Use the Google Drive connector (search and download the files) or a locally synced Drive folder. Copy only images and videos into `assets/drive/`.
- **A specific clip that must appear**: a file, Drive link or Instagram post link, plus where it goes (opening / middle / ending / wherever it fits) and which seconds to use if it's long.
- **Music**: mood (upbeat / calm / cinematic / warm acoustic) and the source (a track the user supplies, the configured music folder, or ElevenLabs music). Never pull copyrighted tracks from the web.
- **Reference video**: a file or link to a video they like, then a follow-up card (multi-select) asking which parts to borrow: opening hook / pace and cut rhythm / transitions / text style and placement / colour and mood / ending and CTA / music feel. Accept a note with timestamps ("the text pop at 0:04"). Run `bash scripts/ref_sheet.sh <file-or-url> <project>/ref` and look at the one sheet. Borrow structure and feel only, never its content, logos or footage.

**3. Capture** (no card).
- Capture into `<output>/<business-slug>/`. The HyperFrames project is created later (stage 10), because `init` needs the format.
- Website: run the snippet in `references/brand-capture.md` in a browser in one call. Open pages without printing their whole accessibility snapshot (in the built-in browser, open an empty tab and `goto` the URL), because a full snapshot of a listings site costs tens of thousands of tokens. Save `brand.json`. Then `bash scripts/site_assets.sh <project>/brand.json <project>/assets/site` to download the logo, fonts, large images and any videos it found.
- Instagram: open the profile in the browser, collect the first 10 post and reel links into `<project>/assets/ig/urls.txt` (yt-dlp can no longer read whole profiles), then `bash scripts/ig_pull.sh <handle> <project>/assets/ig`.
- Add any Drive files. Build one `contact.jpg` across all sources (`ig_pull.sh` output plus `bash scripts/contact.sh <project>/assets`), look at it once, and note the best images and clips (file + seconds).
- Write `DESIGN.md` from the template in `references/brand-capture.md`, including the reference-video notes.

**4. Brand check** (card). Preview the palette (hex), fonts, logo, one-line tone and the 3 strongest proof points found. Options: Looks right / Adjust colours / Adjust tone / Use different images.

**5. Storyline** (card, then a steer card). Read `references/storylines.md`. Offer the 4 best fits for this business with their beats as the preview; "Other" covers the rest. Then a multi-select steer card: which proof points and offers to feature, plus an optional note ("lean on 20 years' experience").

**6–7. Style, length and format** (one card, three questions). Read `references/styles.md`. Offer 4 styles that suit the storyline and the brand, each previewing its motion and pace.

Length: 15 / 30 / 45 seconds. Instagram reel (9:16, 1080×1920), web video for YouTube or a website (16:9, 1920×1080), or both. For both, build the reel first, then a separate 16:9 project that reuses the same audio and timeline with a landscape layout (text left, visual right).

**8. Voice** (card). No voice (music and on-screen text) / ElevenLabs voiceover / voiceover plus burned-in captions. For ElevenLabs, list the voices, pick 3 that fit the brand's tone and offer them, with the `config.json` default first. Also accept a cloned voice the user names: search `creative_list_voices` by its name. Music was settled at stage 2; with a voiceover, duck the music under the voice (volume about 0.2). Spell phone numbers for speech in the script sent to TTS ("oh-four-nine-five, triple-oh, one-three-one").

**9. Script and storyboard** (card). Write the script from the storyline's beats for the chosen length (about 2.4 spoken words per second, so 36 / 72 / 108 words). Use only real facts from `brand.json`. Run `slop-stopper:final-review` on the script if it is installed. Show a scene table (time, on screen, voice line, asset), with the must-include clip and the borrowed reference parts marked. Options: Approve / Change script / Change scenes.

**10. Build the draft** (no card).
1. `npx hyperframes init video --resolution <portrait|landscape> --non-interactive --skip-skills --skip-transcribe` inside the capture folder.
   Voiceover and music: one take each on one ElevenLabs flow (`generations_count: 1`; ask for an instrumental). Download to `video/assets/`.
2. Word timings into `transcript.json` with `/media-use`, or `python3 scripts/word_timing.py assets/narration.mp3 transcript.json`.
3. Write `index.html` with `/hyperframes`: apply `DESIGN.md`, the style preset and the reference-video notes, place the must-include clip where asked, mix the music (ducked under any voice), and start each scene on its cue word.
4. `npx hyperframes check` (add `--safe-zone reels` for 9:16). Fix errors only.
5. `npx hyperframes snapshot --at <one time per scene>` and look at its `contact-sheet.jpg` once. Then `npx hyperframes render --quality draft` (about 20 s for 30 s of video).

**11. Review** (card). Send the draft. Options: Approve and render final / Tweak (note) / Change style / Change voice. After 2 revision rounds, ask whether to keep going.

**12. Deliver.** Final render to `renders/<slug>-<reel|landscape>-<len>s.mp4`. Write a caption (hook line, details, CTA) and run it through `slop-stopper:final-review` if installed. Save a short `README.md` in the project with sources. Offer the other format as a quick re-render.

## Rules

- Use the business's real images, footage, words and claims. Never invent stats, reviews, awards, client names or results. If a storyline needs proof that doesn't exist, say so and suggest another storyline.
- Never show another company's logo or UI as if it belonged to this business.
- On-screen text: about 7 words per beat at most. Narration carries the detail.
- Reels: keep all readable text between y≈250 and y≈1240 of 1920 (Instagram's caption area covers the bottom third). `check --safe-zone reels` flags anything outside.
- Logos: never eyeball a logo. Use the SVG file, or rebuild its shapes from the SVG's exact coordinates scaled by one factor. Give logo images fixed width and height with `object-fit: contain`.
- Cards and lists: no fixed heights on boxes that hold text; let them grow, then check they stay clear of headlines and the safe zone.
- Keep exactly one HTML file with `data-composition-id` in the project root; move old versions out of it.
- Footage: every `<video>` is a top-level clip with its own `id`, `data-start` and `data-duration`, never nested inside a timed scene (nested videos show the wrong frames or freeze). Put the scene's text and shading in a separate section above it, and fade both together.
- Captions: show the approved script's words, timed by word position from `transcript.json`. Whisper mishears names ("Lance Noden" for "Lan Snowden"), so never caption from the transcript text. Merge short caption chunks so each stays on screen about 0.5 s plus 0.3 s a word.
- Let GSAP own any property it animates: no CSS `transform` on elements whose scale or position GSAP tweens.
- 30 fps. Brand colours must pass contrast; if they don't, put text on the brand's neutral.
