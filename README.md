# brand-promo-video

An agent skill that turns a business's website and Instagram into a 15, 30 or 45 second promo video in that business's own branding. It renders locally with [HyperFrames](https://hyperframes.heygen.com/), and can add an optional [ElevenLabs](https://elevenlabs.io/) voiceover.

The agent asks one question card at a time:

1. Website, Instagram, who the video is for, and an optional call to action
2. Extra assets (all optional): a Google Drive folder, a clip that must appear, music, and a reference video with the parts you like
3. Brand check (colours, fonts, logo and proof points it found)
4. Storyline: hook/problem/cost/offer, value proposition, case study, testimonials, walkthrough, founder story, three reasons, offer countdown, or myth vs fact
5. Visual style: kinetic, checklist, premium low-key, editorial, social-native, device showcase, stats-driven, or warm photo-led
6. Length (15 / 30 / 45 s) and format (Instagram reel or 16:9 video)
7. Voice: none, or a choice of three ElevenLabs voices
8. Script and storyboard approval
9. Draft review, then the final render

The video only uses claims, reviews and numbers that appear on the business's own site or Instagram.

## Install

Works with Claude Code, Claude (as an uploaded skill) and Codex.

```bash
# HyperFrames skills (required)
npx skills add heygen-com/hyperframes

# This skill, for Claude Code
git clone https://github.com/bradmuzza/brand-promo-video ~/.claude/skills/brand-promo-video
```

Also needed: Node 18+ and ffmpeg. Optional: `yt-dlp` to pull Instagram reels, `faster-whisper` for word timings, and an ElevenLabs connector or API key.

Copy `config.example.json` to `config.json` to set your output folder, default voice and your own brand. `config.json` is git-ignored.

## Example prompt

> Make a promo video for example.com.au, Instagram @example

## Files

- `SKILL.md`: the workflow
- `references/storylines.md`: story structures and timing
- `references/styles.md`: motion and layout presets
- `references/brand-capture.md`: the website capture snippet and DESIGN.md template
- `scripts/ig_pull.sh`: Instagram download and contact sheet
- `scripts/site_assets.sh`: downloads the logo, fonts, images and videos found on the website
- `scripts/contact.sh`: one contact sheet of every asset
- `scripts/ref_sheet.sh`: cut times and a timestamped sheet for a reference video
- `scripts/word_timing.py`: word timings for the voiceover

## Licence

MIT
