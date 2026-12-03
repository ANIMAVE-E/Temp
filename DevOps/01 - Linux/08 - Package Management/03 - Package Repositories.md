# Package Repositories

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-package-repositories

Anaya ran the build platform at a lending startup in Bengaluru. About 40 developers pushed code all day, and GitLab CI built roughly 300 Docker images from Ubuntu 24.04 base images. Every build ran `apt-get update` against the public Ubuntu mirrors and two third party repositories: one for Docker and one for a vendor's monitoring agent.

One Wednesday morning every build started failing. The monitoring vendor had rotated its signing key, and the old Dockerfile still added the key with `curl | apt-key add -`. For three hours no image could be built and 40 developers sat waiting. In the same week the security team moved all new servers into private subnets with no internet access, and suddenly those servers could not install anything at all. Anaya realised the team had been treating repositories as magic URLs, and it was time to understand them properly.

![Map of this topic. A black header node, Package Repositories, points to six parts arranged in two columns. What a repo is: a signed index plus files. Sources and .repo files: where apt and dnf look. Signing keys: Signed-By and gpgcheck. Priorities and pinning: which repo wins. Mirrors and proxies: Nexus and reposync. Interview questions: what they really ask.](../images/linux-package-repositories/1796021710095-907397861.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Package Repository Actually Is

> 💡 **In one line**
> 
> A package repository is a web server or folder that holds packages plus a signed index describing them, so apt or dnf can find the right version, check it has not been tampered with, and download it.

There is nothing special about the server itself. Ubuntu's archive, Docker's repo and your company's internal mirror are all just files served over HTTP or HTTPS. What makes them a repository is the **layout** and the **signed metadata** on top.

- **Distribution repositories:** run by the OS vendor, such as archive.ubuntu.com, deb.debian.org, Red Hat's CDN, or the Rocky and AlmaLinux mirrors.
- **Vendor repositories:** run by software makers, such as Docker, PostgreSQL (PGDG), HashiCorp or Grafana, for newer versions than the OS ships.
- **Community repositories:** such as EPEL for the RHEL family and PPAs on Launchpad for Ubuntu.
- **Internal repositories:** run by your company: a proxy cache, a full mirror, or a repo for your own packages.

---

## 2. Inside a Repository

apt and dnf repositories look different on disk, but both follow the same idea: one small signed file at the top, an index of every package below it, and the package files at the bottom.

![Two rows showing repository layout. Top row for apt: InRelease, signed and listing hashes, highlighted in yellow, then Packages.gz with name, version and SHA256 for every package, then the pool folder with the .deb files. Bottom row for dnf: repomd.xml, which points to the metadata, highlighted in yellow, then primary.xml.gz with name, version and checksum, then the Packages folder with signed .rpm files.](../images/linux-package-repositories/1796021711015-931353666.png)

*Both formats chain from one signed file down to every package.*

|  | apt (Debian, Ubuntu) | dnf (RHEL family) |
|---|---|---|
| Top file | dists/noble/InRelease (signed inline) | repodata/repomd.xml |
| Package index | main/binary-amd64/Packages.gz | repodata/*-primary.xml.gz |
| Package files | pool/main/n/nginx/*.deb | Packages/*.rpm |
| Config on the client | /etc/apt/sources.list.d/*.sources | /etc/yum.repos.d/*.repo |
| What gets signed | The InRelease file | Each rpm, and optionally repomd.xml |
| Tool to build one | reprepro, aptly | createrepo_c |

---

## 3. apt Sources on Ubuntu and Debian

Ubuntu 24.04 moved to the **deb822** format. Each block is one repository with named fields, which is much easier to read than the old one line format. This is the default file on a fresh Ubuntu 24.04 server.

```plaintext
Types: deb
URIs: http://archive.ubuntu.com/ubuntu/
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu/
Suites: noble-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```

*/etc/apt/sources.list.d/ubuntu.sources*

- **Suites:** `noble` is the release as shipped, `noble-updates` holds bug fixes, `noble-security` holds security fixes, and `noble-backports` holds newer versions you must ask for.
- **Components:** `main` is supported by Canonical, `universe` is community maintained, `restricted` holds proprietary drivers, and `multiverse` holds software with licence limits. Debian uses main, contrib, non-free and non-free-firmware.
- **Signed-By:** the only key allowed to sign this repository. This line is the heart of repository security.

The old one line format still works and is common on Debian 12 and older Ubuntu systems: `deb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] http://archive.ubuntu.com/ubuntu noble main universe`.

---

## 4. Adding a Third Party Repository Safely

This is the modern pattern, shown here with Docker's repository, and it works for almost any vendor. The key goes in its own file, and the repository is tied to that key with Signed-By.

```bash
#!/usr/bin/env bash
set -euo pipefail

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
gpg --show-keys /etc/apt/keyrings/docker.asc

codename=$(awk -F= '$1 == "VERSION_CODENAME" {print $2}' /etc/os-release)
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<SRC
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${codename}
Components: stable
Architectures: amd64
Signed-By: /etc/apt/keyrings/docker.asc
SRC

sudo apt-get update
apt-cache policy docker-ce | head -n 3
```

*add-docker-repo.sh: download the key, check its fingerprint, write a deb822 source tied to that key, then confirm apt sees the new package.*

On an Ubuntu 24.04 server the important parts of the output look like this; the Docker version will differ. Compare the fingerprint with the one on the vendor's website before trusting it.

```plaintext
pub   rsa4096 2017-02-22 [SCEA]
      9DC858229FC7DD38854AE2D88D81803C0EBFCD88
uid                      Docker Release (CE deb) <docker@docker.com>
sub   rsa4096 2017-02-22 [S]
docker-ce:
  Installed: (none)
  Candidate: 5:29.1.2-1~ubuntu.24.04~noble
```

> **Note**
> 
> `apt-key add` put every key into one global trusted list, so a key for one vendor could sign packages pretending to come from Ubuntu itself. apt-key is deprecated and missing on the newest releases. Use one key file per repository with Signed-By.

#### The same job on the RHEL family

```plaintext
[docker-ce-stable]
name=Docker CE Stable - $basearch
baseurl=https://download.docker.com/linux/rhel/$releasever/$basearch/stable
enabled=1
gpgcheck=1
gpgkey=https://download.docker.com/linux/rhel/gpg
```

*/etc/yum.repos.d/docker-ce.repo: `$releasever` and `$basearch` become 9 and x86_64 on a RHEL 9 server.*

```bash
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
sudo dnf config-manager --set-enabled crb
sudo dnf install -y epel-release
dnf repolist
```

*Add Docker's repo file, enable CRB, then install EPEL. These lines are for Rocky Linux and AlmaLinux 9; on RHEL you enable CodeReady Builder through subscription-manager and install EPEL from the Fedora project URL.*

```plaintext
repo id                     repo name
appstream                   Rocky Linux 9 - AppStream
baseos                      Rocky Linux 9 - BaseOS
crb                         Rocky Linux 9 - CRB
docker-ce-stable            Docker CE Stable - x86_64
epel                        Extra Packages for Enterprise Linux 9 - x86_64
epel-cisco-openh264         Extra Packages for Enterprise Linux 9 openh264 (From Cisco) - x86_64
extras                      Rocky Linux 9 - Extras
```

---

## 5. How Signatures Keep You Safe

Signatures are why a repository can be trusted even when it is served over plain HTTP, as Ubuntu's main archive is.

![Signature check flow. Top row: a black node, the vendor signs with a private key, then apt update downloads InRelease, then apt checks the signature with the key named in the Signed-By file, highlighted in yellow. If valid, hashes match, first the index and then each .deb file, and the result is a black node: safe to install, even over plain HTTP. If the key is missing or wrong, the bad key path leads to a grey node: NO_PUBKEY error and the repo is skipped.](../images/linux-package-repositories/1796021711728-815492730.png)

*One signature at the top protects every file below it through a chain of hashes.*

The InRelease file lists the SHA256 hash of every Packages index, and each Packages index lists the SHA256 of every .deb. Change one byte anywhere and a hash stops matching. On the RHEL side, `gpgcheck=1` verifies the signature on every rpm, and `repo_gpgcheck=1` also checks the metadata when the repository signs it.

This is the error Anaya's builds hit after the vendor rotated its key. The key ID in yours will differ.

```plaintext
W: GPG error: https://packages.example-vendor.com/apt stable InRelease: The following signatures couldn't be verified because the public key is not available: NO_PUBKEY 4A3C9E2B7D51F08C
E: The repository 'https://packages.example-vendor.com/apt stable InRelease' is not signed.
```

The fix is never to add `trusted=yes` or turn off `gpgcheck`. It is to fetch the vendor's new key from their official page, check its fingerprint, and replace the key file.

---

## 6. Priorities and Pinning

When two repositories offer the same package, something has to decide which one wins. apt uses **pin priorities**; dnf uses a `priority=` setting per repo.

| apt priority | Meaning |
|---|---|
| Above 1000 | Install even if it means a downgrade |
| 990 | The release you asked for with -t |
| 500 | Normal repositories |
| 100 | Installed version, and repos like noble-backports |
| 1 | Only if you ask for it by name, such as Debian experimental |
| Below 0 | Never install from here |

A common use is stopping a third party repository from replacing system packages. This file lets the Docker repo supply only Docker's own packages.

```plaintext
Package: *
Pin: origin download.docker.com
Pin-Priority: 100

Package: docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
Pin: origin download.docker.com
Pin-Priority: 500
```

*/etc/apt/preferences.d/docker: check the effect with `apt-cache policy`.*

On dnf, add `priority=10` to a repo section. Lower numbers win, and the default is 99. dnf also supports `includepkgs=` and `excludepkgs=` in a repo file, which limit what that one repo may provide.

---

## 7. Mirrors, Proxies and Private Repositories

Public repositories are great until servers have no internet, a mirror is slow, or you need yesterday's exact package set again. Teams solve that with something in between.

| Option | How it works | Good for |
|---|---|---|
| Cloud regional mirror | Ubuntu images on EC2 point at a mirror in the same region | Speed, with no setup |
| Proxy cache | Nexus Repository, JFrog Artifactory or apt-cacher-ng fetch on first request and cache | Private subnets, CI speed, one egress point |
| Full mirror | dnf reposync or apt-mirror copy whole repos on a schedule | Air gapped networks |
| Snapshots | Ubuntu's snapshot service and snapshot.debian.org serve the archive as it was at a time | Rebuilding an exact past state |
| Own package repo | createrepo_c or aptly publish your company's packages | Shipping internal tools as packages |

```bash
#!/usr/bin/env bash
set -euo pipefail

dest=/srv/repos/rocky9
for repo in baseos appstream; do
  dnf reposync --repoid="${repo}" --download-path="${dest}" --download-metadata --newest-only
done
du -sh "${dest}"/*
```

*mirror.sh: copy the newest packages and their metadata for two Rocky Linux 9 repos onto an internal web server. Run it nightly from a systemd timer.*

```plaintext
11G	/srv/repos/rocky9/appstream
1.9G	/srv/repos/rocky9/baseos
```

---

## 8. Anaya's Builds, Fixed

Over two weeks Anaya rebuilt how the team used repositories, one step at a time.

1. **One key per repo:** every Dockerfile and server now stores vendor keys under `/etc/apt/keyrings` with a Signed-By line, and `apt-key` is gone.
2. **Fingerprints in code:** the build script compares each downloaded key with a fingerprint stored in Git, so a key change fails loudly with a clear message.
3. **A proxy inside the VPC:** a Nexus Repository instance proxies Ubuntu, Docker and the vendor repo. Private subnet servers and CI runners point only at it.
4. **Pinning:** third party repos can supply only their own packages, so nothing replaces OpenSSL or libc by surprise.
5. **Snapshots for releases:** release builds record the date of the package set, so an old image can be rebuilt with the same versions.

```plaintext
Types: deb
URIs: https://nexus.internal.example/repository/ubuntu-noble/
Suites: noble noble-updates noble-security
Components: main universe
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```

*The CI runners' ubuntu.sources: the URL changed, but the Ubuntu key still verifies every package through the proxy.*

> 💡 **What changed**
> 
> The packages were the same. What changed was where they came from and how they were trusted. Builds dropped from about 4 minutes to 90 seconds because downloads came from inside the VPC, private servers could install patches again, and the next vendor key rotation produced one clear failed check instead of three lost hours.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: signatures, not HTTPS, protect package integrity, so an HTTP mirror is still safe.
- Reality: a proxy or mirror does not weaken trust if clients keep the original vendor keys.
- Reality: Signed-By limits each key to one repository; apt-key trusted every key everywhere.
- Reality: higher apt pin numbers win, but lower dnf priority numbers win.

**❌ Cons**

- Myth: any repository on plain HTTP is unsafe to use.
- Myth: an internal mirror means you must trust packages blindly.
- Myth: apt-key and Signed-By are just two ways of doing the same thing.
- Myth: apt and dnf priorities work the same way.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding trusted=yes to silence a GPG error | Anyone on the path can inject packages | Fetch the new key and check its fingerprint |
| Setting gpgcheck=0 in a .repo file | Unsigned rpms install without question | Keep gpgcheck=1 and import the right gpgkey |
| curl \| apt-key add - | One vendor key can sign anything | Key file in /etc/apt/keyrings plus Signed-By |
| Mixing releases, such as Debian 12 and 13 sources | Broken dependencies and half upgraded systems | Keep all sources on one release |
| Adding random PPAs or repos on servers | Core libraries get replaced | Pin third party repos to their own packages |
| Hardcoding the codename in scripts | Scripts break after a release upgrade | Read VERSION_CODENAME from /etc/os-release |

---

## 10. Interview Questions on This Topic

Repository questions often come in the middle of Docker, CI or security rounds, because that is where they cause pain.

| Question | What a strong answer includes |
|---|---|
| How does apt know a package is genuine? | Signed InRelease, hash chain to Packages and each .deb, key from Signed-By |
| Why is apt-key deprecated? | Global trust for every key; replaced by per repo keyrings and Signed-By |
| How do you install packages on servers with no internet? | Proxy cache like Nexus or Artifactory, or a full mirror with reposync |
| How do you stop a vendor repo replacing system packages? | apt pin priorities, or dnf priority and includepkgs |
| How do you rebuild an image with last month's packages? | Snapshots of the archive or a dated internal mirror |

#### A weak answer and a strong one

> A repository is a place where packages are stored. You add it to sources.list and run apt update.

> A repository is packages plus a signed index. apt verifies InRelease with the key named in Signed-By, then checks hashes down to each .deb, so even HTTP mirrors are safe. I add vendor repos with a key file in /etc/apt/keyrings and a deb822 source, pin them to their own packages, and in private networks I point servers at a Nexus proxy while keeping the original vendor keys.

The strong answer explains trust, shows a safe way to add a repo, and covers the private network case that every real company has.

---

## 11. Try This Today

About 30 minutes on any free Ubuntu environment, such as WSL, Multipass, a free tier EC2 instance or `docker run -it ubuntu:24.04 bash`.

- **Read your sources:** open `/etc/apt/sources.list.d/ubuntu.sources` and name each suite and component.
- **Look inside:** open `/var/lib/apt/lists/` after `apt update` and find the InRelease and Packages files.
- **Add a repo the right way:** follow the Docker steps above, check the fingerprint with `gpg --show-keys`, and run `apt-cache policy docker-ce`.
- **Break it on purpose:** rename the key file, run `apt update`, read the NO_PUBKEY error, then put the key back.
- **Pin it:** add the preferences file from section 6 and compare `apt-cache policy containerd.io` before and after.

---

## 12. Key Takeaways

- A repository is packages plus a signed index; apt and dnf trust the signature, then follow a chain of hashes.
- Ubuntu 24.04 uses deb822 .sources files; the RHEL family uses .repo files in /etc/yum.repos.d.
- Add vendor repos with one key file each and Signed-By; never use trusted=yes or gpgcheck=0 to get past an error.
- Pin priorities and dnf priority settings decide which repo wins when two offer the same package.
- Proxies, mirrors and snapshots make installs work in private networks and make old builds repeatable.
- Next up is **Installing Packages**, which goes deep into installing from repos, local files and specific versions, and checking that an install really worked.
