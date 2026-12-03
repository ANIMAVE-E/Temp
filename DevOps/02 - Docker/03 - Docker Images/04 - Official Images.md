# Official Images

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-official-images

Nitya was the only DevOps engineer at an edtech company in Pune with about 2 lakh students on its app. A large private bank wanted to sell the company's courses to its customers, but first the bank's security team asked for a container scan report. Nitya ran a scanner over the 14 service images in production and the result was ugly: 412 known vulnerabilities, 37 of them rated critical.

Digging in, Nitya found the cause in the very first line of most Dockerfiles. Over the years developers had copied base images from blog posts and random Docker Hub accounts: `somedev/python3`, `quickbuilds/node-alpine`, an old `ubuntu` image nobody had rebuilt in three years. Two of those accounts had not pushed an update since 2022. The bank meeting was in 10 days, and rewriting every service was not an option. What Nitya needed was a trusted, maintained starting point, and Docker Hub already has one.

![Map of this topic. A black header node reads Official Images and points to a dashed box with six parts in two rows. Top row: what they are, curated Docker Hub repos, in yellow; who builds them, review, build and rebuild; the library namespace, how names expand. Bottom row: tags and variants, slim, alpine and full, in yellow; pinning safely, versions and digests; interview questions, what they really ask, in grey.](../images/docker-official-images/1796022449139-790542422.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Official Image Actually Is

> 💡 **In one line**
> 
> Docker Official Images are a small, curated set of Docker Hub repositories, such as nginx, python, node, postgres and ubuntu, whose Dockerfiles are public, reviewed by a dedicated Docker team, built on Docker's infrastructure and rebuilt regularly for updates and security fixes.

Anyone can create an account on Docker Hub and push an image called `python-best`. Nobody reviews it, nobody promises to update it, and nobody checks what is inside. Official Images are the opposite. They carry the **Docker Official Image** badge on Docker Hub and live under a special namespace called `library`.

There are only a couple of hundred of them, and they cover the building blocks most teams need: operating systems like `ubuntu`, `debian` and `alpine`, language runtimes like `python`, `node`, `golang` and `eclipse-temurin` for Java, and servers like `nginx`, `redis`, `postgres` and `mysql`.

> An official image is not magic. It is a well maintained starting point, and you still own everything you add on top of it.

---

## 2. Who Builds Them and How

The whole process is public on GitHub, in the `docker-library/official-images` repository. Each image has a small definition file there listing its tags, the Git commit to build from and the CPU architectures it supports.

![Flow in three rows of two steps. First row: upstream maintainers write the Dockerfile, then open a pull request to the official-images repo. Second row: Docker's library team reviews it, highlighted in yellow, then the image is built for every supported CPU type. Third row: it is published under docker.io/library, shown in black, then rebuilt on base or security fixes, highlighted in yellow.](../images/docker-official-images/1796022449941-142041660.png)

*Every official image goes through the same public review, build and rebuild cycle.*

- **Upstream maintainers:** often the people behind the software itself, or long time community maintainers, write and update the Dockerfile in their own repository.
- **Review:** a dedicated Docker team checks each change against published rules: clear documentation, a proper entrypoint, verified downloads with checksums or signatures, and a commitment to keep it updated.
- **Build:** Docker's build system produces the image for each supported architecture, such as linux/amd64 and linux/arm64, and joins them into one multi platform image.
- **Rebuild:** when a base image like Debian gets a security update, every official image built on it is rebuilt, so a fresh pull of the same tag gives you patched packages.

That last point is the one that saved Nitya. The community images in production were frozen in time. An official tag such as `python:3.13-slim` keeps receiving rebuilt layers as long as that line is supported.

---

## 3. The library Namespace and How Names Expand

Every image name has up to three parts: a registry, a namespace and a repository. When you leave out the registry, Docker assumes `docker.io`. When you also leave out the namespace, Docker assumes `library`, which is the namespace reserved for official images.

```bash
docker pull nginx
docker pull docker.io/library/nginx:latest
```

*Both commands pull exactly the same image. The first is shorthand for the second.*

On a laptop with Docker Desktop, the first pull prints something like this; digests change with every rebuild.

```plaintext
Using default tag: latest
latest: Pulling from library/nginx
7cf63256a31a: Pull complete
bf9acace214a: Pull complete
513c3649bb14: Pull complete
d014f92d532d: Pull complete
9dd21ad5a4a6: Pull complete
943ea0f0c2e4: Pull complete
103f50cb3e9f: Pull complete
Digest: sha256:3f8c2a6e1b7d94c05e2f6a8d1c3b9e7f40a5d2c8b6e1f39a7c4d0b2e5f8a1c63
Status: Downloaded newer image for nginx:latest
docker.io/library/nginx:latest
```

Look at the line `Pulling from library/nginx`. That word `library` is your quick proof that you got the official image. A name like `someuser/nginx` is a community image owned by the account `someuser`, however official the name sounds. On the Docker Hub website, official images also have short URLs like `hub.docker.com/_/nginx`, where the underscore stands for the library namespace.

> **Note**
> 
> Only the official images programme can publish into the library namespace. A personal or company account cannot push there, which is exactly why the namespace works as a trust signal in scripts and reviews.

---

## 4. Finding and Checking an Official Image

You can filter search results from the command line so only official images appear.

```bash
docker search --filter is-official=true --limit 5 postgres
```

*`--filter is-official=true` hides every community image.*

```plaintext
NAME       DESCRIPTION                                     STARS     OFFICIAL
postgres   The PostgreSQL object-relational database sy…   14520     [OK]
```

Docker Hub shows a few different trust badges, and they mean different things.

| Badge or type | Who publishes it | Example | What it tells you |
|---|---|---|---|
| Docker Official Image | Upstream or community maintainers, reviewed by Docker | nginx, python, postgres | Public Dockerfile, reviewed, rebuilt for updates |
| Verified Publisher | A commercial company verified by Docker | grafana/grafana | The company really owns the namespace |
| Sponsored OSS | An open source project in Docker's sponsored programme | Many open source tools | A real open source project publishes it |
| No badge | Any Docker Hub account | somedev/python3 | Nothing at all; read the Dockerfile yourself |

Before using any official image, open its Docker Hub page and read three things: the list of *Supported tags* with links to each Dockerfile, the *How to use this image* section with its environment variables, and the *Image Variants* section that explains slim and alpine.

---

## 5. Tags and Variants You Will Actually Use

One official repository usually offers many tags. The tag tells you the software version and the flavour of the base underneath it.

| Tag pattern | Built on | Good for | Watch out for |
|---|---|---|---|
| python:3.13 | Full Debian with build tools | Compiling native packages | Large, around 1 GB |
| python:3.13-slim | Minimal Debian | Most production services | Some build tools are missing |
| python:3.13-alpine | Alpine Linux with musl libc | Very small images | Some wheels and glibc tools misbehave |
| node:22-bookworm-slim | Named Debian release | Repeatable builds | Upgrade the release name on purpose |
| latest | Whatever the maintainers pick now | Quick experiments only | Changes under you without warning |

```bash
docker pull python:3.13
docker pull python:3.13-slim
docker pull python:3.13-alpine
docker image ls python --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

*Pull three variants of the same Python version and compare their sizes.*

On Docker Desktop the sizes look roughly like this; they move a little with every rebuild.

```plaintext
REPOSITORY   TAG           SIZE
python       3.13-alpine   61.4MB
python       3.13-slim     152MB
python       3.13          1.12GB
```

The full image is about seven times bigger than slim. Every extra package is also extra attack surface, which is why scanners flag far fewer problems on slim and alpine variants.

---

## 6. Pinning: Tags Versus Digests

A tag like `python:3.13-slim` is a moving pointer. Each rebuild points it at a new image. That is good for security patches, but it means two builds a week apart can get different bytes. A **digest** is the sha256 hash of one exact image, and it never changes.

```bash
docker buildx imagetools inspect python:3.13-slim
```

*Shows the multi platform index behind a tag and the digest for each architecture.*

The output below is trimmed to two platforms; your digests will differ.

```plaintext
Name:      docker.io/library/python:3.13-slim
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:9b2e4c71d8a05f3e6b1c7a29d4e8f0b3c5a17e62d9f4b80a1c3e5d7f92b6a048

Manifests:
  Name:      docker.io/library/python:3.13-slim@sha256:41c7e0a9b3d25f68e1a4c9b07d3f2e85a6c1b94d0e7f3a25c8b6d1e4f09a7c32
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/amd64

  Name:      docker.io/library/python:3.13-slim@sha256:d6a1f38c0e9b47a2c5e81f4d6b3a90c7e2f5d18b4a6c03e9f7b2d5a1c8e46f90
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/arm64/v8
```

Pin the top level index digest, not one of the per platform ones, so the same line still works on an Intel server and an ARM Graviton instance. Keep the tag in the line too, so a human can read which version it is.

```dockerfile
FROM python:3.13-slim@sha256:9b2e4c71d8a05f3e6b1c7a29d4e8f0b3c5a17e62d9f4b80a1c3e5d7f92b6a048

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

RUN useradd --create-home --uid 10001 appuser
USER 10001

EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
```

*A Python service on an official slim image, pinned by digest and running as a non root user.*

Docker ignores the tag part when a digest is present, so the digest wins. Then a tool such as Dependabot or Renovate opens a pull request whenever the official image is rebuilt, and you get patched layers on purpose instead of by surprise.

---

## 7. Nitya's Fix, Step by Step

With 10 days to the bank meeting, Nitya used the decision below for every one of the 14 services.

![Decision flow from top to bottom. A black node reads need a base image for a new service. It leads to a yellow question: does an official image exist for it? If yes, pick a variant, slim or alpine. If no, use a Verified Publisher or the vendor's own registry. Both paths lead to a yellow node, pin it with a version tag plus digest, which leads to a black final node, scan and rebuild on a fixed schedule.](../images/docker-official-images/1796022450624-673613221.png)

*The same short decision covers almost every base image choice.*

1. **List every base image:** `grep -h '^FROM' */Dockerfile | sort | uniq -c` showed 9 different bases across 14 services.
2. **Replace community bases:** `somedev/python3` became `python:3.13-slim` and `quickbuilds/node-alpine` became `node:22-alpine`.
3. **Pin by digest:** each `FROM` line got its tag plus the index digest from `docker buildx imagetools inspect`.
4. **Run as non root:** a fixed UID user in every Dockerfile, as in the example above.
5. **Scan in CI:** the pipeline ran `docker scout cves` on each new image and failed on critical findings.
6. **Rebuild weekly:** Renovate bumped the digests, so patched official layers arrived every Monday.

The next scan showed 412 vulnerabilities down to 23, with zero critical. The average image also shrank from 940 MB to 210 MB, which cut deploy time on their 6 node cluster from about 9 minutes to under 3.

> 💡 **What changed**
> 
> The application code barely moved. Nitya changed the first line of each Dockerfile from an unknown, frozen image to a reviewed, regularly rebuilt one, and then made the updates arrive on a schedule instead of never.

---

## 8. Common Myths

**✅ Pros**

- Reality: official images still contain known CVEs at times, so you scan and rebuild them like anything else.
- Reality: Docker reviews and builds them, but upstream or community maintainers usually write the Dockerfiles.
- Reality: a tag is a moving pointer, and only a digest locks the exact bytes.
- Reality: slim and alpine official variants are often the better production choice than the full tag.

**❌ Cons**

- Myth: an official image has zero vulnerabilities, so scanning is pointless.
- Myth: Docker employees write every official Dockerfile themselves.
- Myth: python:3.13-slim is the same image forever.
- Myth: the default full tag is always the safest because it is official.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using an image because its name says official | someuser/official-node is just a community image | Check for library in the pull output or the _ in the Hub URL |
| Building on latest | A rebuild silently changes OS or version | Use a version tag, ideally plus a digest |
| Pinning a digest and never updating | You keep old CVEs for months | Let Renovate or Dependabot bump digests |
| Picking alpine for every Python app | Native wheels fail or builds get slow | Start with slim; use alpine when you have tested it |
| Running as root inside the container | A bug gives an attacker root in the container | Add a USER line with a fixed UID |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you think about supply chain security, not just whether you can write a Dockerfile.

| Question | What a strong answer includes |
|---|---|
| What is a Docker Official Image? | Curated repo, public Dockerfile, Docker review, regular rebuilds, library namespace |
| How do you know an image is official? | Badge on Hub, library namespace, hub.docker.com/_/name URL |
| Official image vs Verified Publisher? | Reviewed programme vs a verified company publishing its own images |
| Tag or digest in production? | Tag for readability, digest for exact bytes, automated bumps for patches |
| Slim or alpine? | Size vs compatibility, musl vs glibc, test before switching |

#### A weak answer and a strong one

> Official images are the safe ones on Docker Hub, so I always use them and do not need to worry about security.

> Official images are a curated set under the library namespace. Their Dockerfiles are public, a Docker team reviews changes, and they are rebuilt when the base OS gets patches. I still pin them by digest, scan every build and let Renovate bump the digest weekly. On my last project that took us from 412 findings to 23.

The strong answer explains the mechanism, admits official does not mean flawless, and shows a working update process with a real result.

---

## 11. Try This Today

Everything here is free and needs only Docker Desktop or Docker Engine on any machine.

- **Search:** run `docker search --filter is-official=true redis` and open the Docker Hub page it points to.
- **Compare variants:** pull `node:22`, `node:22-slim` and `node:22-alpine` and compare sizes with `docker image ls node`.
- **Find the digest:** run `docker buildx imagetools inspect node:22-slim` and copy the top level digest.
- **Pin it:** write a two line Dockerfile with `FROM node:22-slim@sha256:...` and `CMD ["node", "--version"]`, then build and run it.
- **Read the source:** open the docker-library/official-images repository on GitHub and find the definition file for node.

---

## 12. Key Takeaways

- Official Images are a small, reviewed set of Docker Hub repositories with public Dockerfiles and regular rebuilds.
- They live under the library namespace, so nginx really means docker.io/library/nginx.
- Verified Publisher and Sponsored OSS badges mean different things from the official badge.
- Pick slim or alpine variants for production and avoid latest.
- Pin by tag plus digest and automate digest updates, so patches arrive on schedule.
- Next up is **Pull Image**, which shows exactly what docker pull does with layers, platforms and digests when it downloads an image.
