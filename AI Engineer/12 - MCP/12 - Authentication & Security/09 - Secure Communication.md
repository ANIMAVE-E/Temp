# Secure Communication in MCP

*AI Engineer › MCP › Authentication & Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/secure-communication

The previous lesson covered sandboxing isolating what tool code can do. This lesson covers secure communication protecting MCP messages and the tokens inside them while they travel between client and server. It also covers a risk that is special to MCP servers running on your own laptop.

![A client encrypting data before sending it and a server decrypting it on arrival](../images/secure-communication/1785831306037-918570683.png)

*This is exactly what secure communication does: it makes sure data stays protected while it moves across a network not just while it sits at rest.*

---

## 1. Introduction

### 1.1 What is it?

Secure communication means sending data over a channel that keeps it private and unchanged and that proves you are talking to the right server. On the web that channel is TLS which is the S in HTTPS. For MCP it applies to the Streamable HTTP transport. The stdio transport never touches the network because client and server talk through pipes on the same machine.

### 1.2 Why does it exist?

Traffic crosses Wi-Fi routers and office proxies and ISP networks and cloud load balancers. Anyone on that path can read or change plain HTTP. An MCP request carries a bearer token in its header so whoever reads one request can act as that user until the token expires.

### 1.3 Why should you learn it?

Every remote MCP server must be served over HTTPS and the MCP authorization rules require HTTPS for all authorization server endpoints. Local HTTP servers have their own risk called DNS rebinding that lets a web page in your browser talk to them. Both need to be handled correctly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A letter sent in a sealed tamper-evident envelope stays private even if it passes through many hands along the way. Secure communication gives network traffic this same kind of protection while it travels.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer in a co-working space in Bengaluru connects their MCP client to a company server over plain HTTP on shared Wi-Fi. Someone else on that network captures the Authorization header and reuses the token to read internal documents. With HTTPS the captured bytes are unreadable and the token stays private.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Secrets management and permission checks covered in earlier lessons protect credentials where they are stored and control what they allow. Secure communication protects those same credentials while they move across the network.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TLS | Transport Layer Security. Encrypts and protects traffic between client and server. TLS 1.2 and 1.3 are the versions in use |
| Certificate | A file signed by a certificate authority that binds a public key to a hostname |
| Certificate authority (CA) | An organisation such as Let's Encrypt whose signature clients trust |
| Hostname verification | The client checks that the certificate was issued for the exact host it meant to reach |
| mTLS | Mutual TLS. The client also presents a certificate so the server can verify the client |
| Man in the middle attack | An attacker sits between client and server and reads or changes traffic |
| DNS rebinding | An attack where a web page makes the browser send requests to a server on localhost |

### 3.2 Fundamental principles

Plain HTTP sends headers and bodies as readable text so tokens and data are visible to anyone on the path. HTTPS encrypts them and lets the client detect any change. An attacker who intercepts HTTPS traffic sees only the hostname and the amount of data.

![Plaintext data over the network compared with encrypted data over the network](../images/secure-communication/1785831308099-147462817.png)

*This comparison is exactly why encryption in transit matters: it turns intercepted traffic from a readable secret into unreadable noise.*

### 3.3 Important components

- The TLS handshake agrees on fresh session keys. TLS 1.3 does this in one round trip.
- The server certificate proves the server owns the hostname. The client must check both the signature chain and the hostname.
- The encrypted channel carries every request and response with integrity checks so tampering is detected.
- Host and Origin header checks protect local HTTP servers from DNS rebinding.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client opens a TLS connection and says which hostname it wants.
> - The server sends its certificate chain.
> - The client checks the chain against its trusted CAs and checks that the certificate names the host it asked for. If either check fails it stops.
> - Both sides derive session keys and every MCP message and its Authorization header travels encrypted.

### 4.2 Internal processing

Step 3 is where most real bugs live. Code that turns off verification (verify=False in requests or httpx) still encrypts traffic but no longer knows who is on the other end. A man in the middle can present any certificate and the client will happily send it the token.

![A client establishing a TLS handshake an encrypted channel forming and data traveling safely](../images/secure-communication/1785831309585-439905017.png)

*This flow is exactly the standard secure communication pattern wrapping every request and response in encryption before it ever leaves the client.*

### 4.3 Data flow

Even when an attacker captures encrypted traffic they cannot read it. TLS 1.3 also gives forward secrecy which means stealing the server's private key later does not unlock traffic recorded earlier.

![An attacker intercepting traffic but only seeing unreadable ciphertext because the traffic is encrypted](../images/secure-communication/1785831311133-47863525.png)

*This is exactly what makes encryption in transit so valuable: interception alone is no longer enough for an attacker to actually read the data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client connects to the MCP server over a TLS link and checks the server's certificate before sending anything. Between internal services mutual TLS adds the reverse check. The server also verifies a certificate from the client before it trusts the connection.

![A client and server connected over a TLS encrypted link with certificate verification before trust](../images/secure-communication/1785831312634-588187088.png)

*This end-to-end view is exactly how secure communication fits within the broader authentication and security architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers auditing recording who did what and when.
- Secrets management covered earlier protects credentials at rest. This lesson protects them in transit.
- OAuth and API keys covered earlier send bearer credentials in headers. They are only as safe as the channel that carries them.

### 5.3 Scalability considerations

TLS 1.3 handshakes are cheap on modern hardware. Session resumption and HTTP keep alive let clients reuse connections so the handshake cost is paid rarely. Most deployments terminate TLS at a load balancer and use a separate encrypted hop or a private network to the MCP server.

### 5.4 Where it fits in production

Production MCP servers accept requests only over HTTPS and redirect or refuse plain HTTP. Local Streamable HTTP servers bind to 127.0.0.1 rather than 0.0.0.0 and check the Host and Origin headers as the MCP transport specification asks.

---

## 6. Examples

### 6.1 Beginner example

Python's default TLS settings are safe. ssl.create_default_context() verifies certificates and hostnames and refuses anything older than TLS 1.2. The danger is code that switches these checks off.

```python
import ssl

context = ssl.create_default_context()
print("verify mode:", context.verify_mode.name)
print("check hostname:", context.check_hostname)
print("minimum version:", context.minimum_version.name)

unsafe = ssl.create_default_context()
unsafe.check_hostname = False
unsafe.verify_mode = ssl.CERT_NONE
print("unsafe verify mode:", unsafe.verify_mode.name)
```

```text
verify mode: CERT_REQUIRED
check hostname: True
minimum version: TLSv1_2
unsafe verify mode: CERT_NONE
```

If you ever see code like the unsafe context or verify=False outside a local test treat it as a security bug.

### 6.2 Intermediate example

Watching certificate checks work. The script makes a self signed certificate for localhost and starts a small TLS server. It then connects three times. The system trust store does not know the certificate. Trusting it explicitly works. Asking for the wrong hostname fails.

```python
import datetime
import os
import socket
import ssl
import tempfile
import threading

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import NameOID

def make_cert(folder, hostname):
    key = ec.generate_private_key(ec.SECP256R1())
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, hostname)])
    now = datetime.datetime.now(datetime.timezone.utc)
    cert = (
        x509.CertificateBuilder()
        .subject_name(name)
        .issuer_name(name)
        .public_key(key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now)
        .not_valid_after(now + datetime.timedelta(days=1))
        .add_extension(x509.SubjectAlternativeName([x509.DNSName(hostname)]), critical=False)
        .add_extension(x509.BasicConstraints(ca=True, path_length=None), critical=True)
        .sign(key, hashes.SHA256())
    )
    cert_path = os.path.join(folder, "cert.pem")
    key_path = os.path.join(folder, "key.pem")
    with open(cert_path, "wb") as f:
        f.write(cert.public_bytes(serialization.Encoding.PEM))
    with open(key_path, "wb") as f:
        f.write(key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()))
    return cert_path, key_path

def serve(listener, server_context):
    for _ in range(3):
        conn, _ = listener.accept()
        try:
            with server_context.wrap_socket(conn, server_side=True) as tls:
                tls.sendall(b"hello over TLS")
        except (ssl.SSLError, OSError):
            pass

def try_connect(port, client_context, server_name):
    try:
        with socket.create_connection(("127.0.0.1", port)) as raw:
            with client_context.wrap_socket(raw, server_hostname=server_name) as tls:
                return f"ok {tls.version()} {tls.recv(100).decode()}"
    except ssl.SSLCertVerificationError as error:
        return f"refused: {error.verify_message}"

with tempfile.TemporaryDirectory() as folder:
    cert_path, key_path = make_cert(folder, "localhost")
    server_context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    server_context.load_cert_chain(cert_path, key_path)
    listener = socket.create_server(("127.0.0.1", 0))
    port = listener.getsockname()[1]
    threading.Thread(target=serve, args=(listener, server_context), daemon=True).start()

    print("system trust store:", try_connect(port, ssl.create_default_context(), "localhost"))
    pinned = ssl.create_default_context(cafile=cert_path)
    print("trusting our CA:   ", try_connect(port, pinned, "localhost"))
    print("wrong hostname:    ", try_connect(port, pinned, "mcp.example.in"))
```

```text
system trust store: refused: self-signed certificate
trusting our CA:    ok TLSv1.3 hello over TLS
wrong hostname:     refused: Hostname mismatch, certificate is not valid for 'mcp.example.in'.
```

The cafile option is how internal services trust a private CA without turning verification off.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company MCP server sits behind a load balancer with a certificate from a public CA renewed automatically. HTTP requests get a 301 redirect to HTTPS and responses carry a Strict-Transport-Security header so browsers never try plain HTTP again. Traffic from the load balancer to the server runs on a private network with mutual TLS.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a Streamable HTTP MCP server with DNS rebinding protection turned on through the SDK's TransportSecuritySettings. check() sends four requests to show which ones get through. serve() shows how to run it with a TLS certificate through uvicorn.

```python
import uvicorn
from mcp.server.mcpserver import MCPServer
from mcp.server.transport_security import TransportSecuritySettings
from starlette.testclient import TestClient

mcp = MCPServer("notes", log_level="WARNING")


@mcp.tool()
def latest_note() -> str:
    return "Ship the release on Friday"


app = mcp.streamable_http_app(
    transport_security=TransportSecuritySettings(
        enable_dns_rebinding_protection=True,
        allowed_hosts=["mcp.example.in", "127.0.0.1:*", "localhost:*"],
        allowed_origins=["https://app.example.in"],
    ),
)

INIT = {
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {
        "protocolVersion": "2025-06-18",
        "capabilities": {},
        "clientInfo": {"name": "check", "version": "1.0"},
    },
}


def check():
    cases = {
        "good host and origin": {"host": "mcp.example.in", "origin": "https://app.example.in"},
        "no origin header": {"host": "mcp.example.in"},
        "evil web page": {"host": "mcp.example.in", "origin": "https://evil.example.com"},
        "rebinding host": {"host": "attacker.example.com", "origin": "https://app.example.in"},
    }
    with TestClient(app, base_url="https://mcp.example.in") as client:
        for label, headers in cases.items():
            response = client.post(
                "/mcp",
                json=INIT,
                headers={**headers, "accept": "application/json, text/event-stream"},
            )
            print(f"{label:21} {response.status_code} {response.text[:30] if response.status_code >= 400 else ''}".rstrip())


def serve():
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8443,
        ssl_certfile="/etc/mcp/tls/fullchain.pem",
        ssl_keyfile="/etc/mcp/tls/privkey.pem",
    )


if __name__ == "__main__":
    check()
```

### 7.2 Code explanation

- allowed_hosts lists the Host header values the server answers to. A DNS rebinding attack arrives with the attacker's hostname so it gets 421.
- allowed_origins lists the web origins allowed to call the server from a browser. A request from any other page gets 403. Requests with no Origin header come from non browser clients and are allowed.
- When the app is built for 127.0.0.1 or localhost the SDK turns this protection on by default. Set it explicitly for any other host.
- serve() passes the certificate and key to uvicorn so the server speaks HTTPS directly. Behind a load balancer the balancer usually holds the certificate instead.
- Running the file prints the following. The SDK also logs a warning for each rejected header.

```text
good host and origin  200
no origin header      200
evil web page         403 Invalid Origin header
rebinding host        421 Invalid Host header
```

### 7.3 Best coding practices

- Never turn off certificate or hostname verification outside a local test.
- Refuse plain HTTP rather than silently falling back to it.
- Bind local MCP servers to 127.0.0.1 and validate Host and Origin headers.
- Use your language's standard TLS library and well known clients such as httpx rather than custom crypto.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's ssl module and httpx which verifies certificates by default using the certifi CA bundle.
- Certbot and other ACME clients that get free certificates from Let's Encrypt and renew them automatically.
- cert-manager for issuing and renewing certificates inside Kubernetes.

### 8.2 Frameworks

Web servers and proxies such as nginx and Caddy and Envoy terminate TLS. Caddy gets and renews certificates automatically. Service meshes such as Istio and Linkerd add mutual TLS between services without code changes.

### 8.3 Tools

openssl s_client -connect host:443 shows the certificate chain and TLS version a server offers. SSL Labs' online test grades a public server's TLS setup. testssl.sh does the same from your own machine.

### 8.4 When to use each

Use a public CA such as Let's Encrypt for anything clients reach over the internet. Use a private CA and mutual TLS for internal service to service traffic. Use stdio for purely local servers so no network is involved at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Encrypted traffic keeps tokens and data private on any network.
- Certificate and hostname checks stop a client from talking to an impostor.
- Host and Origin checks stop web pages from reaching local MCP servers.

### 9.2 Drawbacks

- Certificates must be issued and renewed and an expired one causes an outage.
- Mutual TLS adds certificate management for every client.

### 9.3 Trade-offs

Secure communication costs a little latency and some certificate management. Sending tokens in plain text is never an acceptable alternative.

### 9.4 Common mistakes

- Falling back to plain HTTP when HTTPS fails instead of reporting the error.
- Setting verify=False to get past a certificate error and forgetting to remove it.
- Binding a local MCP server to 0.0.0.0 so anyone on the same network can reach it.
- Letting a certificate expire unnoticed.

---

## 10. Best Practices

### 10.1 Industry standards

Use TLS 1.2 or 1.3 only for every connection. Send HSTS headers on public endpoints. The MCP specification requires HTTPS for authorization endpoints and asks local Streamable HTTP servers to validate the Origin header and bind to localhost.

### 10.2 Optimization techniques

Reuse connections with keep alive and connection pools so most requests skip the handshake. TLS 1.3 session resumption shortens the handshake further for returning clients.

### 10.3 Performance recommendations

Automate certificate renewal and alert at least two weeks before any certificate expires. Let's Encrypt certificates last 90 days so renewal must be automatic.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Let's Encrypt is a free automated CA that issues certificates for a large share of all HTTPS sites.
- Major browsers mark plain HTTP pages as not secure which pushed most of the web to HTTPS.
- Service meshes such as Istio and Linkerd turn on mutual TLS between services by default or with one setting.
- The MCP Python SDK enables Host and Origin checks automatically for servers built for localhost as protection against DNS rebinding.

### 11.2 Production architecture

A typical production MCP deployment ends TLS at a load balancer with an automatically renewed certificate and redirects plain HTTP. Internal hops use mutual TLS or a private network. Local developer servers stay on stdio or on 127.0.0.1 with header checks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a Streamable HTTP MCP server that rejects bad Host and Origin headers and test TLS verification with a self signed certificate.

### 12.2 Step-by-step implementation

1. Create the server with TransportSecuritySettings and a short list of allowed hosts and origins.
2. Send requests with a good origin and no origin and a foreign origin and a foreign host and check for 200 and 200 and 403 and 421.
3. Generate a self signed certificate and confirm the default client refuses it and a client given that CA file accepts it.
4. Try a wrong hostname and confirm the connection is refused.

### 12.3 Production-ready approach

A production ready approach serves only HTTPS with an automatically renewed certificate. It keeps certificate verification on everywhere and uses mutual TLS internally. Local servers stay on localhost with Host and Origin checks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client that silently retries over plain HTTP after a TLS error. Another is verify=False added during debugging and left in the code.

### 13.2 Debugging techniques

When a connection fails read the exact TLS error. Self signed and unknown CA errors mean a trust store problem. Hostname mismatch means the wrong URL or certificate. Certificate has expired means renewal failed. openssl s_client shows what the server actually sends.

### 13.3 Monitoring

Monitor certificate expiry dates and alert well before they arrive. Track TLS handshake failures and the TLS versions clients use.

### 13.4 Logging

Log TLS failures with the peer address and the error reason. Never log private keys or session secrets.

### 13.5 Security

Never fall back to plain HTTP and never skip verification. Rotate certificates automatically and keep private keys in a secrets store.

### 13.6 Cost optimization

Free ACME certificates and automatic renewal remove both the cost of buying certificates and the cost of outages from expired ones.

---

## 14. Summary

### 14.1 Key takeaways

- TLS encrypts MCP traffic and proves the server's identity through certificate and hostname checks.
- Bearer tokens must only travel over HTTPS.
- Local HTTP servers need Host and Origin checks to stop DNS rebinding.

### 14.2 Important points to remember

- Keep verification on and refuse plain HTTP.
- Automate certificate renewal.
- The next lesson covers auditing recording who did what and when.

### 14.3 Quick revision

Secure communication protects MCP traffic with TLS and with certificate and hostname verification. Remote servers serve only HTTPS. Local servers bind to localhost and check Host and Origin headers. Clients never turn verification off.

