# HTTP Cache-Control

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/http-cache-control

A news website in Bhubaneswar covers the state election. On counting day its home page shows live seat tallies. A CDN sits in front of the origin servers to absorb the traffic.

At 9 AM the tallies stop moving for readers. A developer had set the home page to stay cached for one hour so readers see numbers from 8 AM while rival sites update every few seconds. The team panics and switches to no-store. Within a minute 50,000 requests per second hit the origin directly and it crashes. For twenty minutes nobody sees anything.

Both settings came from one header. The first one cached too long and the second one cached nothing. The right answer was a few carefully chosen words in the same header.

![A public results page is stored by the CDN for 10 seconds and the browser for 5 seconds while a private page passes through the CDN and is stored only by the browser](../images/http-cache-control/overview.png)

*One header tells every cache on the path what to do*

This topic explains the **Cache-Control** header in depth. You will learn every common directive and which caches obey it and how to combine directives for real pages. The **Browser Caching** topic covers the browser side such as fingerprinted file names and service workers.

---

## 1. What Is Cache-Control?

Cache-Control is an HTTP header that carries caching instructions. A server adds it to a response to say who may store the response and for how long and what to do once it gets old. A client can also add it to a request to ask caches for fresher or older copies.

Every cache on the path reads the same header. That includes the browser and the CDN and any reverse proxy in front of the origin. One header line therefore controls behaviour in several places at once.

> 💡 **Think of a Label on a Food Parcel**
> 
> A caterer sends a tiffin parcel with a label. It says eat within two hours and for Anjali only and do not open the container in transit.
> 
> The delivery person and the office reception and Anjali all read the same label. Reception keeps it in the fridge but does not hand it to any other person. Anjali checks the time before eating.
> 
> **Cache-Control is that label. max-age is eat within two hours. private is for Anjali only. no-transform is do not open in transit.**

A header value is a list of directives such as private or max-age=600. Some directives take a number of seconds and some stand alone.

---

## 2. Private and Shared Caches

Caching rules depend on who owns the cache. HTTP splits caches into two kinds.

| Kind | Examples | Serves |
|---|---|---|
| Private cache | The browser on one phone or laptop | Only the one user who owns it |
| Shared cache | CDN edges and reverse proxies such as Varnish or Nginx and office proxies | Many different users |

This split matters for safety. A personal page stored in a browser is harmless. The same page stored in a CDN could be served to a stranger. Several directives exist only to keep personal data out of shared caches.

---

## 3. Response Directives

These are the directives a server sends. The table gives a quick view and the subsections explain each group.

| Directive | Meaning |
|---|---|
| max-age=N | Fresh for N seconds in any cache |
| s-maxage=N | Fresh for N seconds in shared caches and overrides max-age there |
| public | Shared caches may store it even when they normally would not |
| private | Only the browser may store it |
| no-cache | Store it but check with the origin before every use |
| no-store | Do not store it anywhere |
| must-revalidate | Once stale never serve it without checking first |
| stale-while-revalidate=N | May serve it stale for N seconds while refreshing in the background |
| stale-if-error=N | May serve it stale for N seconds when the origin fails |
| immutable | The content will never change so skip checks while fresh |
| no-transform | Proxies must not alter the body such as recompressing images |

### 3.1 Freshness With max-age and s-maxage

max-age gives the freshness lifetime in seconds. A response with max-age=300 can be served from any cache for five minutes after it was generated.

s-maxage applies only to shared caches. With max-age=10 and s-maxage=120 the CDN keeps the page for two minutes while each browser keeps it for only ten seconds. This split is very useful because a CDN copy can be purged on demand but a copy inside millions of browsers cannot.

### 3.2 Who May Store It With public and private

private keeps a response out of shared caches entirely. Use it for anything that differs per user such as a profile page or a cart.

public is needed less often than people think. Shared caches already store normal responses that have a freshness lifetime. public matters mainly for responses to requests that carried an Authorization header. Shared caches skip those by default and public or s-maxage tells them storing is safe.

### 3.3 Storing Versus Using

Three directives sound similar but do very different things.

- **no-cache** lets caches keep the response but forces a check with the origin before each use. With an ETag that check is a cheap 304. It is the right choice for most HTML.
- **no-store** forbids keeping the response at all. Every request goes to the origin. Use it only for truly sensitive data such as bank statements.
- **must-revalidate** allows normal caching while fresh. Once stale the cache must check with the origin. If the origin cannot be reached the cache returns a 504 error instead of an old copy.

proxy-revalidate is the same as must-revalidate but applies only to shared caches.

### 3.4 Serving Stale on Purpose

Sometimes a slightly old answer now is better than a fresh answer later. Two directives from RFC 5861 allow that.

**stale-while-revalidate=30** means that for 30 seconds after a response goes stale a cache may still serve it at once and fetch a fresh copy in the background. Users never wait for the refresh. The next visitor gets the updated copy.

**stale-if-error=300** means that if the origin returns an error or cannot be reached the cache may keep serving the old copy for up to 300 seconds after it went stale. A short origin outage then looks like slightly old news instead of an error page.

![A timeline where the copy is fresh for 10 seconds then served stale while refreshing until 40 seconds then requires the origin while stale-if-error allows the old copy until 310 seconds if the origin fails](../images/http-cache-control/stale-timeline.png)

*How max-age and the two stale directives share the timeline*

Most CDNs and modern browsers support stale-while-revalidate. Browsers mostly ignore stale-if-error but many CDNs honour it which is where it matters most.

### 3.5 immutable and no-transform

immutable promises that the content at this URL will never change. Browsers then skip revalidation even when the user presses reload. Use it only on fingerprinted files such as app.3f9a.js.

no-transform tells proxies not to change the body. Some mobile networks and optimising proxies used to recompress images or minify pages on the way. Signed files and carefully tuned images should carry no-transform.

---

## 4. Request Directives

Clients can send Cache-Control too. Browsers do it automatically in a few cases and API clients can do it on purpose.

| Request Directive | Meaning | Who Sends It |
|---|---|---|
| max-age=0 | Give me a copy that is fresh right now or check first | Chrome on a normal reload of the page |
| no-cache | Check with the origin before answering | Browsers on a hard reload |
| no-store | Do not store this request or its response | Clients sending sensitive data |
| max-stale=N | A copy up to N seconds stale is acceptable | Clients that prefer speed over freshness |
| min-fresh=N | The copy must stay fresh for at least N more seconds | Clients that need some freshness margin |
| only-if-cached | Answer from cache or return 504 | Offline modes and testing |

Shared caches are allowed to ignore request directives in some setups. Many CDNs ignore a request no-cache by default so one user pressing hard reload cannot force traffic onto the origin.

---

## 5. Validators and Conditional Requests

Freshness says how long to trust a copy. Validators make checking cheap once that time is over.

- **ETag** is a version tag for the content. The cache sends it back in If-None-Match.
- **Last-Modified** is the time of the last change. The cache sends it back in If-Modified-Since.

When the content has not changed the origin replies 304 Not Modified with no body. CDNs use the same mechanism with the origin. A CDN holding a stale copy sends a conditional request and refreshes its copy with a tiny 304 instead of downloading the whole page again.

A response with no-cache but no validator is wasteful. Every check downloads the full body because the origin has nothing to compare against.

---

## 6. Vary and the Cache Key

A cache finds stored responses by a cache key. By default the key is the method and the full URL. The Vary header adds request headers to the key.

| Vary Value | Effect | Verdict |
|---|---|---|
| Accept-Encoding | Separate copies for gzip and Brotli and plain | Good and very common |
| Accept-Language | Separate copies for each language | Fine when the list of languages is small |
| User-Agent | A separate copy for almost every browser version | Avoid because it shreds the hit rate |
| Cookie | A separate copy for almost every visitor | Avoid because it makes caching useless |
| * | Every request is treated as unique | Effectively not cacheable |

The fix for messy headers is to normalise them at the edge. A CDN rule can turn hundreds of User-Agent strings into two values such as mobile and desktop and vary on that small value instead.

---

## 7. Related Headers

A few other headers work alongside Cache-Control.

| Header | Role | Notes |
|---|---|---|
| Expires | A fixed expiry date | Ignored when max-age is present and an invalid date counts as already expired |
| Age | How many seconds a copy has spent in caches | Added by CDNs so the browser knows how much freshness is left |
| Pragma: no-cache | An HTTP 1.0 era request header | Deprecated and kept only for very old caches |
| CDN-Cache-Control | Cache-Control meant only for CDNs | Defined in RFC 9213 and supported by large CDNs such as Cloudflare and Akamai |
| Surrogate-Control | An older CDN only header | Used by Fastly and Varnish setups and stripped before the browser |

CDN-Cache-Control solves a real problem. You can tell the CDN to keep a page for an hour and purge it on updates while the browser sees a separate Cache-Control with a much shorter lifetime.

---

## 8. What Stops a Response From Being Cached

Teams often set a long max-age and then wonder why the CDN still misses every time. These are the usual reasons.

- **Set-Cookie on the response:** many CDNs refuse to store any response that sets a cookie because the cookie may belong to one user.
- **An Authorization header on the request:** shared caches skip these unless the response has public or s-maxage or must-revalidate.
- **Private or no-store:** the response explicitly forbids shared storage.
- **POST requests:** responses to POST are almost never cached in practice.
- **Vary on Cookie or a star:** every request looks unique.
- **Unusual status codes without headers:** only some statuses such as 200 and 301 and 404 can be cached by heuristics.

---

## 9. Choosing the Right Header

Four questions lead to the right directives for almost any response.

![A decision flow that picks no-store or private no-cache for personal data and one year immutable for fingerprinted URLs and s-maxage with stale-while-revalidate or no-cache with an ETag for shared pages](../images/http-cache-control/choose.png)

*Four questions pick the right Cache-Control*

| Response | Cache-Control Value |
|---|---|
| Fingerprinted JS and CSS and fonts | public max-age=31536000 immutable |
| HTML for a normal page | no-cache with an ETag |
| Busy public page such as live results | max-age=5 s-maxage=10 stale-while-revalidate=30 stale-if-error=300 |
| Public API list | max-age=30 s-maxage=60 |
| Logged in dashboard | private no-cache |
| Payment or statement page | no-store |

In a real header the directives are separated by commas. The table drops them for readability.

---

## 10. Purging Versus Expiry

A cached copy disappears in one of two ways. It expires when its lifetime runs out or someone purges it on purpose.

CDNs offer purge APIs. You can purge one URL or everything tagged with a label such as story 4512. Many CDNs call these labels surrogate keys or cache tags. A newsroom can then cache a story page for an hour and purge it the moment an editor fixes a typo.

Browsers cannot be purged from the server. Once a phone has a copy with max-age=3600 it will use that copy for an hour no matter what. This is the most important rule in this topic. **Keep browser lifetimes short for anything that can change and use longer CDN lifetimes plus purging for scale.**

---

## 11. A Worked Example

The Bhubaneswar site expects 50,000 home page requests per second on counting day. Its CDN has about 40 edge locations that each keep their own copy. The origin can safely handle about 500 requests per second.

> 💡 **Dry Run**
> 
> - **Mistake one with max-age=3600:** CDN and browsers both keep the page for an hour. A purge clears the CDN but every browser that loaded the page at 8 AM still shows 8 AM numbers until 9 AM.
> - **Mistake two with no-store:** nothing is cached anywhere. All 50,000 requests per second reach an origin built for 500 and it falls over.
> - **The fix:** the home page gets the busy public page recipe from section 9 with a 5 second browser lifetime and a 10 second CDN lifetime and both stale rules.
> - **Origin load:** each of the 40 edges refreshes the page about once every 10 seconds. That is about 40 ÷ 10 = 4 origin requests per second instead of 50,000.
> - **Freshness for readers:** the CDN copy is at most about 10 seconds old and the browser copy adds at most 5 more. Tallies lag by roughly 15 seconds under steady traffic.
> - **Refresh cost for readers:** thanks to stale-while-revalidate no reader ever waits for the origin because edges refresh in the background.
> - **A two minute origin crash:** stale-if-error lets edges keep serving the last good page. Readers see numbers a couple of minutes old instead of an error.

| Setting | Origin Requests per Second | Worst Staleness for Readers |
|---|---|---|
| max-age=3600 | Very few | One hour and cannot be fixed by purging |
| no-store | 50,000 | None but the site is down |
| Short browser and CDN lifetimes with stale rules | About 4 | About 15 seconds |

---

## 12. Common Mistakes

Most Cache-Control bugs repeat across companies.

- **Thinking no-cache means do not cache:** it means check before use. no-store is the one that forbids storage.
- **Long max-age on HTML:** browsers keep old pages that cannot be purged.
- **Missing private on personal pages:** a CDN may serve one user's account page to another user.
- **no-cache without an ETag:** every check downloads the full body.
- **Setting cookies on static files:** the CDN quietly refuses to cache them.
- **Vary on User-Agent or Cookie:** the hit rate drops close to zero.
- **Using immutable on URLs that can change:** users keep the old content until it expires.

---

## 13. Questions Interviewers Ask

Cache-Control comes up whenever a design has a CDN or serves web pages at scale. These answers cover the common follow ups.

- **What is the difference between no-cache and no-store?** no-cache stores and revalidates before each use. no-store keeps nothing.
- **Why use s-maxage?** It gives CDNs a longer lifetime than browsers. CDNs can be purged and browsers cannot.
- **How do you keep a busy page fast and fresh?** Pair a short s-maxage and stale-while-revalidate so edges refresh in the background.
- **How do you survive an origin outage?** Add stale-if-error so the CDN keeps serving the last good copy.
- **Why is a page with a long max-age still missing at the CDN?** Look for Set-Cookie or Authorization or private or a Vary on Cookie.
- **How do you stop personal data leaking through a CDN?** Mark it private or no-store and never vary only on a cookie.

> **Golden Rule**
> 
> Give browsers short lifetimes and give CDNs longer ones that you can purge. Add stale-while-revalidate for speed and stale-if-error for safety.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Cache-Control | One header read by every cache on the path |
| Private cache | The browser of one user |
| Shared cache | CDNs and proxies serving many users |
| max-age | Freshness lifetime in seconds |
| s-maxage | Freshness for shared caches only |
| private | Only the browser may store it |
| no-cache | Store but check before every use |
| no-store | Never store |
| must-revalidate | No stale copies and a 504 if the origin is down |
| stale-while-revalidate | Serve old now and refresh in the background |
| stale-if-error | Serve old when the origin fails |
| Vary | Adds request headers to the cache key |
| Purging | Works for CDNs and never for browsers |
