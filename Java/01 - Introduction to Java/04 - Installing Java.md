# Installing Java

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/installing-java

Before you can compile or run a single line of Java, you need a JDK installed on your machine, and its location known to your terminal.  
This topic walks through choosing a JDK build, installing it on Windows, macOS, and Linux, and the one step almost every beginner gets stuck on: setting up **PATH** correctly.

---

## 1. Which JDK Should You Actually Install?

Java itself is a specification. The actual installable software that implements it comes from several different vendors, and beginners are often surprised there is a choice to make at all.  
Almost all of them are built from the same underlying open source project, **OpenJDK**, so functionally they behave the same for learning purposes.

![OpenJDK is the shared open source base; Oracle JDK, Eclipse Temurin, Amazon Corretto and Microsoft Build of OpenJDK are all builds of it](images/installing-java/1784200314461-788816657.png)

*For this course, any of these is fine. Eclipse Temurin is a common free, fully open source default recommendation.*

| Distribution | Notes |
|---|---|
| Oracle JDK | Oracle's own build. Free for personal use and development, but has specific licensing terms for commercial production use. |
| Eclipse Temurin | Produced by the Adoptium project (formerly AdoptOpenJDK). Fully open source, no licensing ambiguity, a very common default choice. |
| Amazon Corretto | Amazon's free, production-ready OpenJDK build, commonly used for AWS-hosted applications. |

> **What to pick if you are just starting out**
>
> Install **Eclipse Temurin 21** (the latest LTS release at the time of writing). It is free, open source, and has no licensing questions to worry about while you are learning.

---

## 2. Installing on Windows

Download the Windows installer (.msi) for your chosen JDK distribution from its official site, then run it like any other Windows installer.

1. Download the **.msi** installer for your CPU architecture (almost always x64 on a modern PC).
2. Run the installer and click through the setup wizard, keeping the default installation path unless you have a specific reason to change it.
3. Most modern JDK installers for Windows offer a checkbox to **"Set JAVA_HOME"** and add it to PATH automatically. Leave that checked.
4. Open a fresh Command Prompt or PowerShell window (important: existing terminal windows will not see the update) and verify the install.

---

## 3. Installing on macOS

The simplest and most reliable path on macOS is the **Homebrew** package manager. If you do not have Homebrew yet, install it first from its official site, then install a JDK with a single command.

```bash
brew install --cask temurin
```

Homebrew installs the JDK and links it into macOS's standard Java location automatically, which is the main reason it is preferred over manually downloading a .pkg file, less manual PATH configuration is required.

---

## 4. Installing on Linux

Most Linux distributions ship OpenJDK packages directly through their own package manager, which is generally the easiest and most maintainable route.

```bash
# Debian / Ubuntu
sudo apt update
sudo apt install openjdk-21-jdk

# Fedora / RHEL
sudo dnf install java-21-openjdk-devel
```

Package-manager installs are convenient because future security updates arrive through your regular system update process, rather than requiring you to manually track a new download.

---

## 5. JAVA_HOME and PATH, Explained Properly

This is the single most common source of "command not found" confusion for beginners, so it is worth understanding rather than just copy-pasting a fix.  
**JAVA_HOME** is an environment variable that points to the folder where your JDK is installed. **PATH** is a separate environment variable, a list of folders your terminal searches, in order, whenever you type a command.

![JAVA_HOME points to the JDK install folder; its bin subfolder (containing java and javac) is added to PATH](images/installing-java/1784200319800-950422529.png)

*Nothing about java or javac is special to the terminal, it is just an executable file inside a folder that happens to be listed in PATH.*

![When you type java, your shell searches every folder in PATH in order until it finds a matching executable](images/installing-java/1784200318255-472069645.png)

*If the JDK's bin folder was never added to PATH, the shell searches every other folder, finds nothing, and reports "command not found", even though Java is technically installed on disk.*

This is exactly why installers offer to "add to PATH automatically", and why, if that step is skipped or fails, the JDK can be fully installed on your machine while your terminal still insists it does not exist.

---

## 6. Verifying Your Installation

Whichever OS you installed on, the verification step is identical: open a terminal and check both the runtime and the compiler report a version.

```bash
java -version
javac -version
```

![java -version either prints a real version number, meaning the JDK is correctly installed, or fails with command not found, meaning PATH needs fixing](images/installing-java/1784200321618-651905796.png)

*A version number confirms two things at once: the JDK is installed, and your terminal's PATH correctly points to it.*

> **A version mismatch is a real signal**
>
> If **java -version** and **javac -version** report different major versions, you likely have multiple JDKs installed and your PATH is picking them up inconsistently. Fix this before continuing, it will cause confusing errors later.

---

## 7. Handling Multiple Installed Versions

It is common, especially for working developers, to have more than one JDK version installed at the same time, one project might require Java 11, another Java 21.

![With two JDKs installed, the java command resolves to whichever one appears first in PATH order](images/installing-java/1784200323392-456174985.png)

*A dedicated version manager avoids manually editing PATH every time you switch projects.*

- **sdkman** (macOS/Linux): lets you install and switch between multiple JDK versions with a single command, per terminal session or per project.
- **jenv** (macOS/Linux): a lighter-weight tool focused specifically on switching the active Java version.
- On Windows, most developers simply keep one primary JDK on PATH and reference a second one by its full folder path when a specific project needs it.

---

## 8. Key Takeaways

- Any OpenJDK-based distribution (Oracle JDK, Temurin, Corretto) works fine for learning, they are all built from the same source.
- **JAVA_HOME** points to your JDK install folder; **PATH** must include its **bin** subfolder for the **java** and **javac** commands to be found from any terminal.
- "Command not found" almost always means PATH is misconfigured, not that Java failed to install.
- Always open a **new** terminal window after installing or changing environment variables, existing windows will not pick up the change automatically.
- Run **java -version** and **javac -version** together to confirm both the runtime and compiler agree on the same installed version.
