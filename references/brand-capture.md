# Brand capture

## Website (one browser call)

Open the home page in whatever browser automation the host has (built-in browser, Chrome extension or Playwright) and evaluate this snippet. Save the result as `brand.json`, then add `tone`, `offers` and `proof` from the page text (one more read of the About or Services page at most).

```js
(() => {
  const cs = e => e ? getComputedStyle(e) : null;
  const cv = document.createElement('canvas').getContext('2d');
  const hex = c => { if (!c || c === 'none' || c.startsWith('rgba(0, 0, 0, 0)')) return null; cv.fillStyle = '#000'; cv.fillStyle = c; cv.fillRect(0,0,1,1); const d = cv.getImageData(0,0,1,1).data; return '#' + [d[0],d[1],d[2]].map(x => x.toString(16).padStart(2,'0')).join(''); };
  const top = (arr, n = 5) => { const m = {}; arr.filter(Boolean).forEach(k => m[k] = (m[k] || 0) + 1); return Object.entries(m).sort((a,b) => b[1]-a[1]).slice(0,n).map(x => x[0]); };
  const all = [...document.querySelectorAll('body *')].slice(0, 4000);
  const btns = all.filter(e => /^(A|BUTTON)$/.test(e.tagName) && hex(cs(e).backgroundColor) && e.innerText.trim().length > 2 && e.getBoundingClientRect().height < 90);
  const h = document.querySelector('h1,h2');
  const logo = document.querySelector('header img, [class*=logo] img, img[alt*=logo i], a[href="/"] img');
  return {
    url: location.href, title: document.title,
    description: document.querySelector('meta[name=description]')?.content,
    ogImage: document.querySelector('meta[property="og:image"]')?.content,
    logo: logo?.currentSrc || logo?.src || null,
    colours: { page: hex(cs(document.body).backgroundColor), text: hex(cs(document.body).color),
      buttons: top(btns.map(e => hex(cs(e).backgroundColor))), accents: top(all.map(e => hex(cs(e).color)), 6),
      backgrounds: top(all.filter(e => e.getBoundingClientRect().width > 600).map(e => hex(cs(e).backgroundColor)), 5) },
    fonts: { heading: h && cs(h).fontFamily, headingWeight: h && cs(h).fontWeight, body: cs(document.body).fontFamily,
      files: [...document.styleSheets].flatMap(s => { try { return [...s.cssRules]; } catch { return []; } })
        .filter(r => r.constructor.name === 'CSSFontFaceRule').map(r => r.cssText.match(/url\(["']?([^"')]+)/)?.[1]).filter(Boolean).slice(0, 6) },
    radius: top(btns.map(e => cs(e).borderTopLeftRadius), 2),
    headline: h?.innerText.trim(),
    videos: [...document.querySelectorAll('video, video source')].map(v => v.currentSrc || v.src).filter(x => x && !x.startsWith('blob:')).slice(0, 5),
    images: [...document.images].filter(i => i.naturalWidth >= 600).slice(0, 15).map(i => ({ src: i.currentSrc || i.src, alt: i.alt, w: i.naturalWidth, h: i.naturalHeight })),
    text: document.body.innerText.replace(/\s+/g, ' ').slice(0, 4000)
  };
})()
```

Add to `brand.json`:

```json
{
  "tone": "one line, e.g. warm, local, plain-spoken",
  "offers": ["..."],
  "proof": [{ "claim": "5.0 from 311 Google reviews", "source": "https://..." }],
  "people": [{ "name": "...", "role": "...", "photo": "..." }]
}
```

Only record proof that is actually written on the site or Instagram, with its source.

## Instagram

`scripts/ig_pull.sh <handle> <dir> [count]` downloads recent posts and reels with yt-dlp and builds one `contact.jpg`. If Instagram blocks it, run it with `IG_COOKIES_BROWSER=chrome` to use the user's signed-in browser, or ask the user for 4–6 screenshots of the grid.

From the contact sheet note: photo style (bright, moody, product, people), recurring colours, and the best 3–5 clip moments as `file @ start–end s`.

## DESIGN.md template

```markdown
# <Business> promo
Colours: background <hex>, text <hex>, primary <hex>, accent <hex>. Fonts: <heading> <weight> / <body> (files in assets/).
Logo: assets/logo.<ext>, shown in the opening or closing beat only.
Style preset: <style name> (see styles.md): <pace>, <motion>.
Format: <1080x1920 reel | 1920x1080>, <len> s, 30 fps. Reels: content between y=270 and y=1530.
Imagery: <real photos / IG clips listed>. Photo style: <note>.
Tone: <tone line>. CTA: <cta>.
Rules: real claims only (see brand.json proof). Max ~7 words on screen per beat. No other companies' logos.
```
