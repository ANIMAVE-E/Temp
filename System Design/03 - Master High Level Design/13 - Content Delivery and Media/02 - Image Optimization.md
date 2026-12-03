# Image Optimization

*Master High Level Design › Content Delivery and Media*

Source: https://algorithmxlr8.io/hld/image-optimization

A property listing website in Dehradun lets owners post homes for rent. Each listing has about 20 photos taken on a phone. The site saves the photos exactly as uploaded and shows them in a grid of small cards using CSS to shrink them.

Every photo is about 3 MB and 4000 pixels wide. A listing page downloads 60 MB of images to show cards that are 400 pixels wide. On a typical 4G phone the first photo takes about five seconds to appear and most visitors leave before the page finishes.

The photos looked great. They were just fifty times bigger than anything the screen could show.

![A seller uploads a 3 MB phone photo which is kept in a private bucket and an image CDN resizes and converts it so a phone receives a 60 KB AVIF at 800 px wide](../images/image-optimization/overview.png)

*Keep one original and serve each device a small optimised copy*

This topic explains **image optimization**. You will learn the four levers that shrink images and how modern formats compare and how responsive images and image CDNs deliver the right file to each device. You will also learn how loading strategy affects what users feel.

---

## 1. What Is Image Optimization?

Image optimization means delivering the smallest image file that still looks right on the user's screen. The same photo should arrive as a tiny file on a phone and a larger file on a big monitor. Nobody should download pixels they will never see.

> 💡 **Think of a Photo Studio**
> 
> A family gets one professional photo shoot. The studio keeps the original high resolution file safely.
> 
> For a passport form the studio prints a small photo. For the living room wall it prints a large poster. For a WhatsApp profile it sends a small compressed copy. Nobody prints a wall poster to stick on a passport form.
> 
> **Image optimization is that studio. Keep one master original and hand out a copy sized for each use.**

---

## 2. Why Images Matter So Much

According to the HTTP Archive images make up the largest share of bytes on a typical web page. On most pages the largest thing users see first is also an image.

- **Speed:** Largest Contentful Paint measures when the main content appears. A heavy hero image directly delays it.
- **Data cost:** many users pay for mobile data by the gigabyte. A 60 MB page is a real expense.
- **Bandwidth bills:** every extra megabyte is paid for again on every page view.
- **Search ranking:** Google uses Core Web Vitals as a ranking signal and images drive two of them.

Images are also the easiest big win. Changing how images are served often cuts page weight by more than half without touching any feature.

---

## 3. The Four Levers

Every image optimization technique pulls one of four levers.

| Lever | Question It Answers | Typical Saving |
|---|---|---|
| Dimensions | How many pixels does the screen actually need? | Often 80% to 95% for oversized photos |
| Format | Which file format stores these pixels most efficiently? | 25% to 50% versus JPEG |
| Quality | How much detail can be dropped before anyone notices? | 30% to 60% versus maximum quality |
| Delivery | When and from where should the file load? | Faster first view and fewer wasted downloads |

Dimensions usually matter most. A photo twice as wide as needed has four times the pixels. Fix size first and then tune format and quality.

---

## 4. Image Formats

Each format has a job. Choosing the right one is the second biggest lever after size.

| Format | Best For | Notes |
|---|---|---|
| JPEG | Photos when nothing newer is supported | Universal support and lossy only |
| PNG | Screenshots and graphics that need sharp edges or transparency | Lossless and large for photos |
| WebP | Photos and graphics on the modern web | Lossy WebP is about 25% to 34% smaller than JPEG in Google's tests |
| AVIF | Photos where every byte counts | Often around half the size of JPEG at similar quality but slower to encode |
| SVG | Logos and icons and simple illustrations | Vector so it stays sharp at any size and is often tiny |
| GIF | Almost nothing today | Replace animations with MP4 or WebM video which is often many times smaller |

WebP works in every modern browser. AVIF works in Chrome and Firefox and in Safari from version 16. A common setup serves AVIF when the browser supports it and falls back to WebP and then JPEG.

Never use a photo format for an icon or an icon format for a photo. A logo saved as JPEG gets blurry edges. A photo saved as PNG can be five times larger than the same photo as JPEG.

---

## 5. Resizing and Responsive Images

Screens differ in width and in pixel density. A phone with a 2x display needs 800 real pixels to fill a card that is 400 CSS pixels wide. A laptop showing the same card at 600 CSS pixels needs 600 or 1200 depending on its screen.

### 5.1 Generate a Few Sizes

Instead of one huge file keep a small set of widths. Four or five sizes usually cover every device well.

![One 4000 by 3000 master photo becomes variants at 400 and 800 and 1200 and 1600 px wide from about 25 KB to 200 KB](../images/image-optimization/variants.png)

*A few sizes cover every screen*

### 5.2 Let the Browser Choose

HTML gives the browser a menu. The srcset attribute lists the available files and their widths. The sizes attribute says how wide the image will be shown on the page. The browser combines that with its own screen density and picks the smallest file that will look sharp.

The picture element goes further. It can offer different crops for different screens such as a wide banner on desktop and a square crop on phones. It can also list AVIF and WebP sources and let the browser take the first format it understands.

Client hints are another option in Chromium browsers. When the server asks for them the browser sends headers such as Sec-CH-DPR and Sec-CH-Width with its screen density and the display width. The server or CDN can then pick the size itself. Safari and Firefox do not send them so srcset is still the safest choice.

### 5.3 The Maths of Oversized Images

Pixels grow with the square of the width. A 4000 by 3000 photo has 12 million pixels. An 800 by 600 copy has 480,000. The smaller copy has 25 times fewer pixels and its file shrinks by a similar factor before any format change.

---

## 6. Compression and Quality

Lossy formats throw away detail the eye is unlikely to notice. The quality setting controls how much.

- **Pick a sensible quality:** for JPEG and WebP a quality around 75 to 85 usually looks the same as 100 at a fraction of the size.
- **Strip metadata:** phone photos carry EXIF data such as camera model and often the exact GPS location. Removing it saves bytes and protects the seller's home address.
- **Use progressive JPEG:** it shows a blurry full image early and sharpens as it loads instead of drawing from the top down.
- **Compress graphics losslessly:** tools can shrink PNG and SVG files a lot without changing a single visible pixel.

Some services measure perceived quality automatically and pick the lowest setting that keeps the image visually identical. This beats a single fixed quality for every photo because a sky needs fewer bytes than a detailed crowd.

---

## 7. Format Negotiation

A browser announces the image formats it supports in the Accept header of each image request. Chrome for example lists image/avif and image/webp. An image CDN reads this header and returns the best format the browser supports from the same URL.

![The browser asks the image CDN for photo 77 at 800 px listing AVIF and WebP and the CDN fetches the master once then resizes and encodes AVIF and returns 60 KB](../images/image-optimization/negotiate.png)

*One URL with the format chosen per browser*

Because one URL now returns different files the response must carry Vary: Accept or the CDN must add the chosen format to its cache key. Otherwise a cached AVIF could be sent to an old browser that cannot show it.

---

## 8. Image CDNs and Pipelines

There are two ways to produce all these variants. Big systems often combine them.

| Approach | How It Works | Trade Off |
|---|---|---|
| Generate at upload | A worker creates every size and format as soon as a photo arrives | Predictable and fast but stores variants that may never be viewed |
| Generate on demand | An image CDN creates a variant the first time it is requested and caches it | No wasted storage but the first request for each variant is slower |

Image CDNs such as Cloudinary and imgix and Cloudflare Images and Amazon CloudFront with a resizing function take parameters in the URL such as width and quality and format auto. The original stays in your bucket and the CDN does the rest.

Restrict the parameters you accept. If any width is allowed an attacker can request width 1 then 2 then 3 and so on. Every request creates a fresh variant and burns compute and fills the cache. Allow only the widths your design uses such as 400 and 800 and 1200 and 1600.

---

## 9. Handling User Uploads Safely

When users upload photos the pipeline must protect itself as well as shrink files.

1. **Limit the upload size** such as 15 MB so nobody fills your storage with a single file.
2. **Check the real file type** by reading the first bytes of the file. A file named photo.jpg might really be a script or an HTML page.
3. **Guard against decompression bombs.** A small PNG can claim to be 50,000 by 50,000 pixels and use gigabytes of memory when decoded. Reject images above a pixel limit before decoding them fully.
4. **Strip metadata and fix rotation.** Phones store rotation in EXIF so apply it to the pixels before removing the metadata.
5. **Record the dimensions** in your database so pages can set width and height without opening the file.
6. **Create a tiny placeholder** such as a dominant colour or a short blurred preview string at the same time.
7. **Moderate content** with automated checks before other users can see the photo.

Run this work in a background worker triggered by the upload. The **Signed URLs and Signed Cookies** topic shows how the browser can upload straight to the bucket so the API servers never handle the bytes.

---

## 10. Loading Strategy

The smallest file still feels slow if it loads at the wrong moment. These techniques control when images load.

- **Lazy load below the fold:** add loading=lazy to images further down the page so they load only when the user scrolls near them.
- **Never lazy load the hero:** the main image at the top should load at once. Lazy loading it delays Largest Contentful Paint.
- **Raise priority for the hero:** fetchpriority=high tells the browser to fetch it before less important files.
- **Always set width and height:** the browser reserves the right space before the image arrives so the page does not jump. This keeps Cumulative Layout Shift low.
- **Show a placeholder:** a dominant colour or a tiny blurred preview fills the space while the real image loads.
- **Cache for a long time:** give image URLs a content hash and a one year lifetime as the **Browser Caching** topic explains.

---

## 11. Images in Mobile Apps

Native apps follow the same rules with different tools. Android describes sizes in density independent pixels and iOS uses 2x and 3x scales. The app should ask the API or image CDN for a width that matches the view size multiplied by the screen scale.

Apps also need their own image cache. Libraries such as Glide and Coil on Android and SDWebImage and Kingfisher on iOS keep decoded images in memory and files on disk. Without them a scrolling feed downloads and decodes the same photos again and again and the phone gets hot and slow.

---

## 12. A Worked Example

The Dehradun site has listing pages with 20 photos. Cards are 400 CSS pixels wide and most visitors use phones with 2x screens on about 5 Mbps connections. The top of each listing shows a hero photo 600 CSS pixels wide.

> 💡 **Dry Run**
> 
> - **Before:** 20 photos × 3 MB = 60 MB per listing. The hero alone is 3 MB which is 24 megabits so it takes about 4.8 seconds on 5 Mbps.
> - **Right size:** cards need 800 real pixels on a 2x phone. An 800 px JPEG at quality 80 is about 120 KB.
> - **Better format:** the same 800 px image as AVIF is about 60 KB.
> - **Lazy loading:** only the first 6 cards are on screen at first. Initial card images are 6 × 60 KB = 360 KB.
> - **Hero image:** a 1200 px AVIF of about 120 KB loads with high priority in roughly 0.2 seconds of transfer time.
> - **Whole page after scrolling:** 120 KB for the hero plus 19 × 60 KB for the other photos is about 1.3 MB instead of 60 MB.

| Measure | Before | After |
|---|---|---|
| Image bytes on first view | About 60 MB | About 0.5 MB |
| Image bytes after full scroll | About 60 MB | About 1.3 MB |
| Hero transfer time on 5 Mbps | About 4.8 s | About 0.2 s |
| Seller GPS data exposed | Yes in EXIF | No because metadata is stripped |

The team chose on demand variants through an image CDN with four allowed widths. Most old listings are rarely viewed so creating variants only when someone looks saved a lot of storage.

---

## 13. Measuring Image Performance

Measure before and after every change. A few tools cover most needs.

- **Lighthouse and PageSpeed Insights:** flag oversized images and old formats and missing width and height.
- **Largest Contentful Paint:** check which element is the LCP and how long it takes for real users.
- **Cumulative Layout Shift:** rises when images load without reserved space.
- **Bytes per page view:** track image bytes from your CDN logs over time so regressions show up quickly.
- **Real user monitoring:** lab tests on a fast laptop miss what users on slow phones experience.

---

## 14. Common Mistakes

Most image problems repeat across sites.

- **Shrinking with CSS only:** the browser still downloads the full size file.
- **Serving uploads as they are:** 3 MB phone photos land on every listing page.
- **Lazy loading the hero image:** the most important picture loads last.
- **Missing width and height:** the page jumps as images arrive.
- **Allowing any resize parameter:** attackers can generate endless variants.
- **Forgetting Vary when negotiating formats:** old browsers receive files they cannot show.
- **Keeping EXIF data:** private locations leak through photo metadata.
- **Animated GIFs for short clips:** a video file would be far smaller.

---

## 15. Questions Interviewers Ask

Image optimization comes up in designs for marketplaces and social feeds and news sites. These answers cover the usual follow ups.

- **How do you serve the right size image to each device?** Generate a few widths and let the browser choose with srcset and sizes.
- **Which format would you use for photos?** AVIF with WebP and JPEG fallbacks chosen through the Accept header or the picture element.
- **Would you create variants at upload or on demand?** At upload for small catalogues viewed often and on demand through an image CDN for large catalogues with a long tail.
- **How do you protect an on demand resizer?** Allow only a fixed list of widths and qualities and cache every result.
- **How do you make images feel faster?** Load the hero with high priority and lazy load the rest and reserve space with width and height.
- **What privacy issue do user photos carry?** EXIF metadata can include GPS coordinates so strip it on upload.

> **Golden Rule**
> 
> Keep one original and send each device a copy that matches its screen. Fix the size first and then the format and then the quality.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Smallest file that still looks right on that screen |
| Biggest lever | Right dimensions because pixels grow with the square of width |
| Photo formats | AVIF then WebP then JPEG |
| Graphics | SVG for icons and PNG or WebP for screenshots |
| Animations | MP4 or WebM instead of GIF |
| Quality | Around 75 to 85 for lossy photos |
| Responsive | srcset with sizes and the picture element |
| Negotiation | Accept header plus Vary or a format in the cache key |
| Pipeline | Variants made at upload or on demand at the CDN |
| Safety | Allow only fixed widths and strip EXIF |
| Uploads | Size limit and real type check and pixel limit |
| Loading | Hero first with high priority and lazy load the rest |
