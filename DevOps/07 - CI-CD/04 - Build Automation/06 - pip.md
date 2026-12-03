# pip

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pip

Kartik was the only DevOps minded engineer at a healthtech startup in Chennai. The main product was a FastAPI service that turned lab reports into patient friendly summaries for about 40 partner clinics. It ran as a Docker image on three servers, and the image was rebuilt from scratch on every merge to main. The requirements.txt file had nine lines, and most of them were just package names with no versions.

One Thursday evening a harmless change to an email template went out. Within two minutes all three containers were crash looping with `ValueError: numpy.dtype size changed, may indicate binary incompatibility`. Nobody had touched numpy. The fresh image build had simply pulled the newest numpy, which did not match the older pandas build the service pinned. Reports stopped for 47 minutes while Kartik rebuilt an old image by hand. The same week, the CTO pointed out that each image was 1.4 GB and every build took 9 minutes. Kartik decided to learn pip properly instead of treating it as a one line install step.

![Map of this topic. A black header node labelled pip points to six parts in a dashed box. pip and venv, install into isolation. pip in CI and Docker, cache and layer order. How install works, resolve, download and verify. Kartik's broken deploy, one unpinned package. Pinning and locking, pip-compile and hashes. Interview questions, what they really ask.](../images/ci-cd-pip/1796034045092-952901707.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What pip Actually Is

> 💡 **In one line**
> 
> pip is the standard package installer for Python that downloads packages, usually as prebuilt wheels from the Python Package Index (PyPI) or a company mirror, resolves the versions they need, and installs them into a Python environment, ideally a virtual environment per project.

pip ships with modern Python and is what nearly every tutorial, Dockerfile and CI job uses. It installs two kinds of files. A **wheel** (`.whl`) is a prebuilt package that installs in seconds. A **source distribution** (`.tar.gz`) must be built first, which may need a compiler and system headers and can take minutes.

For a DevOps engineer, pip is the build automation step for Python services, data jobs and Ansible itself. Reproducible pip installs mean reproducible images. Unpinned pip installs mean incidents like Kartik's.

---

## 2. pip and Virtual Environments

Always run pip inside a **virtual environment**, a folder with its own Python and its own `site-packages`. Each project gets its own versions without touching the system Python.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

*Create a venv in .venv, activate it, upgrade pip inside it, then install the project's packages. Calling pip as python -m pip guarantees it belongs to the active Python.*

On Ubuntu 24.04 and Debian 12, the system Python is marked as externally managed (PEP 668). Running pip outside a venv is refused, which protects tools the operating system depends on. On a fresh Ubuntu 24.04 server the error looks like this.

```plaintext
error: externally-managed-environment

× This environment is externally managed
╰─> To install Python packages system-wide, try apt install
    python3-xyz, where xyz is the package you are trying to
    install.
```

> **Note**
> 
> The fix is a venv, not `--break-system-packages`. That flag exists, but on a server it can break tools like apt helpers that rely on system Python packages.

---

## 3. How pip install Works

![What pip install -r does, top to bottom. It reads requirements.txt. The resolver, highlighted, picks versions that fit together. pip finds the files, first in its local cache, then on PyPI or a mirror. It verifies hashes when the file has them. Finally, in black, it installs into the site-packages folder of .venv.](../images/ci-cd-pip/1796034046663-498174346.png)

*The resolver is the step that decides which versions you actually get.*

The **resolver** reads every requirement and the requirements of those packages, then searches for a set of versions that satisfies all of them. If you write only `pandas`, the resolver picks the newest pandas that fits your Python, plus whatever numpy it allows. That is fine on your laptop today and dangerous in an image build next month.

| Specifier | Meaning | Safe for production? |
|---|---|---|
| pandas | Any version, newest wins | No, changes without warning |
| pandas>=2.0 | 2.0 or anything newer | No, a major bump can sneak in |
| pandas~=2.2.0 | 2.2.x only, at least 2.2.0 | Better, still floats on patches |
| pandas==2.2.3 | Exactly this version | Yes, if every dependency is pinned too |

Pinning only your direct packages is not enough. Kartik had pinned pandas, but numpy was a *transitive* dependency, pulled in by pandas, and it was left floating.

---

## 4. Pinning and Locking With pip-compile

The cleanest pattern is two files. You edit a short `requirements.in` with your direct needs, and the `pip-compile` tool from the pip-tools package generates a fully pinned `requirements.txt` with every transitive dependency.

```plaintext
fastapi
uvicorn
pandas
```

*requirements.in. Only the packages the code imports directly.*

```bash
python -m pip install pip-tools
pip-compile --generate-hashes requirements.in
```

*Resolves the whole tree and writes requirements.txt with exact versions and a sha256 hash for every file.*

Here is a trimmed view of the generated file without the hash lines, from Python 3.12. Your versions will be whatever is current when you compile.

```plaintext
fastapi==0.115.6
    # via -r requirements.in
numpy==2.2.1
    # via pandas
pandas==2.2.3
    # via -r requirements.in
pydantic==2.10.4
    # via fastapi
starlette==0.41.3
    # via fastapi
uvicorn==0.34.0
    # via -r requirements.in
```

Each `# via` comment says why a package is there. With `--generate-hashes`, pip later refuses any file whose hash does not match, so a tampered or swapped package fails the build instead of reaching production.

![The locking flow in two rows. First row: requirements.in lists direct needs only, pip-compile resolves the full tree, highlighted, and requirements.txt has every version pinned and hashed, highlighted. Second row: the CI job installs and runs tests, the Docker image does the same pinned install, and production, in black, runs exactly what was tested.](../images/ci-cd-pip/1796034047725-4306263.png)

*One locked file flows through CI, the image and production unchanged.*

---

## 5. Everyday pip Commands

| Command | What it does | Typical use |
|---|---|---|
| pip install -r requirements.txt | Installs everything in the file | Every build |
| pip freeze | Prints installed packages with exact versions | Quick snapshot of a venv |
| pip list --outdated | Shows packages with newer releases | Planning upgrades |
| pip check | Reports broken or conflicting requirements | A CI safety step |
| pip show pandas | Version, location and what it requires | Debugging an import |
| pip cache dir | Prints where downloads are cached | Setting up CI caching |
| pip install --no-cache-dir | Skips writing the download cache | Docker images |
| pip install -e . | Editable install of the current project | Local development |

#### Checking an environment

```bash
python -m pip check
```

*Run after installing. It exits with a non zero code if any installed package needs a version that is missing or wrong.*

On a healthy environment it prints `No broken requirements found.` If someone force installs a newer starlette than FastAPI allows, the output in that venv looks like this.

```plaintext
fastapi 0.115.6 has requirement starlette<0.42.0,>=0.40.0, but you have starlette 0.45.0.
```

Remember that `pip check` only knows the version ranges packages declare. Kartik's crash passed it, because the old pandas build never declared an upper limit on numpy. Only a locked file and real tests catch that kind of break.

---

## 6. pip in CI

The `actions/setup-python` action can cache pip's download cache, keyed on a hash of your requirements files. When they do not change, wheels come from the cache instead of PyPI.

```yaml
name: test
on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - name: Install
        run: python -m pip install -r requirements-dev.txt
      - name: Check dependencies
        run: python -m pip check
      - name: Test
        run: python -m pytest -q
```

*.github/workflows/test.yml. requirements-dev.txt starts with -r requirements.txt and adds test tools like pytest.*

> 💡 **Private packages and index safety**
> 
> Many companies host internal packages on a private index such as Nexus, Artifactory, AWS CodeArtifact or Azure Artifacts. Point pip at it with `--index-url` or the `PIP_INDEX_URL` variable from a CI secret. Be careful with `--extra-index-url`: pip treats all indexes as equal and picks the highest version, so a public package with the same name as your internal one can win. That is called dependency confusion, and hash pinning or a single proxying index stops it.

---

## 7. pip in a Dockerfile

Order matters. Copy the requirements file first and install, then copy the code. Docker reuses the install layer until requirements.txt changes.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
ENV PIP_DISABLE_PIP_VERSION_CHECK=1 PYTHONDONTWRITEBYTECODE=1
COPY requirements.txt .
RUN pip install --no-cache-dir --require-hashes -r requirements.txt
COPY . .
RUN useradd --uid 10001 --no-create-home app
USER 10001
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*The slim base, no pip cache in the layer and hash checked installs keep the image small and reproducible, and the app runs as a non root user. Inside the official image, pip already belongs to the image's own Python, so no venv is needed.*

- **--no-cache-dir:** pip's cache is useless inside a final image and can add hundreds of MB.
- **--require-hashes:** fails the build if any requirement lacks a hash or a downloaded file does not match.
- **Layer order:** a code change no longer reinstalls every package, which is where most of Kartik's 9 minutes went.

---

## 8. Kartik's Fix, Step by Step

1. **Write down intent:** moved the nine direct packages into `requirements.in`.
2. **Lock everything:** ran `pip-compile --generate-hashes` and committed the resulting requirements.txt with 38 pinned packages.
3. **Fix the image:** switched to `python:3.12-slim`, copied requirements first and installed with `--no-cache-dir --require-hashes`.
4. **Guard CI:** added `cache: pip` and a `pip check` step before tests.
5. **Upgrade on purpose:** a weekly job runs `pip-compile --upgrade` and opens a pull request, so new versions arrive through tests, not through a surprise rebuild.

The image shrank from 1.4 GB to about 390 MB, and builds that only changed code dropped from 9 minutes to under 2. When numpy shipped another release the following month, nothing happened in production. The upgrade pull request failed its tests, Kartik read the error over coffee, and fixed it calmly.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: pinning direct packages leaves transitive ones floating; lock the full tree.
- Reality: pip has a real dependency resolver and reports conflicts clearly.
- Reality: venvs are cheap, fast and the normal way to work, even on servers.
- Reality: plain pip with pip-tools is enough for most services; uv and Poetry are faster or richer options, not requirements.

**❌ Cons**

- Myth: pinning the packages I import is enough.
- Myth: pip just installs whatever and never checks compatibility.
- Myth: virtual environments are only for laptops.
- Myth: you must switch to a new tool to get reproducible installs.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unpinned requirements.txt | A rebuild pulls new versions and breaks | Lock the full tree with pip-compile |
| sudo pip install on a server | Breaks system tools or hits PEP 668 | Use a venv per project |
| Using pip freeze as the only lock | Dev tools and leftovers end up in production | Generate requirements.txt from requirements.in |
| Copying code before requirements in Docker | Every code change reinstalls everything | Copy requirements.txt, install, then copy code |
| Leaving the pip cache in images | Images grow by hundreds of MB | Use --no-cache-dir in Dockerfiles |
| Tokens inside requirements.txt URLs | Credentials land in Git history | Use PIP_INDEX_URL from CI secrets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use a virtual environment? | Isolation per project, PEP 668 on modern distros, no sudo pip |
| How do you make pip installs reproducible? | Lock the full tree, pip-compile, hashes, same file in CI and image |
| Wheel vs source distribution? | Prebuilt and fast vs built at install time, may need a compiler |
| How do you speed up pip in CI? | Cache pip downloads keyed on requirements, wheels, a nearby mirror |
| What is dependency confusion? | Public package beats internal name via extra index; use one proxy index and hashes |
| Why --no-cache-dir in Docker? | The cache is dead weight in the final layer |

#### A weak answer and a strong one

> pip installs Python packages. We put them in requirements.txt and run pip install in the Dockerfile.

> pip installs packages from PyPI or a private index into an environment, and I always use a venv. For reproducibility I keep direct needs in requirements.in and lock the whole tree with pip-compile and hashes, then install the same file in CI and the image with --require-hashes. After an unpinned numpy upgrade crashed our service, that change plus proper layer order cut our image from 1.4 GB to 390 MB and stopped surprise breakages.

The strong answer covers isolation, locking, security and a real outcome, which is what interviewers are listening for.

---

## 11. Try This Today

About 25 minutes, free, on any machine with Python 3.10 or newer.

- **Create a venv:** `python3 -m venv .venv` and activate it.
- **Write requirements.in:** add `requests` and `pandas`, then install pip-tools.
- **Lock it:** run `pip-compile --generate-hashes requirements.in` and count the pinned packages.
- **Install strictly:** run `python -m pip install --require-hashes -r requirements.txt`, then `python -m pip check`.
- **Break it on purpose:** change one hash by a character and install again in a new venv to watch pip refuse it.

---

## 12. Key Takeaways

- pip installs Python packages, preferably wheels, into an environment; always use a venv.
- The resolver picks versions, so anything not pinned can change on the next build.
- Lock the full dependency tree with pip-compile and hashes, and install it with --require-hashes.
- In CI cache pip downloads; in Docker copy requirements first and use --no-cache-dir.
- Use one trusted index and treat --extra-index-url with care to avoid dependency confusion.
- Next up is **Go Modules**, which shows how Go pins every dependency with go.mod and go.sum and why Go builds are so reproducible by default.
