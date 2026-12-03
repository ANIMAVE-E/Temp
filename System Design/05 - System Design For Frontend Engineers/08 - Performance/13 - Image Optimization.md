# Image Optimization

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/image-optimization

Images are usually the heaviest bytes on a page. One careless hero photo can outweigh all the JavaScript. **Image optimization** means sending the right format at the right size and compressed well from a fast place.

![Four levers for images. The right format with a fallback and the right width through srcset. Then good compression and fast delivery from an image CDN](../images/image-optimization/overview.png)

*Each lever cuts bytes on its own and they stack.*

This lesson covers formats and responsive images and compression and delivery. A Kumbakonam store shows the fix and a Node demo works out the bytes per device. **Largest Contentful Paint Optimization** already covered preloading the hero image with fetchpriority.

---

## 1. Understanding Image Optimization

A few terms come up again and again.

- **Intrinsic width:** How many pixels wide the image file really is.
- **Slot width:** How wide the image is drawn on the page in CSS pixels.
- **DPR:** Device pixel ratio. A DPR 2 phone needs twice the pixels for a sharp image.
- **Variant:** One copy of the same photo at a given width and format.
- **Image CDN:** A service that resizes and converts images on request and caches each variant.

> 💡 **Think of It Like This**
> 
> A tailor in your area keeps one big bolt of cloth. Nobody walks home with the whole bolt. Each customer gets a piece cut to their own size.
> 
> A child gets a small piece and a tall man gets a longer one. The cloth is the same and only the cut changes.
> 
> **The bolt is your original photo. Each cut piece is a variant at the right width. Sending the whole bolt to every phone is shipping a 2400 pixel photo to a 360 pixel screen.**

---

## 2. Pick the Right Format

Format alone can halve the bytes. Sizes below are rough guides for photos at similar visual quality.

| Format | Best For | Rough Size vs JPEG | Notes |
|---|---|---|---|
| JPEG | Photos | Baseline | Works everywhere |
| PNG | Screenshots and sharp edges | Often larger for photos | Lossless with transparency |
| WebP | Photos and graphics | About 25 to 35 percent smaller | Supported by all current browsers |
| AVIF | Photos | About 50 percent smaller | Slower to encode and support is newer |
| SVG | Icons and logos | Tiny for simple shapes | Scales to any size as vector |

The `picture` element lets the browser take the first format it understands.

```html
<picture>
  <source type="image/avif" srcset="/img/nataraja-800.avif 800w, /img/nataraja-1200.avif 1200w" sizes="(max-width: 600px) 100vw, 600px">
  <source type="image/webp" srcset="/img/nataraja-800.webp 800w, /img/nataraja-1200.webp 1200w" sizes="(max-width: 600px) 100vw, 600px">
  <img src="/img/nataraja-800.jpg" srcset="/img/nataraja-800.jpg 800w, /img/nataraja-1200.jpg 1200w" sizes="(max-width: 600px) 100vw, 600px" width="600" height="600" alt="Bronze Nataraja idol" decoding="async">
</picture>
```

---

## 3. Send the Right Size

The `srcset` list offers widths and `sizes` tells the browser how wide the slot will be. The browser does the maths.

![The browser reads the slot width from sizes and multiplies it by the device pixel ratio. Then it picks the smallest candidate that fits and downloads only that file](../images/image-optimization/pick.png)

*You list the options and the browser chooses.*

- **Width Descriptors**: Use `800w` and `1200w` with `sizes` for photos that change width with the layout.
- **Density Descriptors**: Use `1x` and `2x` for fixed size images like a 48 pixel avatar.

The classic mistake is one 2400 pixel photo shown in a 360 pixel slot on a phone. The phone downloads over ten times the pixels it can show.

Always keep width and height on the image. **Cumulative Layout Shift Fixes** showed how that stops the page jumping.

---

## 4. Compress and Deliver

Quality settings near 75 for JPEG and WebP look the same as 95 to most eyes at a fraction of the size. Push lower and blocky artifacts show up first in skies and skin. Strip camera metadata such as location and lens details too.

Doing all this by hand for every upload does not scale. An image CDN does it on request from one original.

![The browser asks for an 800 wide photo. The image CDN reads the width and the Accept header and sends a cached variant or resizes the original once and stores it](../images/image-optimization/delivery.png)

*Each variant is made once and then served from cache.*

- The width comes from a URL parameter and the format from the `Accept` header.
- Use hashed file names or versioned URLs with a long `max-age` so repeat visits cost nothing.
- `decoding="async"` lets the browser decode large images off the main rendering path.

> **Golden Rule**
> 
> Never serve user uploads at their original size. Resize them on upload or through an image CDN before any page shows them.

---

## 5. A Real Story: The Bronze Idols That Loaded Slowly

Kumbakonam in Tamil Nadu sits next to Swamimalai and its famous bronze casters. A family store there sells bronze idols and lamps online to buyers across India and abroad.

Founder Aravind Sekar saw phone visitors leave the listing page before the photos appeared. Developer Nithya Raghavan opened the network panel and found every card loading the full studio photo.

> 💡 **Step by Step**
> 
> - Each card loaded a 2400 pixel JPEG of about 810 KB into a 360 pixel slot.
> - She moved uploads behind an image CDN that keeps the original and makes variants.
> - Cards got `srcset` widths of 480 to 1600 with an honest `sizes` value.
> - A `picture` element served AVIF first with WebP and JPEG fallbacks.
> - Lead Karthikeyan Murali found the shop banner was a CSS background image the preload scanner never saw. It became a normal image tag.

![Before the fix each card loaded a 2400 wide JPEG of about 810 KB and twelve cards cost about 9.5 MB. After it each card loaded an 800 wide AVIF of about 58 KB and phone LCP fell from about 5.1 s to about 2.4 s](../images/image-optimization/story.png)

*Same photos with the right cut and format.*

---

## 6. Work Out the Bytes in JavaScript

This demo picks a `srcset` candidate for four devices and compares three setups. Sizes are made up but plausible. It needs Node.js 18 or newer and no packages.

```js
const KB_PER_MS = 0.2;
const RTT = 150;

const WIDTHS = [480, 800, 1200, 1600, 2400];
const SIZES_KB = {
  jpeg: { 480: 52, 800: 118, 1200: 236, 1600: 392, 2400: 810 },
  webp: { 480: 36, 800: 82, 1200: 164, 1600: 270, 2400: 560 },
  avif: { 480: 26, 800: 58, 1200: 116, 1600: 190, 2400: 395 },
};

const DEVICES = [
  { name: "budget phone", slot: 360, dpr: 2, avif: true },
  { name: "office laptop", slot: 600, dpr: 1.25, avif: true },
  { name: "old phone browser", slot: 360, dpr: 2, avif: false },
  { name: "4K desktop", slot: 600, dpr: 2, avif: true },
];

const pick = (need) => WIDTHS.find((w) => w >= need) ?? WIDTHS[WIDTHS.length - 1];
const time = (kb) => Math.round(RTT + kb / KB_PER_MS);
const pad = (v, n) => String(v).padEnd(n);

console.log("Each device needs slot width times DPR in pixels");
console.log(`${pad("device", 19)}${pad("needs", 7)}${pad("single 2400 jpeg", 22)}${pad("srcset jpeg", 22)}srcset avif or fallback`);
for (const d of DEVICES) {
  const need = Math.round(d.slot * d.dpr);
  const w = pick(need);
  const single = SIZES_KB.jpeg[2400];
  const jpeg = SIZES_KB.jpeg[w];
  const format = d.avif ? "avif" : "jpeg";
  const best = SIZES_KB[format][w];
  console.log(
    `${pad(d.name, 19)}${pad(need, 7)}${pad(`${single} KB ${time(single)} ms`, 22)}${pad(`${w}w ${jpeg} KB ${time(jpeg)} ms`, 22)}${w}w ${format} ${best} KB ${time(best)} ms`,
  );
}

const phone = SIZES_KB.avif[pick(720)];
console.log(`\nbudget phone saves ${SIZES_KB.jpeg[2400] - phone} KB per photo, ${Math.round((1 - phone / SIZES_KB.jpeg[2400]) * 100)} percent`);
console.log(`a listing grid of 12 photos drops from ${(SIZES_KB.jpeg[2400] * 12 / 1024).toFixed(1)} MB to ${(phone * 12 / 1024).toFixed(1)} MB`);
console.log("rough model: 1.6 Mbps link and 150 ms per request");
```

Save it as image_bytes.mjs and run `node image_bytes.mjs` in a terminal.

```plaintext
Each device needs slot width times DPR in pixels
device             needs  single 2400 jpeg      srcset jpeg           srcset avif or fallback
budget phone       720    810 KB 4200 ms        800w 118 KB 740 ms    800w avif 58 KB 440 ms
office laptop      750    810 KB 4200 ms        800w 118 KB 740 ms    800w avif 58 KB 440 ms
old phone browser  720    810 KB 4200 ms        800w 118 KB 740 ms    800w jpeg 118 KB 740 ms
4K desktop         1200   810 KB 4200 ms        1200w 236 KB 1330 ms  1200w avif 116 KB 730 ms

budget phone saves 752 KB per photo, 93 percent
a listing grid of 12 photos drops from 9.5 MB to 0.7 MB
rough model: 1.6 Mbps link and 150 ms per request
```

The budget phone needs 720 pixels and gets the 800 wide file. AVIF cuts that photo from 810 KB to 58 KB and the old browser still gets a JPEG at the right width. The 4K desktop needs 1200 pixels and still beats the single big file. It is a rough model and not a browser.

---

## 7. Common Mistakes

These show up in almost every image audit.

- **One huge file for every screen.** Phones pay for pixels they cannot show.
- **A wrong sizes value.** Leaving out `sizes` makes the browser assume the full viewport width and pick too big.
- **Hero images in CSS backgrounds.** The preload scanner cannot see them so they start late.
- **Icon fonts or PNG sprites.** Simple icons are smaller and sharper as inline SVG.
- **Bloated SVG files.** Design tools leave editor metadata inside. Run them through an optimizer.

---

## 8. Interview Questions

These check whether you can reason about bytes per device.

| Question | Short Answer |
|---|---|
| How does the browser pick from srcset? | Slot width from sizes times DPR and then the smallest candidate that fits. |
| When do you use picture? | To offer AVIF or WebP with a JPEG fallback or to change the crop by layout. |
| Width or density descriptors? | Width with sizes for fluid images and density for fixed size ones. |
| Why use an image CDN? | It makes variants from one original and picks the format from Accept. |
| Why avoid CSS background heroes? | The preload scanner misses them so the LCP image starts late. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Images are usually the heaviest bytes so they repay the effort.
- Serve AVIF or WebP through picture with a JPEG fallback.
- Use srcset widths and an honest sizes value so each device gets the right file.
- Compress near quality 75 and strip metadata.
- Let an image CDN make and cache variants with long cache times.

Images below the fold can also wait until the user scrolls near them. The next lesson **Lazy Loading Images and Iframes** shows how.
