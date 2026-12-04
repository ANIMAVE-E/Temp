# Installing the .NET SDK

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-installing-the-dotnet-sdk

Before you write any C# you need the .NET SDK on your machine. The SDK gives you one command called `dotnet` that creates and builds and runs and tests every kind of .NET project. Installing it takes about five minutes on Windows or macOS or Linux.

![The .NET SDK contains the dotnet CLI and the Roslyn compiler and project templates and it also includes the .NET runtime with the CLR and base class library](../images/csharp-installing-the-dotnet-sdk/overview.png)

*What the SDK contains compared with the runtime*

This lesson shows the difference between the SDK and the runtime and how to install the SDK on each operating system. You will check the install and create and run a tiny project to prove everything works.

---

## 1. Why You Need the SDK

Running a .NET app and building one need different downloads.

### 1.1 A story from Adilabad

> 💡 **Step by Step**
> 
> - Sravani teaches a weekend coding batch at a computer centre in Adilabad.
> - On the first Saturday her student Raghav installed only the .NET runtime from a download page.
> - His terminal said that no SDK was found when he tried to create a project.
> - Sravani had him install the SDK instead and his first program ran within two minutes.

### 1.2 SDK and runtime

The runtime only runs apps that someone already built. The SDK contains the runtime plus the compiler and the CLI and project templates. Developers install the SDK. Servers that only run finished apps can install just the runtime.

> 💡 **Think of It Like This**
> 
> Think of a cooking gas connection at home. A family that only eats food needs the dining table. The cook needs the stove and the gas cylinder and the utensils.
> 
> **The runtime is the dining table where a finished app is served. The SDK is the full kitchen with the stove that builds the app. A developer is the cook so a developer always needs the kitchen.**

---

## 2. Install on Your System

Pick the method for your operating system. Choose the latest LTS version which is .NET 10 at the time of writing.

| System | How to install |
|---|---|
| Windows | Run winget install Microsoft.DotNet.SDK.10 or use the installer from dotnet.microsoft.com |
| macOS | Download the pkg installer for Apple silicon or Intel from dotnet.microsoft.com |
| Linux | Use your distro package or the official dotnet install script |
| Any system | Visual Studio on Windows installs an SDK for you |

### 2.1 Windows

Open PowerShell and run one winget command.

```bash
winget install Microsoft.DotNet.SDK.10
```

### 2.2 macOS

Download the installer package that matches your chip and open it. It places the SDK in /usr/local/share/dotnet and adds dotnet to your PATH.

### 2.3 Linux

Many distros ship a dotnet SDK package. You can also use the official script which installs into your home folder.

```bash
curl -sSL https://dot.net/v1/dotnet-install.sh -o dotnet-install.sh
bash dotnet-install.sh --channel 10.0
export PATH="$HOME/.dotnet:$PATH"
```

Add the export line to your shell profile so the PATH change stays after you close the terminal.

---

## 3. Check the Install

Close the terminal and open a fresh one so it sees the new PATH.

```bash
dotnet --version
dotnet --list-sdks
```

The first command prints the SDK version that will be used. The second lists every SDK on the machine. Your numbers may differ a little from the sample below.

```plaintext
10.0.100
10.0.100 [/usr/local/share/dotnet/sdk]
```

Run `dotnet --info` when you need full details such as the operating system and the installed runtimes.

---

## 4. Create and Run a First Project

A short loop proves the SDK works from start to finish.

![Install the SDK then check the version then dotnet new console makes a project and dotnet run builds and starts it printing Hello World or showing a compile error to fix](../images/csharp-installing-the-dotnet-sdk/steps.png)

*From install to the first output*

```bash
dotnet new console -o HelloApp
cd HelloApp
dotnet run
```

The template creates HelloApp.csproj and a Program.cs file that holds this line. The template also adds one comment line at the top that you can safely drop.

```csharp
Console.WriteLine("Hello, World!");
```

`dotnet run` restores packages and compiles the project and then starts it. You see this output.

```plaintext
Hello, World!
```

1. `dotnet new console` copies the console template into a fresh folder.
2. The `-o HelloApp` option names both the folder and the project.
3. `dotnet run` builds into a bin folder and runs the result.
4. With .NET 10 or newer you can also skip the project and run a single file with `dotnet run app.cs`.

Try these changes yourself.

- Change the text inside the quotes and run the project again.
- Run `dotnet new list` to see every template the SDK knows.
- Run `dotnet build` and look inside the bin folder for HelloApp.dll.

---

## 5. Many SDKs on One Machine

You can install several SDK versions side by side and they do not clash.

![When you run a dotnet command it looks for global.json and uses the pinned SDK or else the newest installed SDK and errors if the pinned one is missing](../images/csharp-installing-the-dotnet-sdk/pick.png)

*How the dotnet command picks an SDK*

A global.json file pins a version for one repository so every teammate builds with the same SDK.

```json
{
  "sdk": {
    "version": "10.0.100"
  }
}
```

---

## 6. Common Mistakes

New learners lose time on these.

- Installing only the runtime and then trying to create a project.
- Running dotnet in an old terminal window that still has the old PATH.
- Mixing a Homebrew SDK and an installer SDK on a Mac so two dotnet commands fight.
- Pinning a version in global.json that nobody else has installed.

> **Golden Rule**
> 
> Install the SDK on any machine where you write code. Install only the runtime on machines that just run finished apps.

---

## 7. Interview Questions

These come up in screening rounds for .NET roles.

| Question | Answer |
|---|---|
| What is the difference between the SDK and the runtime? | The SDK builds apps and includes the runtime while the runtime only runs them |
| Which command shows the active SDK? | dotnet --version |
| How do you pin an SDK for a repo? | Add a global.json file with the sdk version |
| Can two SDK versions live on one machine? | Yes. They install side by side |

---

## 8. Quick Revision

Check these before moving on.

- Developers install the SDK and servers may install only the runtime.
- Use winget on Windows and the pkg installer on macOS.
- On Linux use a distro package or the install script.
- Check the setup with dotnet --version and dotnet --list-sdks.
- global.json pins an SDK version for a repository.

The next lesson **Your First C# Program** walks through a small program line by line.

