# Encryption in Transit

*AI Engineer › Security › Data Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/encryption-in-transit

Encryption at Rest in the previous lesson protected data stored on disk. This lesson covers Encryption in Transit. It protects data while it moves between a browser and your API or between your services or from your backend to an LLM provider. On the web this is TLS which is the S in HTTPS.

![Real data traveling across a network between a client and a server encryption in transit wrapping that traveling data in a protected unreadable channel data safe even if someone intercepts the network traffic directly](../images/encryption-in-transit/1785976526250-550853816.png)

*This is exactly what encryption in transit provides: keeping traveling data safe even if someone intercepts the network traffic directly.*

---

## 1. Introduction

### 1.1 What is it?

Encryption in Transit means data is encrypted while it travels over a network. TLS (Transport Layer Security) does three jobs at once. It encrypts the traffic so nobody on the path can read it. It detects any change to the traffic. It proves the server's identity with a certificate so the client knows it is talking to the real server and not an impostor.

### 1.2 Why does it exist?

Data crosses many networks you do not control. Think of cafe and office Wi-Fi and internet providers and cloud networks. Anyone on that path could read or change plain HTTP traffic. API keys and session cookies and prompts with personal data would all be exposed. TLS makes the path untrusted but safe.

### 1.3 Why should you learn it?

Every API call your app makes carries something sensitive. A bearer token or a user's prompt or a model's answer. Browsers mark plain HTTP pages as Not secure and most LLM providers only accept HTTPS. Knowing how certificate checks work also keeps you from the most common mistake which is turning verification off to make an error go away.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sealed tamper-evident envelope protects a letter's contents while it travels through the postal system even though the same letter would be readable once safely delivered and unlocked at its destination. Encryption in transit protects data during that same in-motion journey.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's internal service called the payments service over plain HTTP inside the cloud network because it felt private. A misconfigured debugging proxy on that network captured traffic including customer details. Moving internal calls to TLS with service certificates closed the gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Encryption at Rest protects data sitting still. Encryption in Transit is needed separately because data in motion passes through routers and proxies and networks owned by others. Both are needed because each covers a state the other does not.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TLS | The protocol that encrypts and authenticates network connections. TLS 1.2 and 1.3 are the versions in use today |
| Certificate | A signed document that binds a public key to a domain name. It is issued by a certificate authority |
| Handshake | The start of a TLS connection where the server proves its identity and both sides agree on session keys |
| Hostname verification | The client checks that the certificate is valid for the exact name it connected to |
| mTLS | Mutual TLS where the client also presents a certificate. Common between internal services |
| HSTS | A response header telling browsers to use only HTTPS for this site in future |

### 3.2 Fundamental principles

Encryption at Rest protects data while it sits stored. Encryption in Transit protects data while it actually travels across a network. A request from a user usually needs both. TLS on the way in and encryption on the disk where it lands.

![Encryption at Rest covered in the previous lesson protecting data while it sits stored compared with Encryption in Transit protecting data while it actually travels across a network](../images/encryption-in-transit/1785976528190-511646103.png)

*This comparison shows exactly how encryption in transit protects data during a different state than encryption at rest.*

### 3.3 Important components

- TLS 1.2 or 1.3 for every connection. Older SSL and TLS 1.0 and 1.1 are deprecated.
- Certificates from a trusted authority and automatic renewal.
- Certificate and hostname verification on the client side.
- HTTPS redirects and HSTS for browsers and mTLS for service to service traffic.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client opens a connection and says which TLS versions and ciphers it supports.
> - The server sends its certificate. The client checks that a trusted authority signed it and that it is valid for this hostname and not expired.
> - Both sides run a key exchange and derive fresh session keys that are never sent over the network.
> - All data then flows encrypted and integrity protected. A man in the middle without the server's private key cannot read or change it.

### 4.2 Internal processing

TLS 1.3 completes the handshake in one round trip and removes old weak ciphers. Its key exchange gives forward secrecy. Even if the server's private key leaks later the recorded old sessions cannot be decrypted. Many large providers now also use hybrid post quantum key exchange such as X25519MLKEM768 in TLS 1.3.

![A client sends a request containing real data across a network an encrypted channel like TLS wrapping that data before it ever leaves the client checking if someone intercepting the network traffic could read the data directly the data remaining unreadable to anyone without the proper decryption keys if no unencrypted traffic exposing everything to anyone watching the network if yes](../images/encryption-in-transit/1785976529882-793981286.png)

*This flow is exactly the practical process behind protecting data while it actually travels across a network.*

### 4.3 Data flow

Encryption without verification is not enough. If a client accepts any certificate an attacker can present their own and sit in the middle. The connection is encrypted but to the wrong party. That is why disabling verification with verify=False or CERT_NONE is so dangerous.

![Why encryption in transit matters on every single network hop including network traffic being intercepted at many points between a client and a server complementing Encryption at Rest covered in the previous lesson protecting data during a different state and preventing an attacker from reading or tampering with data mid-transmission](../images/encryption-in-transit/1785976531721-842680528.png)

*Recognizing these benefits together is exactly why encryption in transit protects data during its most exposed moving state.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client connects to a server over an untrusted network. The TLS handshake checks the server's certificate and sets up session keys. All data then travels encrypted and only the real client and server can read it. Inside a data centre the same applies between services often through a service mesh that adds mTLS automatically.

![A client initiating a connection to a server over an untrusted network a TLS handshake establishing an encrypted verified channel between both sides all data exchanged over that channel traveling as unreadable encrypted traffic only the legitimate client and server decrypting and reading the real content](../images/encryption-in-transit/1785976533330-894183513.png)

*This end-to-end view is exactly how TLS establishes and maintains an encrypted channel protecting data throughout its network journey.*

### 5.2 Component interaction

- The next lesson covers PII Protection which decides how personal data should be handled wherever it goes.
- It complements Encryption at Rest from the previous lesson by covering data in motion.
- API Security in Module 5 relies on TLS because API keys and tokens are sent with every request.

### 5.3 Scalability considerations

TLS 1.3 handshakes are fast and connection reuse through keep alive and HTTP/2 means most requests skip the handshake. Symmetric encryption of the data runs at near wire speed on modern CPUs.

### 5.4 Where it fits in production

In production TLS usually ends at a load balancer or reverse proxy such as Nginx or a cloud load balancer. Traffic from there to your app should also be encrypted when it crosses networks you do not fully control.

---

## 6. Examples

### 6.1 Beginner example

Python's ssl module shows what a correct client checks by default. create_default_context turns on certificate and hostname checks and refuses versions older than TLS 1.2 in current Python.

```python
import ssl

ctx = ssl.create_default_context()
print("verify certificate:", ctx.verify_mode == ssl.CERT_REQUIRED)
print("check hostname:", ctx.check_hostname)
print("minimum version:", ctx.minimum_version.name)

unsafe = ssl.create_default_context()
unsafe.check_hostname = False
unsafe.verify_mode = ssl.CERT_NONE
print("unsafe context verifies certificate:", unsafe.verify_mode == ssl.CERT_REQUIRED)
```

```text
verify certificate: True
check hostname: True
minimum version: TLSv1_2
unsafe context verifies certificate: False
```

The default context is safe. The unsafe one is what verify=False in requests or httpx effectively gives you. It still encrypts but it no longer knows who is on the other end. If a corporate proxy causes certificate errors pass its CA bundle with verify=path or the SSL_CERT_FILE environment variable instead of turning checks off.

### 6.2 Intermediate example

A real TLS handshake on your own machine. The script creates a self signed certificate for localhost and starts a TLS server. A client that trusts this certificate connects and a client using the normal trust store refuses.

```python
import datetime
import socket
import ssl
import tempfile
import threading
from pathlib import Path

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import NameOID

tmp = Path(tempfile.mkdtemp())
key = ec.generate_private_key(ec.SECP256R1())
name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "localhost")])
now = datetime.datetime.now(datetime.timezone.utc)
cert = (
    x509.CertificateBuilder()
    .subject_name(name)
    .issuer_name(name)
    .public_key(key.public_key())
    .serial_number(x509.random_serial_number())
    .not_valid_before(now - datetime.timedelta(minutes=1))
    .not_valid_after(now + datetime.timedelta(days=1))
    .add_extension(x509.SubjectAlternativeName([x509.DNSName("localhost")]), critical=False)
    .add_extension(x509.BasicConstraints(ca=True, path_length=None), critical=True)
    .sign(key, hashes.SHA256())
)
(tmp / "cert.pem").write_bytes(cert.public_bytes(serialization.Encoding.PEM))
(tmp / "key.pem").write_bytes(
    key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption())
)

server_ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
server_ctx.minimum_version = ssl.TLSVersion.TLSv1_2
server_ctx.load_cert_chain(tmp / "cert.pem", tmp / "key.pem")
listener = socket.create_server(("127.0.0.1", 0))
port = listener.getsockname()[1]


def serve(count):
    for _ in range(count):
        conn, _ = listener.accept()
        try:
            with server_ctx.wrap_socket(conn, server_side=True) as tls:
                tls.sendall(b"hello over TLS")
        except ssl.SSLError:
            pass


threading.Thread(target=serve, args=(2,), daemon=True).start()


def connect(client_ctx):
    with socket.create_connection(("127.0.0.1", port)) as raw:
        with client_ctx.wrap_socket(raw, server_hostname="localhost") as tls:
            return tls.version(), tls.recv(100)


trusting = ssl.create_default_context(cafile=tmp / "cert.pem")
version, data = connect(trusting)
print("client that trusts this certificate:", version, data)

try:
    connect(ssl.create_default_context())
except ssl.SSLCertVerificationError as e:
    print("client with normal trust store:", e.reason)
```

```text
client that trusts this certificate: TLSv1.3 b'hello over TLS'
client with normal trust store: CERTIFICATE_VERIFY_FAILED
```

The first client loads the certificate as a trusted authority so the handshake succeeds with TLS 1.3. The second client uses the system's trusted authorities. The self signed certificate is not signed by any of them so the connection fails with CERTIFICATE_VERIFY_FAILED. This is exactly how clients detect an impostor server.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI backend talks to many parties. Browsers call it over HTTPS. It calls an LLM provider and a vector database and internal services. A team audit found the vector database reached over plain HTTP inside the VPC and a script that used verify=False to get past a proxy error. They enabled TLS on the database endpoint and replaced verify=False with the proxy's CA bundle. Every hop was then encrypted and verified.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation enforces HTTPS in a FastAPI app. Plain HTTP requests are redirected to HTTPS and every response carries an HSTS header so browsers stop trying HTTP at all.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient
from starlette.middleware.httpsredirect import HTTPSRedirectMiddleware

app = FastAPI()
app.add_middleware(HTTPSRedirectMiddleware)


@app.middleware("http")
async def add_hsts(request: Request, call_next):
    response = await call_next(request)
    response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
    return response


@app.get("/profile")
def profile():
    return {"name": "Asha", "plan": "pro"}


plain = TestClient(app, base_url="http://api.example.in")
r = plain.get("/profile", follow_redirects=False)
print("over http:", r.status_code, r.headers["location"])

secure = TestClient(app, base_url="https://api.example.in")
r = secure.get("/profile")
print("over https:", r.status_code, r.json())
print("HSTS:", r.headers["strict-transport-security"])
```

```text
over http: 307 https://api.example.in/profile
over https: 200 {'name': 'Asha', 'plan': 'pro'}
HSTS: max-age=31536000; includeSubDomains
```

### 7.2 Code explanation

- HTTPSRedirectMiddleware from Starlette sends a 307 redirect to the https URL for any plain HTTP request.
- The HSTS header tells the browser to use HTTPS for this domain for one year including subdomains. After the first visit the browser will not even try HTTP.
- TestClient with an http or https base URL lets you check both paths without real certificates.
- Behind a load balancer that ends TLS the app sees plain HTTP. Run Uvicorn with proxy headers enabled and trust the X-Forwarded-Proto header only from your load balancer so the redirect works correctly.

### 7.3 Best coding practices

- Use HTTPS for every external and internal connection.
- Never disable certificate verification. Fix the trust store instead.
- Automate certificate renewal and alert well before expiry.
- Allow only TLS 1.2 and 1.3 and send HSTS on browser facing sites.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ssl in the standard library gives safe defaults through create_default_context.
- httpx and requests verify certificates by default and accept a CA bundle path through verify.
- certifi ships Mozilla's list of trusted authorities and is used by requests and httpx.

### 8.2 Frameworks

Uvicorn and Gunicorn can serve TLS directly with a certificate and key file but most teams end TLS at Nginx or Caddy or a cloud load balancer. Caddy gets and renews certificates automatically.

### 8.3 Tools

Let's Encrypt issues free certificates through the ACME protocol and certbot automates it. Service meshes such as Istio and Linkerd add mTLS between services. openssl s_client and SSL Labs' server test help you inspect a server's TLS setup.

### 8.4 When to use each

Use a load balancer or reverse proxy for public HTTPS. Use mTLS or a service mesh between internal services. Use the default verified context in every client your code creates.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops anyone on the network path from reading or changing the data.
- Certificates prove the server's identity so clients do not talk to impostors.
- Forward secrecy in TLS 1.3 protects past sessions even if a key leaks later.

### 9.2 Drawbacks

- Certificates expire and must be renewed. Public certificate lifetimes are being cut in steps to 47 days by 2029 so manual renewal will not scale.
- TLS ends at the endpoint. Data is plain again inside the server and needs other protection there.
- mTLS between many services adds certificate management work.

### 9.3 Trade-offs

TLS adds a little latency for the handshake and some certificate management. That cost is small next to the risk of leaking tokens and personal data on the network.

### 9.4 Common mistakes

- Setting verify=False or CERT_NONE to get past a certificate error.
- Encrypting public traffic but leaving internal service and database traffic in plain text.
- Letting certificates expire because renewal was manual.
- Serving a login page over HTTPS while loading scripts or posting forms over HTTP.

---

## 10. Best Practices

### 10.1 Industry standards

Current guidance such as NIST SP 800-52 and Mozilla's server side TLS recommendations is to support TLS 1.2 and 1.3 only with modern ciphers and forward secrecy. RFC 8996 formally deprecated TLS 1.0 and 1.1 in 2021.

### 10.2 Optimization techniques

Automate certificates with ACME and monitor expiry dates. Reuse connections with keep alive and HTTP/2 so most requests skip the handshake.

### 10.3 Performance recommendations

Prefer TLS 1.3 for its faster handshake. Create one HTTP client per service and reuse it so connections are pooled. A new client per request repeats the handshake every time.

---

## 11. Real Company Usage

### 11.1 Chrome Not secure warning

Since Chrome 68 in 2018 Google Chrome marks every plain HTTP page as Not secure. This pushed most of the web to HTTPS.

### 11.2 Let's Encrypt

Let's Encrypt is a free and automated certificate authority run by the nonprofit ISRG. It issues certificates through the ACME protocol (RFC 8555) and now secures hundreds of millions of websites.

### 11.3 HSTS preload

Browsers ship an HSTS preload list of domains that must always use HTTPS. Google put whole top level domains such as .dev and .app on this list so every site under them must use HTTPS.

### 11.4 Google internal traffic

Google's published paper on encryption in transit in Google Cloud explains that traffic between its services is authenticated and encrypted with its ALTS protocol even inside its own network.

### 11.5 Service meshes

Linkerd turns on mTLS automatically for traffic between meshed pods and Istio offers a strict mTLS mode. Teams use them to encrypt service to service traffic without changing application code.

### 11.6 LLM provider APIs

LLM providers such as OpenAI and Anthropic serve their APIs only over HTTPS and their official SDKs verify certificates by default. API keys and prompts never travel in plain text unless your own code weakens the client.

### 11.7 Production architecture

A typical production setup ends public TLS at a load balancer with automatically renewed certificates and HSTS. Internal traffic uses TLS or mTLS and every outbound client keeps verification on.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small FastAPI service that runs over HTTPS on your machine and calls another local service over TLS.

### 12.2 Step-by-step implementation

1. Create a local certificate authority and server certificates with mkcert or the cryptography code from section 6.
2. Run Uvicorn with --ssl-certfile and --ssl-keyfile.
3. Call it with httpx using verify pointing at your CA file and confirm a client without it fails.
4. Add the HTTPS redirect and HSTS from section 7.
5. Check the server with openssl s_client and note the TLS version and certificate chain.

### 12.3 Production-ready approach

A production ready approach uses TLS 1.2 and 1.3 everywhere with automatic certificate renewal. It adds HSTS for browsers and mTLS for internal calls and never turns off verification in clients.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is internal traffic left unencrypted because the network feels private. Another is verify=False copied from a quick fix. A third is an expired certificate that took down an API because renewal depended on a person remembering.

### 13.2 Debugging techniques

For certificate errors run openssl s_client -connect host:443 -servername host to see the chain and expiry. Check that the server sends its intermediate certificates and that the hostname matches the certificate's names.

### 13.3 Monitoring

Monitor certificate expiry and alert 30 days ahead. Track TLS handshake errors at the load balancer since a spike often means a broken certificate or an old client.

### 13.4 Logging

Log TLS version and cipher at the load balancer and flag any plain HTTP request that reaches a service that should only get HTTPS.

### 13.5 Security

Encryption in Transit connects to Encryption at Rest from the previous lesson and to Secrets Management at the end of this module which covers how private keys and certificates are stored.

### 13.6 Cost optimization

Certificates from Let's Encrypt and most cloud load balancers are free. The main cost is automation work which also prevents costly outages from expired certificates.

---

## 14. Summary

### 14.1 Key takeaways

- Encryption in Transit protects data on the network with TLS.
- TLS encrypts and detects tampering and verifies the server's identity.
- Verification is as important as encryption. Never turn it off.
- Encrypt internal service and database traffic too.

### 14.2 Important points to remember

- Use TLS 1.2 or 1.3 everywhere and send HSTS.
- Automate certificate renewal.
- The next lesson covers PII Protection which decides how personal data should be handled.

### 14.3 Quick revision

Encryption in Transit uses TLS to keep data private and unchanged on the network and to prove the server's identity. The next lesson covers PII Protection which decides how personal data should be handled wherever it goes.

