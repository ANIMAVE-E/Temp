# Nested Resources

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/nested-resources

Real data comes in families. A wedding has albums and an album has photos and a photo has comments. A URL can show such a family by placing one resource inside another as in `/events/evt_2207/albums`. Used well this makes an API easy to read. Used badly it gives you long fragile paths and a quiet hole where one family opens another family's photos.

![Six patterns with an example and a rule each covering nesting and shallow URLs and the ownership check and join resources and filters and expand](../images/nested-resources/overview.png)

*Six tools for showing relationships in URLs.*

This lesson covers when a child belongs under its parent and how deep to go. You will learn shallow nesting and the check that answers 404 to strangers. You will model many to many links and use filters and expand instead of deeper paths. A story from a wedding album app in Guruvayur shows what one changed number exposed.

---

## 1. Understanding the Words

These terms come up as soon as URLs start to show relationships.

- **Nested resource:** A child whose URL sits under its parent such as albums under a wedding event.
- **Nesting depth:** How many parent and child pairs a path holds.
- **Shallow nesting:** Creating and listing children under the parent while each child gets its own short URL.
- **Ownership check:** Proving that the child in the path really belongs to the parent in the path.
- **IDOR:** Insecure Direct Object Reference. Changing an id in a request reaches data the caller should never see.
- **Join resource:** A resource that stands for the link between two others.
- **Expand:** A query parameter that embeds related resources in one response. Some APIs call it include.

> 💡 **Think of It Like This**
> 
> Think about safe deposit lockers at a bank. Locker 112 exists at the bus stand branch and at the temple road branch too. So people always say the branch first and then the locker.
> 
> Your customer id is unique across the bank and stays the same when your account moves. A locker can have joint holders and one person can hold lockers in two branches. So the bank keeps an agreement for every holder and locker pair.
> 
> When you ask to open locker 112 the officer checks the branch register for your name. If someone else holds it she says there is no locker here in your name and never says whose it is. Your rent receipt prints the branch and locker and your name together.
> 
> **The branch is the parent and the locker is a child that only makes sense inside it. The customer id is a top level resource. Each agreement is a join resource. The officer's reply is the ownership check that answers 404. The receipt is an expand.**

---

## 2. When to Nest and When Not To

A nested URL claims that the child belongs to the parent. That claim must hold for the child's whole life.

![A child that can live alone or move to another parent gets its own collection with a filter. A child that links two parents becomes a join resource. Only the rest nest one level](../images/nested-resources/decision.png)

*Three questions decide where a child lives.*

Ask three questions. Can the child exist without the parent? Can it move to another parent? Does it link two parents? Only a child that answers no to all three should nest.

| Child | Parent | Decision | Why |
|---|---|---|---|
| Order items | Order | `/orders/42/items` | An item never leaves its order |
| Albums | Wedding event | `/events/{id}/albums` | An album is made for one wedding |
| Comments | Photo | `/photos/{id}/comments` | A comment is about one photo forever |
| Photos | Album | `/photos` with an album field | Editors move photos between albums |
| Photographers | Wedding event | `/photographers` | One photographer covers many weddings |
| Photo tags | Photo and guest | `/photo-tags` | Each tag links two parents |

> **Golden Rule**
> 
> Nest a child only when it belongs to one parent for its whole life. If it can move or be shared it needs its own collection.

---

## 3. Keep It One Level Deep

Every pair of a collection and an id adds one level. Most style guides stop at one.

```plaintext
One level deep
GET  /events/evt_2207/albums
GET  /events/evt_2207/albums/alb_5531

Three levels deep
GET  /studios/st_18/events/evt_2207/albums/alb_5531/photos/ph_88
```

Deep paths look tidy on a whiteboard but hurt in practice.

- **Clients must know every ancestor.** A push alert about one photo cannot open it without three more ids.
- **Middle ids repeat facts.** The database already knows which album holds the photo so the path can only agree or contradict.
- **Links break when a middle parent changes.** Move a photo and every saved link to it returns 404.
- **Every pair needs its own check.** Four ids mean four checks and one missed check leaks data.

Microsoft's REST API design guidance says to avoid URIs more complex than collection then item then collection.

---

## 4. Shallow Nesting

Shallow nesting keeps the parent only where it adds meaning. That means creating a child and listing the children.

| Action | Route | Parent in Path? |
|---|---|---|
| List albums of a wedding | `GET /events/{id}/albums` | Yes because the list needs a scope |
| Create an album | `POST /events/{id}/albums` | Yes because the album needs its wedding |
| Read or rename one album | `GET` or `PATCH /albums/{id}` | No because the id is unique |
| Remove an album | `DELETE /albums/{id}` | No because the server knows the wedding |

The create answers 201 with a Location header that points to the short URL. Clients keep that one URL for every later call.

```plaintext
POST /events/evt_2207/albums HTTP/1.1
Content-Type: application/json

{"title":"Engagement"}

HTTP/1.1 201 Created
Location: /albums/alb_5533
```

Here is a deep API made shallow.

![Deep paths in red repeat the studio and event and album. Shallow paths in blue keep one parent for creates and use the child id alone for reads and deletes](../images/nested-resources/shallow.png)

*The parent appears only where it adds meaning.*

Ruby on Rails builds these exact routes when you add `shallow: true` to nested resources. Any framework can do it if child ids are unique across the table.

---

## 5. Check That the Child Belongs to the Parent

A nested path carries two ids and the caller chose both. The server must prove they belong together before it returns anything.

Here is the bug in its most common form. The code checks the parent and then loads the child by its own id.

```js
app.get("/events/:eventId/albums/:albumId", async (req, res) => {
  if (!req.user.events.includes(req.params.eventId)) return res.status(404).end();
  const album = await db.albums.findById(req.params.albumId);
  res.json(album);
});
```

A family that can see `evt_2209` sends its own event id with another family's album id. The parent check passes and the album loads. OWASP ranks this first in its API Security Top 10 as Broken Object Level Authorization.

The fix is to load the child with both ids in one query.

```sql
SELECT id, event_id, title FROM albums
WHERE id = 'alb_5531' AND event_id = 'evt_2209';
```

![A caller who cannot see the event gets 404. Otherwise the album is loaded with both ids where no row means 404 and a match means 200](../images/nested-resources/ownership.png)

*No row for the pair means 404 whatever the reason.*

- Answer 404 on a mismatch. A 403 would confirm that the album exists somewhere.
- Send one body for a missing album and someone else's album so nobody can tell them apart.
- Check ids in the body too. Moving a photo into an album of another wedding must fail.
- Scope filters as well so a filter on a hidden album returns an empty list.
- Prefer long random ids. They make guessing harder but never replace the check.

When the tenant comes from the login token many teams drop it from the path. Module 8 covers who may do what.

> **Golden Rule**
> 
> Load a child together with its parent id in one query. A child found by its own id alone has not been checked.

---

## 6. Many to Many Relationships

Some links have many on both sides. A photo shows many guests and a guest appears in many photos.

Nesting cannot pick one owner here. Tags under photos and again under guests would give two URLs for one fact. So the link itself becomes a resource.

![Photos ph_88 and ph_89 connect to guests gst_12 and gst_14 through tags tag_1 and tag_2 and tag_3](../images/nested-resources/many.png)

*Each tag is one row that joins a photo and a guest.*

| Action | Route |
|---|---|
| Tag a guest in a photo | `POST /photo-tags` with both ids in the body |
| Every photo of one guest | `GET /photo-tags?guest_id=gst_12` |
| Every guest in one photo | `GET /photo-tags?photo_id=ph_89` |
| Remove a tag | `DELETE /photo-tags/{id}` |

The tag can hold facts of its own such as who added it. A second tag for the same pair gets 409 with a link to the first. Read only shortcuts like `GET /guests/{id}/photos` are fine if writes still go through the tag.

---

## 7. Filter a Top Level Collection Instead

A nested list is one way to ask for the children of a parent. A query parameter is the other.

- **Nested List**: `GET /events/{id}/albums` reads well and suits a child with one fixed parent.
- **Filtered List**: `GET /photos?album_id=alb_5531` suits a child that can move. It also handles optional parents and filters that combine.

A photo that moves keeps its URL and only its album field changes. Module 6 covers filter design.

---

## 8. Embed Children With Expand

Short URLs can mean more round trips. A screen showing an album with its wedding and photos would need three calls.

An `expand` parameter asks for related data in the same response. Stripe calls it `expand[]` and JSON:API calls it `include`.

```plaintext
GET /albums/alb_5532?expand=event,photos

{
  "id": "alb_5532",
  "event": { "id": "evt_2207", "studio": "st_18", "place": "Guruvayur" },
  "title": "Reception",
  "photoCount": 1,
  "photos": [{ "id": "ph_89", "file": "ph_89.jpg" }]
}
```

- Return ids by default and objects only when asked.
- Allow only named values and answer 400 for unknown ones.
- Limit depth and cap embedded lists such as the first 50 photos.
- Run the same ownership check on every embedded child.
- Load expanded children in one batch query rather than one per child.

---

## 9. A Real Story: The Album One Number Away

Guruvayur in Thrissur district is famous for its Krishna temple. On auspicious days more than a hundred couples marry there in one morning.

Founder Rosna Kuriakose shot weddings there for ten years before she built an album app for studios. Soon 64 studios across Kerala used it and families logged in with a phone OTP to pick photos.

Developer Sreejith Unnikrishnan had built paths like `/studios/18/events/2207/albums/5531`. Middleware checked that the phone belonged to the event in the path. The handler then loaded the album by its own id. Album ids were plain counting numbers.

One November morning a cousin of the bride at wedding 2207 changed 5531 to 5530 out of curiosity. The album opened with the getting ready photos of another bride who had married at the temple an hour earlier. His screenshot reached a family chat group before lunch.

![A cousin changes album 5531 to 5530. Middleware checks only the event and the handler loads the album by id so another bride's photos appear](../images/nested-resources/story.png)

*The event check passed and the album was never checked.*

Sreejith searched the logs for albums that did not match the event in the path. Over eleven days 37 albums from 19 weddings had been opened by phones from other weddings.

> 💡 **Step by Step**
> 
> - Every nested handler loaded the child with the parent id in the same query. A mismatch got the same 404 as a missing album.
> - Paths were cut to one level with single albums and photos on short URLs checked against the caller's weddings.
> - Album and photo ids became long random strings.
> - A test called every nested route with a parent from one wedding and a child from another and expected 404.
> - An alert flagged any login with more than 30 not found replies in ten minutes.
> - Rosna phoned all 19 families and their studios herself.

The next season covered about 2,400 weddings. The alert fired four times and each was a guest with an old link that got a plain 404.

---

## 10. Nested Routes Done Right in Node.js

This demo runs an album API for two weddings. It replays the old leak and then every fix from this lesson.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const ACCESS = { fam_2207: ["evt_2207"], fam_2209: ["evt_2209"] };
const EXPANDABLE = ["event", "photos"];

const events = new Map([
  ["evt_2207", { id: "evt_2207", studio: "st_18", place: "Guruvayur" }],
  ["evt_2209", { id: "evt_2209", studio: "st_18", place: "Guruvayur" }],
]);
const albums = new Map([
  ["alb_5530", { id: "alb_5530", event: "evt_2209", title: "Getting Ready" }],
  ["alb_5531", { id: "alb_5531", event: "evt_2207", title: "Ceremony" }],
  ["alb_5532", { id: "alb_5532", event: "evt_2207", title: "Reception" }],
]);
const photos = new Map([
  ["ph_88", { id: "ph_88", album: "alb_5531", file: "ph_88.jpg" }],
  ["ph_89", { id: "ph_89", album: "alb_5531", file: "ph_89.jpg" }],
  ["ph_90", { id: "ph_90", album: "alb_5530", file: "ph_90.jpg" }],
]);
const guests = new Map([
  ["gst_12", { id: "gst_12", event: "evt_2207" }],
  ["gst_14", { id: "gst_14", event: "evt_2207" }],
  ["gst_31", { id: "gst_31", event: "evt_2209" }],
]);
const tags = new Map();
const next = { alb: 5533, tag: 1 };

const send = (res, status, body, headers = {}) => {
  const text = body === undefined ? "" : JSON.stringify(body);
  res.writeHead(status, text ? { ...headers, "Content-Type": "application/json" } : headers);
  res.end(text);
};

const photosIn = (albumId) => [...photos.values()].filter((p) => p.album === albumId);
const albumView = (a) => ({ id: a.id, event: a.event, title: a.title, photoCount: photosIn(a.id).length });
const eventOfPhoto = (p) => albums.get(p.album).event;

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const url = new URL(req.url, "http://local");
  const seg = url.pathname.split("/").filter(Boolean);
  const mine = ACCESS[(req.headers.authorization ?? "").replace("Bearer ", "")] ?? [];
  const canSee = (eventId) => mine.includes(eventId);
  const notFound = (what) => send(res, 404, { error: `${what} not found` });

  if (seg[0] === "old") {
    if (!canSee(seg[4])) return notFound("Event");
    const album = albums.get(seg[6]);
    if (!album) return notFound("Album");
    return send(res, 200, albumView(album));
  }

  if (seg[0] === "events") {
    const eventId = seg[1];
    if (!events.has(eventId) || !canSee(eventId)) return notFound("Event");
    if (seg[3]) {
      const album = albums.get(seg[3]);
      if (!album || album.event !== eventId) return notFound("Album");
      return send(res, 200, albumView(album));
    }
    if (req.method === "POST") {
      const album = { id: `alb_${next.alb++}`, event: eventId, title: body.title };
      albums.set(album.id, album);
      return send(res, 201, albumView(album), { Location: `/albums/${album.id}` });
    }
    const items = [...albums.values()].filter((a) => a.event === eventId).map((a) => a.id);
    return send(res, 200, { items });
  }

  if (seg[0] === "albums") {
    const album = albums.get(seg[1]);
    if (!album || !canSee(album.event)) return notFound("Album");
    const wanted = (url.searchParams.get("expand") ?? "").split(",").filter(Boolean);
    const unknown = wanted.find((w) => !EXPANDABLE.includes(w));
    if (unknown) return send(res, 400, { error: `Unknown expand value ${unknown}`, allowed: EXPANDABLE });
    const view = albumView(album);
    if (wanted.includes("event")) view.event = events.get(album.event);
    if (wanted.includes("photos")) view.photos = photosIn(album.id).map((p) => ({ id: p.id, file: p.file }));
    return send(res, 200, view);
  }

  if (seg[0] === "photos" && !seg[1]) {
    const albumId = url.searchParams.get("album_id");
    const items = [...photos.values()].filter((p) => canSee(eventOfPhoto(p)) && (!albumId || p.album === albumId)).map((p) => p.id);
    return send(res, 200, { items });
  }

  if (seg[0] === "photos") {
    const photo = photos.get(seg[1]);
    if (!photo || !canSee(eventOfPhoto(photo))) return notFound("Photo");
    if (req.method === "PATCH") {
      const target = albums.get(body.album_id);
      if (!target || target.event !== eventOfPhoto(photo)) return send(res, 422, { error: "album_id must be an album of the same event" });
      photo.album = target.id;
    }
    return send(res, 200, photo);
  }

  if (seg[0] === "photo-tags" && seg[1]) {
    const tag = tags.get(seg[1]);
    if (!tag || !canSee(eventOfPhoto(photos.get(tag.photo_id)))) return notFound("Tag");
    tags.delete(tag.id);
    return send(res, 204);
  }

  if (seg[0] === "photo-tags" && req.method === "POST") {
    const photo = photos.get(body.photo_id);
    const guest = guests.get(body.guest_id);
    if (!photo || !guest || !canSee(guest.event) || guest.event !== eventOfPhoto(photo)) return send(res, 422, { error: "photo_id and guest_id must belong to one of your events" });
    const same = [...tags.values()].find((t) => t.photo_id === photo.id && t.guest_id === guest.id);
    if (same) return send(res, 409, { error: "Already tagged", existing: `/photo-tags/${same.id}` });
    const tag = { id: `tag_${next.tag++}`, photo_id: photo.id, guest_id: guest.id };
    tags.set(tag.id, tag);
    return send(res, 201, tag, { Location: `/photo-tags/${tag.id}` });
  }

  if (seg[0] === "photo-tags") {
    const guestId = url.searchParams.get("guest_id");
    const photoId = url.searchParams.get("photo_id");
    const items = [...tags.values()].filter((t) => canSee(eventOfPhoto(photos.get(t.photo_id))) && (!guestId || t.guest_id === guestId) && (!photoId || t.photo_id === photoId));
    return send(res, 200, { items: items.map((t) => (guestId ? t.photo_id : t.guest_id)) });
  }

  notFound("Route");
});

const depth = (path) => Math.floor((path.split("/").filter(Boolean).length - 1) / 2);

let base = "";
const call = async (who, method, path, body, withBody = true) => {
  const init = { method, headers: { Authorization: `Bearer ${who}` } };
  if (body) {
    init.body = JSON.stringify(body);
    init.headers["Content-Type"] = "application/json";
  }
  const res = await fetch(base + path, init);
  const text = await res.text();
  const location = res.headers.get("location");
  console.log(`${who}  ${method} ${path}${body ? ` ${JSON.stringify(body)}` : ""}  ->  ${res.status}${location ? `  location ${location}` : ""}`);
  if (withBody && text) console.log(`   ${text}`);
};

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. How deep is each path ==");
  for (const path of [
    "/studios/st_18/events/evt_2207/albums/alb_5531/photos/ph_88",
    "/events/evt_2207/albums/alb_5531/photos",
    "/events/evt_2207/albums/alb_5531",
    "/events/evt_2207/albums",
    "/albums/alb_5531",
    "/photo-tags",
  ]) {
    const d = depth(path);
    console.log(`${path.padEnd(62)}depth ${d}  ${d > 1 ? "too deep" : "ok"}`);
  }

  console.log("\n== 2. The old deep route checks only the event ==");
  await call("fam_2209", "GET", "/old/studios/st_99/events/evt_2209/albums/alb_5531");

  console.log("\n== 3. The nested route checks both ids ==");
  await call("fam_2209", "GET", "/events/evt_2209/albums/alb_5531");
  await call("fam_2209", "GET", "/events/evt_2209/albums/alb_9999");
  await call("fam_2209", "GET", "/events/evt_2207/albums/alb_5531");
  await call("fam_2207", "GET", "/events/evt_2207/albums/alb_5531");

  console.log("\n== 4. Shallow nesting ==");
  await call("fam_2207", "POST", "/events/evt_2207/albums", { title: "Engagement" });
  await call("fam_2207", "GET", "/events/evt_2207/albums");
  await call("fam_2207", "GET", "/albums/alb_5533");
  await call("fam_2209", "GET", "/albums/alb_5533");

  console.log("\n== 5. A filter instead of a deeper path ==");
  await call("fam_2207", "GET", "/photos?album_id=alb_5531");
  await call("fam_2207", "PATCH", "/photos/ph_89", { album_id: "alb_5532" });
  await call("fam_2207", "GET", "/photos?album_id=alb_5531");
  await call("fam_2209", "GET", "/photos?album_id=alb_5532");
  await call("fam_2207", "PATCH", "/photos/ph_89", { album_id: "alb_5530" });

  console.log("\n== 6. Many to many as its own resource ==");
  await call("fam_2207", "POST", "/photo-tags", { photo_id: "ph_88", guest_id: "gst_12" });
  await call("fam_2207", "POST", "/photo-tags", { photo_id: "ph_88", guest_id: "gst_12" });
  await call("fam_2207", "POST", "/photo-tags", { photo_id: "ph_89", guest_id: "gst_12" }, false);
  await call("fam_2207", "POST", "/photo-tags", { photo_id: "ph_89", guest_id: "gst_14" }, false);
  await call("fam_2207", "POST", "/photo-tags", { photo_id: "ph_88", guest_id: "gst_31" });
  await call("fam_2207", "GET", "/photo-tags?guest_id=gst_12");
  await call("fam_2207", "GET", "/photo-tags?photo_id=ph_89");
  await call("fam_2207", "DELETE", "/photo-tags/tag_1");
  await call("fam_2207", "GET", "/photo-tags?guest_id=gst_12");

  console.log("\n== 7. Expand children in one call ==");
  await call("fam_2207", "GET", "/albums/alb_5532");
  await call("fam_2207", "GET", "/albums/alb_5532?expand=event,photos");
  await call("fam_2207", "GET", "/albums/alb_5532?expand=guests");

  server.close();
  server.closeAllConnections();
});
```

Save the file as nested_albums.mjs and run `node nested_albums.mjs` in a terminal.

```plaintext
== 1. How deep is each path ==
/studios/st_18/events/evt_2207/albums/alb_5531/photos/ph_88   depth 3  too deep
/events/evt_2207/albums/alb_5531/photos                       depth 2  too deep
/events/evt_2207/albums/alb_5531                              depth 1  ok
/events/evt_2207/albums                                       depth 1  ok
/albums/alb_5531                                              depth 0  ok
/photo-tags                                                   depth 0  ok

== 2. The old deep route checks only the event ==
fam_2209  GET /old/studios/st_99/events/evt_2209/albums/alb_5531  ->  200
   {"id":"alb_5531","event":"evt_2207","title":"Ceremony","photoCount":2}

== 3. The nested route checks both ids ==
fam_2209  GET /events/evt_2209/albums/alb_5531  ->  404
   {"error":"Album not found"}
fam_2209  GET /events/evt_2209/albums/alb_9999  ->  404
   {"error":"Album not found"}
fam_2209  GET /events/evt_2207/albums/alb_5531  ->  404
   {"error":"Event not found"}
fam_2207  GET /events/evt_2207/albums/alb_5531  ->  200
   {"id":"alb_5531","event":"evt_2207","title":"Ceremony","photoCount":2}

== 4. Shallow nesting ==
fam_2207  POST /events/evt_2207/albums {"title":"Engagement"}  ->  201  location /albums/alb_5533
   {"id":"alb_5533","event":"evt_2207","title":"Engagement","photoCount":0}
fam_2207  GET /events/evt_2207/albums  ->  200
   {"items":["alb_5531","alb_5532","alb_5533"]}
fam_2207  GET /albums/alb_5533  ->  200
   {"id":"alb_5533","event":"evt_2207","title":"Engagement","photoCount":0}
fam_2209  GET /albums/alb_5533  ->  404
   {"error":"Album not found"}

== 5. A filter instead of a deeper path ==
fam_2207  GET /photos?album_id=alb_5531  ->  200
   {"items":["ph_88","ph_89"]}
fam_2207  PATCH /photos/ph_89 {"album_id":"alb_5532"}  ->  200
   {"id":"ph_89","album":"alb_5532","file":"ph_89.jpg"}
fam_2207  GET /photos?album_id=alb_5531  ->  200
   {"items":["ph_88"]}
fam_2209  GET /photos?album_id=alb_5532  ->  200
   {"items":[]}
fam_2207  PATCH /photos/ph_89 {"album_id":"alb_5530"}  ->  422
   {"error":"album_id must be an album of the same event"}

== 6. Many to many as its own resource ==
fam_2207  POST /photo-tags {"photo_id":"ph_88","guest_id":"gst_12"}  ->  201  location /photo-tags/tag_1
   {"id":"tag_1","photo_id":"ph_88","guest_id":"gst_12"}
fam_2207  POST /photo-tags {"photo_id":"ph_88","guest_id":"gst_12"}  ->  409
   {"error":"Already tagged","existing":"/photo-tags/tag_1"}
fam_2207  POST /photo-tags {"photo_id":"ph_89","guest_id":"gst_12"}  ->  201  location /photo-tags/tag_2
fam_2207  POST /photo-tags {"photo_id":"ph_89","guest_id":"gst_14"}  ->  201  location /photo-tags/tag_3
fam_2207  POST /photo-tags {"photo_id":"ph_88","guest_id":"gst_31"}  ->  422
   {"error":"photo_id and guest_id must belong to one of your events"}
fam_2207  GET /photo-tags?guest_id=gst_12  ->  200
   {"items":["ph_88","ph_89"]}
fam_2207  GET /photo-tags?photo_id=ph_89  ->  200
   {"items":["gst_12","gst_14"]}
fam_2207  DELETE /photo-tags/tag_1  ->  204
fam_2207  GET /photo-tags?guest_id=gst_12  ->  200
   {"items":["ph_89"]}

== 7. Expand children in one call ==
fam_2207  GET /albums/alb_5532  ->  200
   {"id":"alb_5532","event":"evt_2207","title":"Reception","photoCount":1}
fam_2207  GET /albums/alb_5532?expand=event,photos  ->  200
   {"id":"alb_5532","event":{"id":"evt_2207","studio":"st_18","place":"Guruvayur"},"title":"Reception","photoCount":1,"photos":[{"id":"ph_89","file":"ph_89.jpg"}]}
fam_2207  GET /albums/alb_5532?expand=guests  ->  400
   {"error":"Unknown expand value guests","allowed":["event","photos"]}
```

Here is what each part of the code does.

1. **ACCESS and canSee.** Map each family token to the weddings it may open.
2. **The old branch.** Copies the original bug by checking the event and loading the album by id alone.
3. **The events branch.** Lists and creates albums under a wedding and checks both ids for one album.
4. **The albums and photos branches.** Serve short URLs and check the wedding behind each child. A photo move also checks the album id in the body.
5. **The photo tags branches.** Create and filter and remove links between photos and guests.
6. **EXPANDABLE.** The only values that `expand` accepts.

Notice that the old route leaked an album even with a studio id that does not exist. The fixed route gives one 404 body for a hidden album and a missing one. Photo ph_89 moved albums and kept its URL.

Try these changes yourself.

1. Remove the `album.event !== eventId` test and watch part 3 leak.
2. Add a nested comments list under each photo and a shallow URL for one comment.
3. Cap `expand=photos` at two photos and add a `hasMore` field.

---

## 11. Common Mistakes

These show up in APIs that grew their routes one screen at a time.

- Nesting a child that can move such as a photo under an album.
- Paths three or four levels deep that clients rebuild from many ids.
- Checking the parent and then loading the child by its own id.
- Answering 403 for another tenant's resource and so confirming it exists.
- Skipping the check on ids that arrive in the request body.
- An expand that accepts any value or embeds thousands of children.

---

## 12. Interview Questions

These come up whenever an interviewer asks you to design URLs for related data.

| Question | Short Answer |
|---|---|
| When should a resource be nested? | When it belongs to one parent for life such as order items under an order. |
| How deep should nesting go? | One level. A collection and id and then a child collection and id at most. |
| What is shallow nesting? | Create and list under the parent. Read and change and remove each child at its own URL. |
| What is an IDOR bug in nested routes? | The server checks the parent but loads the child by id alone so another user's data leaks. |
| 404 or 403 when the child has another parent? | Usually 404 with the same body as a missing child. |
| How do you model many to many? | Make the link its own resource that can carry its own fields. |
| How do you avoid many calls for related data? | An expand or include parameter with allowed values and a depth limit. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Nest only children that belong to one parent forever and stop at one level.
- Create and list under the parent and act on the child at its own URL.
- Load a child with its parent id and answer 404 on a mismatch.
- Turn many to many links into resources of their own.
- Filter a top level collection when the parent can change.
- Use expand with allowed values and a depth limit to save round trips.

The next lesson **Stateless APIs** explains why every request must carry everything the server needs to answer it.
