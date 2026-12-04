# Commit Verification

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-verification

Verification is the other half of signing. A signature is only worth something if someone checks it against a key they trust.

---

## 1. How It Is Checked

![A signature checked against a known identity](../images/commit-verification/1785586505945-629005664.png)

```bash
git log --show-signature -1
git verify-commit HEAD
git log --pretty="%h %G? %aN %s"
# G  good signature
# B  bad signature
# U  good, untrusted key
# N  no signature
```

---

## 2. Trust Comes From the Key

```bash
gpg --import colleague.asc
gpg --edit-key 3AA5C34371567BD2 trust
```

Locally, verification depends on your GPG keyring. On GitHub, it depends on whether the key is registered against a user account.

A signature from a key nobody knows proves the commit was not altered and says nothing about who made it.

---

## 3. A Real-Life Analogy

Checking a signature against the specimen on file.

Without a specimen, you can confirm the document has not been altered and cannot confirm who signed it.

---

## 4. Verifying a Whole Branch

```bash
git log --show-signature main
git log --pretty="%h %G? %s" main | grep -v "^\S* G"
git verify-tag v2.1.0
```

That middle command lists every commit without a good signature, which is what you want in an audit.

---

## 5. Requiring It

```bash
git config merge.verifySignatures true
git merge --verify-signatures feature
```

This refuses to merge a branch whose commits are not all signed. Branch protection on the host is the version that everyone is subject to.

---

## 6. Web Commits

```bash
# a commit made through the GitHub interface shows as verified
# it was signed by GitHub's key, not yours
```

The badge means the host vouches for it, which is a different claim from you having signed it. Worth knowing when reading a verification report.

---

## 7. What It Does Not Prove

A verified signature says this commit came from the holder of that key and has not been altered. It says nothing about whether the code is correct or whether the key has been stolen.

```bash
gpg --gen-revoke 3AA5C34371567BD2 > revoke.asc
```

Generate a revocation certificate when you create a key and store it somewhere safe. Without it, a compromised key cannot be withdrawn.

---

