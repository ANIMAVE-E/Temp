# HTTP vs HTTPS

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/http-vs-https

On plain HTTP every header and body crosses each router and WiFi hotspot exactly as written. Anyone on the path can read the token and change the order or pretend to be your API. **HTTPS** wraps the same HTTP messages inside a TLS connection. Methods and headers and status codes stay the same. What changes is who can read them and whether the client reached the real server.

![On plain HTTP a WiFi snoop reads the token and order and edits and fake servers go unnoticed. On HTTPS the snoop sees scrambled bytes and edits fail a check and a certificate proves the host name](../images/http-vs-https/overview.png)

*Encryption and integrity and identity are what TLS adds.*

This lesson covers what HTTPS adds and how TLS works. It then covers leaving plain HTTP safely and where TLS ends. A story from Khurja shows how one 301 swallowed 418 orders.

---

## 1. Understanding the Words

These terms show up whenever a connection is secured.

- **HTTPS:** HTTP sent inside a TLS connection. It normally uses port 443.
- **TLS:** Transport Layer Security. It encrypts and checks the bytes and its old name was SSL.
- **Certificate:** A signed file that ties a public key to host names for a fixed period.
- **Certificate authority:** A trusted company that signs certificates after checking domain ownership. Also called a CA.
- **Trust store:** The root CAs a device already trusts.
- **SNI:** Server Name Indication. The host name sent first so the server can pick a certificate.
- **HSTS:** A header telling browsers to use only HTTPS for a host.

> 💡 **Think of It Like This**
> 
> Think about a bank branch sending cash to refill an ATM. An open cloth bag on a scooter would be easy. People on the road could count the notes or swap a bundle at a signal. A stranger in a uniform could even claim the bank sent him.
> 
> So the cashier first checks the guard's ID and an authority letter signed by the agency's head office against a specimen signature kept at the branch. Notes then travel in a locked box that only the ATM vault opens with a numbered seal on each bundle.
> 
> **The cloth bag is plain HTTP. An authority letter is the certificate and its head office is the certificate authority. That specimen signature is the trust store on your phone. Locked boxes are encryption and numbered seals are integrity.**

---

## 2. What HTTPS Adds

HTTPS gives every request three guarantees.

| Guarantee | Without It | How TLS Gives It |
|---|---|---|
| Encryption | Anyone on the path reads tokens and bodies | Handshake keys feed a fast cipher such as AES GCM |
| Integrity | A router can change an amount or inject a script | Every record carries a tag that fails if one bit changes |
| Server identity | A fake hotspot can pose as your API | A certificate from a trusted CA proves the host name |

Some things still leak even with HTTPS.

- The server IP and usually the host name through DNS and SNI.
- The size and timing of each message.
- Everything at the two ends. Logs store full URLs so secrets never go in a query string.

---

## 3. The TLS Handshake

Before the first request TLS runs a handshake that takes one round trip in TLS 1.3.

![Client and server swap hellos with key shares and derive one secret. The server sends an encrypted certificate and signature and a failed check closes the connection](../images/http-vs-https/handshake.png)

*Keys are agreed and the server proven before any HTTP is sent.*

1. Client Hello lists TLS versions and ciphers with a key share and the host name.
2. Server Hello picks a cipher and adds its own key share. Both sides compute one shared secret.
3. From here on all is encrypted. The server sends its certificate chain and signs the handshake with its private key.
4. Then the client checks the chain and name and dates and signature. Any failure ends the connection.
5. Both sides send Finished and the request goes out.

Slow public key maths runs only in the handshake and fast symmetric ciphers protect the data. TLS 1.3 makes fresh keys for every connection. Traffic recorded today stays unreadable even if the server key leaks next year. That is forward secrecy.

---

## 4. Certificates and Chains

A certificate ties a public key to host names. The client checks each field.

| Field | Example | What the Client Checks |
|---|---|---|
| Subject Alternative Name | api.kilnorders.in | The host it dialled is listed |
| Validity | Not before and not after dates | Today falls between them |
| Public key | An elliptic curve key | The server proved it holds the private half |
| Issuer and signature | An intermediate CA | The signature matches the issuer key |

Devices trust a few root CAs and follow a chain of signatures down to yours.

![An intermediate CA signs the leaf for api.kilnorders.in and the server sends both. A root CA signs the intermediate and stays in the phone trust store](../images/http-vs-https/chain.png)

*Send the leaf and intermediate. The phone already has the root.*

- Send every intermediate. Browsers may fetch a missing one but Android apps and curl and Node.js fail.
- A wildcard such as `*.kilnorders.in` covers one level and not v2.api.kilnorders.in.

One IP often serves many host names. With SNI the client names the host in its first hello so the server picks the matching certificate. SNI is sent in plain text unless both sides support Encrypted Client Hello.

---

## 5. TLS 1.2 and TLS 1.3

TLS 1.3 is faster than 1.2 and drops its risky options.

| Point | TLS 1.2 | TLS 1.3 |
|---|---|---|
| Round trips before data | Two | One |
| Key exchange | RSA or ECDHE | ECDHE only so forward secrecy always applies |
| Cipher choices | Dozens including weak ones | Five modern AEAD suites |
| Certificate on the wire | Visible | Encrypted |

RFC 8996 retired TLS 1.0 and 1.1 in 2021. Set the minimum to 1.2 and prefer 1.3. Its optional 0 RTT data can be replayed so allow it only for safe GET requests.

---

## 6. Moving From HTTP to HTTPS Safely

Turning on HTTPS is half the job. The rest is deciding what port 80 does.

A website sends a 301 to the same https URL and adds HSTS to every HTTPS response.

```plaintext
HTTP/1.1 200 OK
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
```

- max-age is in seconds so this is one year.
- includeSubDomains covers every subdomain so all must serve HTTPS.
- preload joins the list built into browsers so even a first visit uses HTTPS.
- Browsers ignore the header on plain HTTP replies.

APIs differ for three reasons. Most app and script clients ignore HSTS. A redirect comes after the first request already crossed the network with its token and body. A 301 or 302 also lets clients turn a POST into a GET.

![On port 80 a website page gets a 301 and later HSTS. An API host answers 403 with an https_required error and revokes any token the request carried](../images/http-vs-https/port-80.png)

*Browsers get redirected while API clients get a clear error.*

Keep port 80 closed on API hosts or answer it with an error such as 403. Treat any token that arrived there as leaked. Clients should hard code https and check every redirect on a write. Android has blocked plain HTTP for apps since Android 9 and iOS does the same through App Transport Security.

> **Golden Rule**
> 
> An API answers only over HTTPS. A plain HTTP request gets a clear error and never a redirect.

Browsers also block mixed content. An HTTPS page cannot fetch from an http URL and http images get upgraded or dropped.

---

## 7. Where TLS Ends

In most production setups your app code never touches TLS.

![HTTPS ends at a load balancer holding the certificate. Plain HTTP goes on to two app servers that call a payments service over mutual TLS](../images/http-vs-https/termination.png)

*TLS ends at the edge and mutual TLS guards calls between services.*

- **Termination:** The load balancer decrypts and app servers get plain HTTP on a private network. Certificates renew in one place.
- **X-Forwarded-Proto:** Tells the app the original scheme. Trust it only from your own load balancer.
- **Re encryption:** Card or health data often gets encrypted again inside the network.

Normal HTTPS proves only the server. Calls between services often need both sides proven.

- **One way TLS**: Only the server shows a certificate. The client proves itself with a token inside the request. Every public API works this way.
- **Mutual TLS**: The client also shows a certificate from a private CA the server trusts. A stolen token alone is useless. Meshes such as Istio issue and rotate these certificates.

---

## 8. Certificate Expiry and Renewal

When a certificate expires every client refuses to connect and the API goes down at once.

- Public certificates may last at most 200 days today. That limit drops to 100 days in March 2027 and 47 days by March 2029.
- Let's Encrypt issues 90 day certificates that certbot renews through the ACME protocol.
- AWS Certificate Manager renews on its own while the DNS validation record stays in place.
- Alert from outside at 30 and 14 and 7 days before expiry including internal certificates.

> **Golden Rule**
> 
> Renewal must be automatic and monitored. A certificate that waits for a person will one day expire on a holiday.

---

## 9. A Real Story: The Orders That Turned Into GETs

Khurja in Bulandshahr district of Uttar Pradesh is known as the pottery town of India. Hundreds of small units fire tea cups and dinner plates in gas kilns.

A startup there ran a wholesale app where shop owners across Uttar Pradesh ordered crockery. Founder Danish Usmani shipped the first Android app in a hurry as a pilot. Its base URL was `http://api.kilnorders.in` because the test server had no certificate.

A year later developer Shashank Bhardwaj moved the API to HTTPS. He put a certificate on the load balancer and made port 80 answer every request with a 301 to https. Version 2.0 used https but about 1,100 of 3,600 shops never updated.

The old app still posted orders to port 80. Like most HTTP clients it followed the 301 as a GET with no body. GET /orders returned past orders with 200 and the app showed Order placed.

![The old app posts to http with its token in plain text. A 301 makes the client send a GET that returns past orders with 200 so the app says order placed while nothing is saved](../images/http-vs-https/bug.png)

*A redirect meant to add security threw orders away.*

It was the start of the wedding season. In nine days 418 orders worth about ₹19 lakh never reached the database. Shashank found the pattern in the logs. Each lost order was a POST answered 301 on port 80 and then a GET on port 443 a second later. Every first request had carried a shop token in plain text.

> 💡 **Step by Step**
> 
> - Port 80 on the API host answered 403 with an https_required error and an update link.
> - Every token seen on port 80 was revoked.
> - Version 2.1 dropped the usesCleartextTraffic flag so Android blocked plain HTTP.
> - The app stopped following redirects on writes and treated a 3xx on a POST as failure.
> - Support called all 418 shops and entered their orders again.

Old apps now showed a clear error instead of a false success and most shops updated within two weeks. Danish now asks what each request does if it arrives on plain HTTP.

---

## 10. Watch TLS Work in Node.js

This demo makes its own certificates in code. It sends one order over HTTP and HTTPS through a router that copies everything. Then it runs client checks and replays the Khurja redirect.

The code needs Node.js 18 or newer and uses no packages.

```js
import { generateKeyPairSync, sign } from "node:crypto";
import http from "node:http";
import https from "node:https";
import net from "node:net";
import tls from "node:tls";

const der = (tag, ...parts) => {
  const body = Buffer.concat(parts);
  const n = body.length;
  const size = n < 128 ? [n] : n < 256 ? [0x81, n] : [0x82, n >> 8, n & 255];
  return Buffer.concat([Buffer.from([tag, ...size]), body]);
};
const seq = (...parts) => der(0x30, ...parts);
const hex = (text) => Buffer.from(text, "hex");
const ECDSA_SHA256 = seq(hex("06082a8648ce3d040302"));
const name = (host) => seq(der(0x31, seq(hex("0603550403"), der(0x0c, Buffer.from(host)))));

function makeCert(host, from, to) {
  const { privateKey, publicKey } = generateKeyPairSync("ec", { namedCurve: "prime256v1" });
  const altName = der(0xa3, seq(seq(hex("0603551d11"), der(0x04, seq(der(0x82, Buffer.from(host)))))));
  const dates = seq(der(0x17, Buffer.from(from)), der(0x17, Buffer.from(to)));
  const tbs = seq(der(0xa0, der(0x02, hex("02"))), der(0x02, hex("01")), ECDSA_SHA256, name(host), dates, name(host), publicKey.export({ type: "spki", format: "der" }), altName);
  const body = seq(tbs, ECDSA_SHA256, der(0x03, Buffer.from([0]), sign("sha256", tbs, privateKey)));
  const cert = `-----BEGIN CERTIFICATE-----\n${body.toString("base64").match(/.{1,64}/g).join("\n")}\n-----END CERTIFICATE-----\n`;
  return { key: privateKey.export({ type: "pkcs8", format: "pem" }), cert };
}

const good = makeCert("localhost", "250101000000Z", "491231235959Z");
const rates = makeCert("rates.localhost", "250101000000Z", "491231235959Z");
const old = makeCert("old.localhost", "200101000000Z", "210101000000Z");

const listen = (server) => new Promise((ok) => server.listen(0, "127.0.0.1", () => ok(server.address().port)));
const readBody = async (stream) => {
  let text = "";
  for await (const chunk of stream) text += chunk;
  return text;
};

const order = JSON.stringify({ cups: 600, plates: 240 });
const got = [];
const shop = async (req, res) => {
  const body = await readBody(req);
  got.push(`${req.method} with body ${body || "empty"}`);
  const created = req.method === "POST";
  res.writeHead(created ? 201 : 200, { "content-type": "application/json" });
  res.end(created ? '{"id":"ord_77"}' : '[{"id":"ord_12"},{"id":"ord_31"}]');
};

function listeningRouter(targetPort) {
  const heard = [];
  const server = net.createServer((phone) => {
    const upstream = net.connect(targetPort, "127.0.0.1");
    phone.on("data", (chunk) => heard.push(chunk));
    phone.on("error", () => {});
    upstream.on("error", () => {});
    phone.pipe(upstream).pipe(phone);
  });
  return { server, heard: () => Buffer.concat(heard) };
}

const send = (lib, port, extra = {}) => new Promise((ok, fail) => {
  const headers = { authorization: "Bearer shop_9F2", "content-type": "application/json" };
  const req = lib.request({ host: "127.0.0.1", port, method: "POST", path: "/orders", agent: false, headers, ...extra }, async (res) => ok(`${res.statusCode} ${await readBody(res)}`));
  req.on("error", fail);
  req.end(order);
});

const plainShop = http.createServer(shop);
const plainRouter = listeningRouter(await listen(plainShop));
const plainReply = await send(http, await listen(plainRouter.server));
console.log("1. Plain HTTP through a listening router");
for (const line of plainRouter.heard().toString().split("\r\n")) {
  if (/^(POST|authorization|\{)/.test(line)) console.log(`  router read: ${line}`);
}
console.log(`  server answered ${plainReply}`);

const secureShop = https.createServer(good, shop);
const secureRouter = listeningRouter(await listen(secureShop));
const secureReply = await send(https, await listen(secureRouter.server), { servername: "localhost", ca: good.cert });
const bytes = secureRouter.heard();
console.log("\n2. HTTPS through the same kind of router");
console.log(`  first bytes: ${[...bytes.subarray(0, 3)].map((b) => b.toString(16).padStart(2, "0")).join(" ")} (a TLS handshake record)`);
console.log(`  router can read the token: ${bytes.includes("shop_9F2")}`);
console.log(`  router can read the order: ${bytes.includes("cups")}`);
console.log(`  server answered ${secureReply}`);

const contexts = { "rates.localhost": rates, "old.localhost": old };
const tlsServer = tls.createServer({ ...good, SNICallback: (host, done) => done(null, contexts[host] ? tls.createSecureContext(contexts[host]) : undefined) }, (socket) => socket.end());
const tlsPort = await listen(tlsServer);
const check = (opts) => new Promise((ok) => {
  const socket = tls.connect({ host: "127.0.0.1", port: tlsPort, servername: "localhost", ...opts }, () => {
    ok(`ok on ${socket.getProtocol()} with ${socket.getCipher().standardName} for ${socket.getPeerCertificate().subject.CN}`);
    socket.end();
  });
  socket.on("error", (err) => ok(err.code));
});
console.log("\n3. Who is on the other side");
console.log(`  trusted certificate: ${await check({ ca: good.cert })}`);
console.log(`  forced TLS 1.2: ${await check({ ca: good.cert, maxVersion: "TLSv1.2" })}`);
console.log(`  certificate nobody trusts: ${await check({})}`);
console.log(`  wrong host name: ${await check({ ca: good.cert, servername: "api.kilnorders.in" })}`);
console.log(`  expired certificate: ${await check({ ca: old.cert, servername: "old.localhost" })}`);
console.log(`  SNI asks for rates: ${await check({ ca: rates.cert, servername: "rates.localhost" })}`);

const target = http.createServer(shop);
const targetUrl = `http://127.0.0.1:${await listen(target)}`;
const portEighty = http.createServer((req, res) => {
  if (req.url.startsWith("/strict")) {
    res.writeHead(403, { "content-type": "application/json" });
    return res.end('{"error":"https_required"}');
  }
  res.writeHead(req.url.startsWith("/keep") ? 308 : 301, { location: `${targetUrl}/orders` });
  res.end();
});
const eightyUrl = `http://127.0.0.1:${await listen(portEighty)}`;
console.log("\n4. A POST sent to the plain port");
for (const [label, path, redirect] of [["follow 301", "/orders", "follow"], ["follow 308", "/keep/orders", "follow"], ["manual 301", "/orders", "manual"], ["strict API", "/strict/orders", "follow"]]) {
  got.length = 0;
  const res = await fetch(`${eightyUrl}${path}`, { method: "POST", redirect, headers: { "content-type": "application/json" }, body: order });
  console.log(`  ${label}: client got ${res.status} ${(await res.text()) || "no body"}`);
  console.log(`  ${" ".repeat(label.length)}  server got ${got[0] ?? "nothing"}`);
}

for (const server of [plainShop, plainRouter.server, secureShop, secureRouter.server, tlsServer, target, portEighty]) {
  server.closeAllConnections?.();
  server.close();
}
```

Save the file as http_vs_https.mjs and run `node http_vs_https.mjs` in a terminal.

```plaintext
1. Plain HTTP through a listening router
  router read: POST /orders HTTP/1.1
  router read: authorization: Bearer shop_9F2
  router read: {"cups":600,"plates":240}
  server answered 201 {"id":"ord_77"}

2. HTTPS through the same kind of router
  first bytes: 16 03 01 (a TLS handshake record)
  router can read the token: false
  router can read the order: false
  server answered 201 {"id":"ord_77"}

3. Who is on the other side
  trusted certificate: ok on TLSv1.3 with TLS_AES_256_GCM_SHA384 for localhost
  forced TLS 1.2: ok on TLSv1.2 with TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256 for localhost
  certificate nobody trusts: DEPTH_ZERO_SELF_SIGNED_CERT
  wrong host name: ERR_TLS_CERT_ALTNAME_INVALID
  expired certificate: CERT_HAS_EXPIRED
  SNI asks for rates: ok on TLSv1.3 with TLS_AES_256_GCM_SHA384 for rates.localhost

4. A POST sent to the plain port
  follow 301: client got 200 [{"id":"ord_12"},{"id":"ord_31"}]
              server got GET with body empty
  follow 308: client got 201 {"id":"ord_77"}
              server got POST with body {"cups":600,"plates":240}
  manual 301: client got 301 no body
              server got nothing
  strict API: client got 403 {"error":"https_required"}
              server got nothing
```

Here is what each part of the code does.

1. **der and makeCert.** Build a tiny self signed certificate by hand. Real servers get theirs from a CA.
2. **listeningRouter.** A TCP relay that copies what the phone sends like a stranger on shop WiFi.
3. **send.** Posts the order with a token. The HTTPS call trusts only our certificate through the ca option.
4. **check.** Opens TLS connections and prints the protocol and cipher or the error code.
5. **SNICallback.** Picks a certificate by the host name each client asks about.
6. **portEighty.** Answers 301 or 308 or 403 to show what fetch does with a POST.

Notice that the router read the token and order on plain HTTP but found neither in the TLS stream starting 16 03 01. Failed checks stopped before any HTTP was sent. The 301 turned the order into a GET just like in Khurja.

Try these changes yourself.

1. Make a client certificate with makeCert and set requestCert and ca on the TLS server to try mutual TLS.
2. Set minVersion to TLSv1.3 on the TLS server and run the forced TLS 1.2 check again.
3. Change redirect to error in the fetch loop and watch the redirected POST fail.

---

## 11. Common Mistakes

These cause most HTTPS outages and leaks.

- Moving an API to HTTPS with a 301 on port 80 and calling it done.
- Sending only the leaf certificate so browsers work while Android and curl fail.
- Renewing certificates by hand and hearing about expiry from users.
- Shipping `rejectUnauthorized: false` from a quick local test.
- Trusting X-Forwarded-Proto from any caller and not only your load balancer.

---

## 12. Interview Questions

Interviewers ask these to test how an API stays safe on the wire.

| Question | Short Answer |
|---|---|
| What does HTTPS add to HTTP? | Encryption and integrity and server identity through TLS. The HTTP messages stay the same. |
| Walk through a TLS 1.3 handshake. | Hellos swap key shares and SNI. The server sends an encrypted certificate and signature. One round trip. |
| How does a client trust a certificate? | It follows signatures to a root in its trust store and checks dates and the SAN host name. |
| Why prefer TLS 1.3? | One round trip and forward secrecy always. Weak ciphers are gone. |
| Should an API redirect HTTP to HTTPS? | No. The first request already leaked and a 301 can turn POST into GET. Refuse it and revoke exposed tokens. |
| What is TLS termination? | The load balancer decrypts and forwards plain HTTP inside with X-Forwarded-Proto. |
| When would you use mutual TLS? | Between services or with partners when both sides must prove identity. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- HTTPS is HTTP inside TLS with encryption and integrity and server identity.
- Host names and traffic size still show.
- TLS 1.3 takes one round trip and always gives forward secrecy.
- Clients trust a certificate through a chain to a root CA plus name and date checks.
- Websites redirect with HSTS while APIs refuse plain HTTP and revoke leaked tokens.
- Terminate TLS at the edge and automate certificate renewal.

The next lesson **Cookies and Sessions** shows how a stateless protocol remembers who you are and why those cookies should only travel over HTTPS.
