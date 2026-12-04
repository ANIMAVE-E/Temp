# HTTPS

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/https

HTTPS is HTTP inside a TLS connection. It adds encryption and proof of who you are talking to.

---

## 1. What TLS Adds

![HTTP readable in transit against HTTPS encrypted and verified](../images/https/1785571018856-879383980.png)

- **Encryption** so nobody in between can read the traffic.
- **Identity** so you know the server is who it claims to be.
- **Integrity** so nothing can be altered on the way.

The second one is what a certificate is for. Encryption alone would let anyone intercept and pretend to be the site.

---

## 2. Certificates

```bash
openssl s_client -connect example.com:443 | openssl x509 -noout -dates
curl -vI https://example.com 2>&1 | grep -i 'issuer\|expire'
```

A certificate is signed by an authority your system already trusts. That chain of trust is what lets a browser accept a site it has never seen.

---

## 3. A Real-Life Analogy

A sealed envelope with a verified sender.

Nobody can read it in transit and nobody can substitute a different letter. The seal also proves who sent it, which is the part plain encryption would miss.

---

## 4. Free Certificates

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d example.com
sudo certbot renew --dry-run
```

Let's Encrypt made certificates free and automatic. There is no longer any cost argument for running a public site on plain HTTP.

Certificates last ninety days and `certbot` installs a timer to renew them. Testing that renewal works is worth doing, because a failed renewal takes the site down.

---

## 5. Common Errors

| Error | Usually means |
|---|---|
| Certificate expired | Renewal failed and nobody noticed |
| Name mismatch | The certificate is for a different hostname |
| Self signed | No trusted authority signed it |
| Unable to get local issuer | An intermediate certificate is missing from the chain |

That last one is the tricky one. It often works in a browser, which fetches the missing piece, and fails in `curl` and in application clients, which do not.

---

## 6. Checking Expiry Before It Bites

```bash
echo | openssl s_client -servername example.com -connect example.com:443 2>/dev/null \
  | openssl x509 -noout -enddate
```

Worth putting in a monitoring check. An expired certificate is an outage that was entirely predictable and always seems to happen at the weekend.

---

## 7. Do Not Disable Verification

```bash
curl -k https://example.com        # skips the check entirely
```

`-k` makes the error go away by removing the protection. It is reasonable against your own test box with a self signed certificate.

In production code it means an attacker can sit in the middle and you will never know, which is precisely what TLS was there to prevent.

---

