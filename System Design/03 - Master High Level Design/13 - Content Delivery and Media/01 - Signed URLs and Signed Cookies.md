# Signed URLs and Signed Cookies

*Master High Level Design › Content Delivery and Media*

Source: https://algorithmxlr8.io/hld/signed-urls-and-cookies

An online coaching institute in Chandigarh sells recorded courses for government exams. Each course has about 150 hours of video. The videos sit in a cloud storage bucket behind a CDN and every lesson page simply embeds the video file's URL.

One month the institute notices that its CDN bill has doubled while sales stayed flat. A student had copied the video URLs into a Telegram group. Thousands of people who never paid were streaming the full course and the institute was paying for all of that traffic.

The URLs worked for anyone who had them. They needed to work only for the right person and only for a short time.

![The app server checks the purchase and signs a URL valid for 2 hours and the CDN edge checks the signature and expiry before streaming the video from a private bucket](../images/signed-urls-and-cookies/overview.png)

*A signed URL lets the CDN check permission without calling your servers*

This topic explains **signed URLs** and **signed cookies**. You will learn how the signature works and the different kinds offered by storage services and CDNs. You will also learn how to use them for uploads and how to handle leaks and caching.

---

## 1. What Is a Signed URL?

A signed URL is a normal URL with extra query parameters. The parameters say when the URL expires and carry a cryptographic signature made with a key only your server knows. The storage service or CDN checks the signature and the expiry before it serves the file.

Anyone can see the parameters but nobody can change them. Changing the expiry or the file path breaks the signature and the request is rejected with 403 Forbidden.

> 💡 **Think of a Cinema Ticket**
> 
> A cinema ticket names the film and the show time and the seat. It carries a stamp or a QR code from the box office.
> 
> The usher at the door does not phone the box office for every person. The usher just checks that the stamp is real and the show time is right.
> 
> **A signed URL is that ticket. Your app server is the box office. The CDN is the usher who checks the stamp and the time without calling back.**

A signed cookie works the same way. The signature and expiry live in cookies instead of the URL so one signature can cover many files.

---

## 2. Why Not Check the Login on Every Request?

The obvious alternative is to send every file request through your app server. The server checks the session and then streams the file. This works for small sites and breaks at scale.

- **App servers become a bottleneck:** a single HD video can need 5 Mbps. A thousand students watching at once means 5 Gbps flowing through your servers.
- **The CDN cannot help:** a CDN edge cannot call your login system for every video chunk. It needs a check it can do by itself.
- **Storage is cheaper than servers:** buckets and CDNs serve bytes far more cheaply than application servers.

Signed URLs split the work. Your server makes the permission decision once and the CDN enforces it for every byte that follows.

A third option is to run a small function at the edge such as Lambda@Edge or Cloudflare Workers. It can verify a JWT from your login system on every request. This is flexible because you write the rules yourself. It also costs more per request and adds code that must run fast at every location. Signed URLs and cookies are built into the CDN and need no code at the edge.

---

## 3. How Signing Works

The steps are the same for every provider even though the exact formats differ.

1. The user asks to watch lesson 12. The app server checks that this user bought the course.
2. The server builds a policy that names the file path and an expiry time such as two hours from now.
3. It signs the policy with a secret key. The result is a short signature string.
4. It adds the expiry and the signature and a key ID to the URL and sends the URL to the browser.
5. The browser requests the file. The CDN rebuilds the policy from the request and verifies the signature.
6. If the signature matches and the time is before the expiry the CDN serves the file. Otherwise it returns 403.

![The browser asks the app server for lesson 12 and receives a signed URL then requests the video from the CDN which verifies the signature and expiry before sending it](../images/signed-urls-and-cookies/sequence.png)

*The server decides once and the CDN checks every request*

A CloudFront signed URL looks like a normal URL followed by three parameters. Expires holds the expiry as Unix time in seconds such as 1767225600. Signature holds the encoded signature. Key-Pair-Id names the public key the CDN should use to check it. Nothing secret appears in the URL itself.

### 3.1 Two Kinds of Signatures

| Kind | How It Works | Used By |
|---|---|---|
| HMAC with a shared secret | The signer and the checker both hold the same secret key | Amazon S3 presigned URLs and many custom setups |
| Public key signature | The app signs with a private key and the CDN checks with the matching public key | CloudFront signed URLs and Google Cloud CDN |

Public key signatures have a nice property. The CDN holds only the public key so even a leak at the CDN cannot be used to create new signed URLs.

---

## 4. Types You Will Meet

Every big cloud offers some form of signed access. They differ in limits and features.

| Type | Where It Is Checked | Key Points |
|---|---|---|
| S3 presigned URL | The storage bucket | Signed with AWS credentials and valid for at most 7 days |
| CloudFront signed URL with a canned policy | The CDN edge | One file and one expiry time and a short URL |
| CloudFront signed URL with a custom policy | The CDN edge | Can add a start time and an IP range and a wildcard path |
| CloudFront signed cookies | The CDN edge | Three cookies that cover many files at once |
| Google Cloud Storage signed URL | The storage bucket | Also capped at 7 days with the V4 format |
| Azure shared access signature | The storage account | A token with permissions and an expiry in the query string |

An S3 presigned URL carries the permissions of whoever signed it. If it was signed with temporary credentials from a role it also stops working when those credentials expire even if the URL itself says later.

For CloudFront use trusted key groups. You upload a public key to CloudFront and keep the private key in your app servers or a secrets manager. Older setups used key pairs tied to the root account which AWS no longer recommends.

---

## 5. Signed URLs Versus Signed Cookies

Both protect files. The choice depends on how many files one user needs at once.

| Question | Signed URL | Signed Cookie |
|---|---|---|
| Files covered | One file per URL | Many files under a path |
| Where the signature travels | In the query string | In cookies sent automatically |
| Works for downloads shared by link | Yes | No because the cookie stays in one browser |
| Works for video streaming | Hard because there are hundreds of segments | Easy because one cookie covers all segments |
| URLs stay clean and cacheable | No | Yes |
| Needs the same domain | No | Yes because cookies follow the domain |

Streaming shows the difference clearly. An HLS video is a playlist plus hundreds of small segment files. Signing every segment URL means rewriting the playlist for each user. A signed cookie for the path /courses/ssc/ lets the player fetch every segment with plain URLs. The CDN must then be served from a subdomain of your site such as media.yoursite.in so the browser sends the cookie.

---

## 6. Uploads With Presigned URLs

Signed URLs work for uploads too. Instead of sending a 200 MB video through your API the browser uploads it straight to the bucket.

![The browser asks the API for an upload URL and gets a PUT URL valid for 5 minutes then uploads straight to the bucket where an event starts processing](../images/signed-urls-and-cookies/upload.png)

*Presigned uploads keep large files away from your API servers*

1. The browser asks your API for permission to upload a profile photo.
2. The API checks the user and generates a presigned PUT URL for a path such as uploads/user-881/photo.jpg that is valid for 5 minutes.
3. The browser sends the file directly to the bucket using that URL.
4. The bucket fires an event that starts resizing and virus scanning and records the file in your database.

Control what gets uploaded. Choose the object path on the server so users cannot overwrite each other's files. Sign the content type so a user cannot upload an HTML page where a photo should go. For browser form uploads an S3 POST policy can also cap the file size with a content length range condition.

---

## 7. Lock the Origin

A signed URL is pointless if the same file is also reachable without one. The bucket itself must refuse public reads.

- **Block public access** on the bucket so no object can be read anonymously.
- **Let only the CDN read it.** On AWS this is Origin Access Control which lets CloudFront sign its own requests to S3.
- **Check for old public links.** Objects uploaded with public read permissions years ago stay public until you fix them.

After this change the only ways to read a video are through the CDN with a valid signature or through an S3 presigned URL that your own server created.

---

## 8. Choosing Expiry Times

Short expiry limits damage from leaks. Too short and real users get errors in the middle of what they are doing.

| Use Case | Typical Expiry | Reason |
|---|---|---|
| One time file download | 5 to 15 minutes | The download starts right away |
| Video lesson playback | The lesson length plus some margin such as 2 to 4 hours | The player keeps fetching segments while the student watches |
| Image on a private page | 1 hour and refreshed when the page reloads | Balances caching and safety |
| Presigned upload | 5 to 15 minutes | The upload starts right after the request |
| Link in an email | 24 hours to 7 days | People open emails later |

Allow for clock skew. If your server clock runs a minute ahead of the CDN a URL with a one minute expiry may already look expired. Keep server clocks synced with NTP and never use expiry times shorter than a few minutes.

Clients should also refresh before expiry. A video player can ask the API for a fresh cookie when the current one has less than ten minutes left. If a request still fails with 403 the player asks once for a fresh signature and retries instead of showing an error. Mobile apps should never store signed URLs for later because they will have expired by then.

---

## 9. Leaks and Revocation

A signed URL is a bearer token. Whoever holds it can use it until it expires. Plan for leaks.

### 9.1 How URLs Leak

- **Users share them** on chat groups as in the opening story.
- **Logs keep them** in web server logs and analytics tools and error trackers.
- **The Referer header** can carry a full URL to another site. Modern browsers send only the origin across sites by default and a Referrer-Policy header makes that explicit.
- **Browser history** keeps them on shared computers.

### 9.2 You Cannot Revoke One URL

A CDN checks only the signature and the time. It has no list of cancelled URLs. Once issued a URL works until it expires. The only instant kill switch is to rotate the signing key which breaks every URL signed with the old key.

That is why short expiry is the main defence. A leaked two hour link is a small problem. A leaked seven day link is a big one.

### 9.3 Extra Defences

- **IP binding:** a custom policy can limit a URL to an IP range. Mobile users switch networks often and many share an IP through carrier NAT so this causes false failures. Use it with care.
- **Session limits:** issue URLs only to a logged in session and limit each account to two active devices.
- **Watermarks:** burn the user ID faintly into the video so a leaked copy points back to its source.
- **Monitoring:** alert when one signed URL is requested from many different IPs.

---

## 10. Caching With Signed URLs

Signed URLs can quietly ruin your CDN hit rate. Every user gets a different signature so every URL looks unique. If the CDN includes the query string in its cache key each user's request misses and goes to the origin.

The fix is to keep the signature out of the cache key. CloudFront handles its own signed URL parameters correctly. For other setups configure the CDN to verify the token and then strip it before the cache lookup. Signed cookies avoid the issue entirely because the URLs stay the same for everyone.

---

## 11. A Worked Example

The Chandigarh institute has 20,000 paying students. An average student watches 30 hours of video a month at about 0.7 GB per hour.

> 💡 **Dry Run**
> 
> - **Paid traffic:** 20,000 × 30 hours × 0.7 GB = 420,000 GB or about 420 TB a month.
> - **The leak with plain URLs:** 20,000 free viewers in the Telegram group watch about 30 hours each. That adds another 420 TB the institute pays for and earns nothing from.
> - **The fix:** make the bucket private and serve video only through CloudFront signed cookies for the course path. Each cookie lasts 4 hours and is issued only after a purchase check.
> - **What a leaker can do now:** cookies cannot be pasted into a chat as a link. Even a copied cookie stops working within 4 hours.
> - **Device limit:** each account may hold 2 active sessions. A shared password gives at most 2 viewers at a time.
> - **Uploads by teachers:** lesson videos of up to 4 GB go straight to the bucket through presigned uploads so the API servers never handle the bytes.

| Measure | Plain Public URLs | Signed Cookies |
|---|---|---|
| Monthly transfer | About 840 TB | About 420 TB |
| Life of a leaked link | Forever | At most 4 hours |
| Origin reachable without the CDN | Yes | No |
| Load on API servers for video | None but no protection either | One signing call per session |

---

## 12. Common Mistakes

Most signed URL problems come from small setup gaps.

- **Leaving the bucket public:** users skip the CDN and the signature entirely.
- **Seven day expiry by default:** a leak lasts a week.
- **Letting the client choose the upload path:** users overwrite other users' files.
- **Signing on the client:** the secret key ends up inside the app where anyone can extract it.
- **Signature in the cache key:** every request misses the CDN cache.
- **Strict IP binding for mobile users:** videos fail when a phone switches from Wi-Fi to mobile data.
- **Logging full URLs:** anyone with log access can reuse live links.

---

## 13. Questions Interviewers Ask

Signed URLs come up in designs for video platforms and file sharing and photo uploads. These answers cover the usual follow ups.

- **Why use signed URLs instead of checking the session on every file request?** The CDN can verify them without calling your servers so files are served at CDN scale.
- **What does the signature cover?** The file path and the expiry time and sometimes an IP range or start time.
- **When do you use signed cookies?** When one user needs many files such as the segments of a streaming video.
- **How do you revoke a leaked URL?** You cannot revoke one URL. Keep expiry short and rotate the key for an emergency.
- **How do users upload large files?** The API issues a presigned upload URL and the browser sends the file straight to storage.
- **What else must be true for this to be secure?** The bucket must be private and readable only by the CDN.

> **Golden Rule**
> 
> Decide permission once on your server and let the CDN enforce it with a short lived signature. Keep the bucket private and keep expiry short because a signed URL cannot be taken back.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Signed URL | A URL with an expiry and a signature the CDN can verify |
| Signed cookie | The same idea in cookies covering many files |
| HMAC | One shared secret for signing and checking |
| Public key | Sign with a private key and verify with a public key |
| S3 presigned limit | Seven days maximum |
| Custom policy | Adds a start time and an IP range and wildcards |
| Uploads | Presigned PUT or POST straight to storage |
| Origin | Private bucket readable only by the CDN |
| Revocation | Not possible per URL so keep expiry short |
| Caching | Keep the signature out of the cache key |
| Streaming | Signed cookies for HLS and DASH segments |
