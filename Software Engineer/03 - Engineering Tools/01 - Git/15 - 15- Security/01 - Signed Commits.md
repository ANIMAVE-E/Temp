# Signed Commits

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/signed-commits

Anyone can set any name and email in Git. Signing is what turns an author field from a claim into something that can be checked.

---

## 1. The Problem

```bash
git config user.name "Linus Torvalds"
git config user.email "torvalds@linux-foundation.org"
git commit -m "Definitely written by Linus"
```

That commit will show Linus as the author. Nothing in Git prevents it, because the author field is just text you supplied.

---

## 2. What Signing Adds

![A signed commit verified against a key the host knows](../images/signed-commits/1785575212681-689827227.png)

```bash
git commit -S -m "Fix the auth bypass"
git log --show-signature -1
git verify-commit HEAD
```

A cryptographic signature over the commit contents. It proves the commit was made by whoever holds the private key and that nothing has been altered since.

---

## 3. A Real-Life Analogy

A signature on a cheque against a name typed at the top.

The typed name says who it claims to be from. The signature is the part the bank actually checks.

---

## 4. Setting It Up With GPG

```bash
gpg --full-generate-key
gpg --list-secret-keys --keyid-format=long

git config --global user.signingkey 3AA5C34371567BD2
git config --global commit.gpgsign true

gpg --armor --export 3AA5C34371567BD2        # paste into GitHub
```

Setting `commit.gpgsign` means every commit is signed without remembering `-S`. The host only shows a verified badge once your public key is uploaded.

---

## 5. Signing With SSH Instead

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
```

Available from Git 2.34. It reuses the SSH key you already push with, which removes most of the friction that stopped people signing at all.

---

## 6. Signing Tags

```bash
git tag -s v2.1.0 -m "Release 2.1.0"
git verify-tag v2.1.0
```

A signed release tag matters more than signed commits for most projects. It is what tells a consumer that the tarball they downloaded corresponds to a release the maintainer actually cut.

---

## 7. Requiring It

```bash
git config merge.verifySignatures true
```

Branch protection on GitHub or GitLab can reject unsigned commits on a protected branch. That is where the requirement belongs, since a local setting only binds the person who set it.

Be aware that commits created through the web interface are signed by the host's own key, not yours.

---

