#!/usr/bin/env python3
"""Word-level timings for a voiceover, as a fallback when /media-use transcription isn't available.
Usage: python3 word_timing.py narration.mp3 transcript.json
Needs: pip install faster-whisper numpy, and ffmpeg on PATH.
Audio is decoded with ffmpeg (not PyAV), which avoids PyAV version clashes.
"""
import json, subprocess, sys
import numpy as np
from faster_whisper import WhisperModel

audio, out = sys.argv[1], sys.argv[2]
pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", audio, "-f", "s16le", "-ac", "1", "-ar", "16000", "-"],
                     capture_output=True, check=True).stdout
samples = np.frombuffer(pcm, np.int16).astype(np.float32) / 32768
segments, _ = WhisperModel("base.en", compute_type="int8").transcribe(samples, word_timestamps=True)
words = [{"word": w.word.strip(), "start": round(w.start, 3), "end": round(w.end, 3)}
         for s in segments for w in s.words]
dur = round(len(samples) / 16000, 3)
json.dump({"duration": dur, "words": words}, open(out, "w"), indent=1)
print(f"{len(words)} words, {dur}s -> {out}")
