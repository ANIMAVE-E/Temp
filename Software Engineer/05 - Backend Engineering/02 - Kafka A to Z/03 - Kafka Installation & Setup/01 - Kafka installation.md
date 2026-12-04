# Kafka installation

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-kafka-installation

Every topic up to this point was pure theory, and theory only gets you so far with a piece of software you have never actually touched. This module changes that. By the end of this topic Kafka will be sitting on your own machine and actually running.

Installing Kafka is nowhere near as involved as its reputation suggests. There is no complicated installer wizard and no license to accept. It is closer to unzipping a folder than installing a traditional application.

Following along on your own machine as you read is genuinely worth doing here rather than treating this as a topic to skim. Every later topic in this module assumes you have a broker you can actually run commands against.

---

## 1. What Installing Kafka Actually Means

Kafka is not a native application compiled for your specific operating system the way a typical desktop program is. It is a set of Java programs distributed as a folder of scripts and jar files that any machine with a Java runtime can execute.

This is exactly why the same download works whether you are on a Mac a Windows machine or a Linux server. Java itself handles the differences between operating systems so Kafka's own code never has to.

Once you accept this, installing Kafka really just means two things. Getting a compatible Java runtime in place and getting Kafka's own folder of scripts onto your machine. Everything else in this topic is detail sitting on top of those two facts.

Keep that short summary in mind as a mental anchor. Every step from here on is really just one of those two things being carried out in careful, correct order.

---

## 2. Checking And Installing Java First

Kafka needs a Java runtime already present on the machine before anything else can happen. Modern Kafka versions expect Java 11 as a practical minimum with Java 17 being a common, comfortable choice on a fresh setup.

![A four step flow showing installing a Java runtime of JDK 11 or newer, downloading the Kafka binary release, extracting the archive, and ending with the Kafka folder ready to run](../images/kafka-a-to-z-kafka-installation/1788862169845-629803078.png)

*Only two real ingredients go into a working Kafka installation. A Java runtime and Kafka's own folder of scripts. Everything else follows from these two.*

Running java -version in a terminal is the fastest way to check what is already on a machine. Seeing a version number of 11 or higher means you can skip straight past this section entirely.

If nothing shows up or the version is too old, installing a fresh JDK through your operating system's usual package manager or a direct download from a trusted distribution is normal and quick, generally taking no longer than any other everyday software install.

---

## 3. Downloading Kafka The Right Way

The official Kafka downloads page is the only source worth trusting for the actual binary. Third party mirrors and random blog post links are not worth the risk when the real thing is one search away and free.

The download page usually offers a couple of build variants tied to different Scala versions since Kafka's own code is partly written in Scala. For nearly everyone this choice makes no practical difference and picking the newer listed Scala version is a perfectly safe default.

Picking the latest stable release rather than an old version is generally the right call for learning, since newer releases run in KRaft mode by default and skip the older ZooKeeper dependent setup entirely.

> **You are downloading a tgz file, not an installer**
> 
> The file you download is a compressed archive, typically ending in tgz, not an executable installer that walks you through steps. Extracting it is the entire installation. There is no separate setup program to run afterward.

---

## 4. What Is Actually Inside The Extracted Folder

Extracting the archive produces one folder, usually named after the Kafka and Scala version numbers, containing everything Kafka needs to run.

![The extracted Kafka folder containing a bin directory with shell scripts, a config directory with server.properties and related files, a libs directory holding Kafka and its dependencies, and a logs directory for broker logs](../images/kafka-a-to-z-kafka-installation/1788862170077-737337980.png)

*Four folders cover almost everything you will ever touch. The scripts you run, the configuration you edit, the libraries doing the real work, and the logs a running broker writes.*

bin holds every shell script you will actually run by hand, from starting a broker to creating a topic. config holds the property files controlling how a broker behaves, most importantly server.properties. libs holds the actual compiled code nobody edits directly, and logs is where a running broker writes its own operational log messages, not your topic data despite the similar sounding name.

That last point trips up almost everyone the first time. The logs folder here is about the broker's own diagnostic output. Your actual message data lives wherever log.dirs in server.properties points, which is a completely separate location by default.

---

## 5. The One Configuration File Worth Knowing Early

server.properties inside the config folder is the single file worth understanding before you ever start a broker for the first time. Nearly every setting mentioned across the last two modules eventually traces back to a line in this file.

- log.dirs points to where this broker actually stores its partition data on disk
- listeners decides which network address and port this broker accepts connections on
- node.id gives this broker its identity, the same broker id concept covered in the broker topic
- process.roles decides whether this process acts as a broker a controller or both in KRaft mode

A brand new install ships with sensible defaults for all of these that work fine for a single machine learning setup. Editing this file deliberately only becomes necessary once you want more than one broker or want data stored somewhere other than the default location.

---

## 6. Three Common Ways To Get Kafka Running

The tarball approach this topic has walked through so far is not the only path, and knowing the alternatives helps you recognize them when you see other people's setup instructions.

![Three branches for getting Kafka running, downloading the official tgz for full manual control, installing through a package manager for a quick setup on a personal machine, and running the official Docker image which is closest to how many teams run it in production](../images/kafka-a-to-z-kafka-installation/1788862170155-607439342.png)

*All three roads lead to the same running broker underneath. They differ only in how much of the setup work is handled for you automatically.*

A package manager install trades a little control for convenience, handling the Java dependency and file placement automatically, which is genuinely nice for a personal machine used purely for learning.

Running Kafka's official Docker image skips installing Java or extracting anything at all. You simply pull the image and start a container, at the cost of needing Docker itself already set up. Many real production teams also lean on containers for exactly this consistency.

This series continues using the plain tarball approach specifically because seeing every file and every command directly builds the strongest mental model, even though a package manager or Docker would get you to a running broker faster.

---

## 7. Formatting Storage For KRaft Mode

Modern Kafka running in KRaft mode needs one extra one time step before its very first start that older ZooKeeper dependent versions did not require, formatting its own storage directory with a unique cluster identifier.

![A three step sequence generating a cluster uuid, formatting the storage directory with that uuid, and then starting the Kafka server](../images/kafka-a-to-z-kafka-installation/1788862170206-431017552.png)

*This one time formatting step is what gives a brand new KRaft cluster its permanent identity before it ever accepts its first connection.*

The kafka-storage.sh script handles both parts of this. One command generates a fresh random uuid meant to identify this specific cluster, and a second command formats the configured log directory using that uuid, writing the initial metadata KRaft needs to operate.

Skipping this step entirely and trying to start a broker straight away on a brand new setup produces a clear error rather than a mysterious failure, so this is a hard requirement rather than an optional nicety.

This uuid becomes a permanent part of that cluster's identity from this point forward, which is part of why running the format command against an already used directory refuses to proceed without an explicit override.

> **This step only happens once per cluster, not once per restart**
> 
> Formatting storage is a one time action tied to the log directory's lifetime. A broker restarting normally afterward simply reads what was already formatted. Running the format command again against an already formatted directory is an error condition, not a routine maintenance step.

---

## 8. Starting The Broker For The First Time

With Java installed the archive extracted and storage formatted, starting the broker itself is a single command pointing at the kafka-server-start.sh script and the same server.properties file mentioned earlier.

The terminal window running this command stays occupied printing the broker's own startup log messages. Leaving that window open, or running the command in the background, is normal since the broker keeps running for as long as that process stays alive.

A clean startup ends with log lines indicating the broker has started and is ready to accept connections, at which point you have a genuinely functioning single node Kafka cluster running on your own machine.

It is worth pausing on that fact for a moment. Everything covered across the first two modules of this series, brokers, partitions, replication, the controller, is now running for real underneath a single terminal window on your own computer.

---

## 9. Confirming It Actually Worked

Watching startup logs scroll by is reassuring but not proof. The real test is asking the broker a simple question from a separate terminal window and seeing a sensible answer come back.

![A broker running on port 9092 answering a kafka-topics.sh list command with an empty list confirming it is alive](../images/kafka-a-to-z-kafka-installation/1788862170255-897510178.png)

*An empty list is exactly the right answer here. It proves the broker is listening and responding correctly, simply with no topics created yet.*

Running kafka-topics.sh with the list flag against the broker's address is the simplest possible health check. An empty response is a completely healthy result for a brand new broker that nobody has created a topic on yet.

Seeing a connection refused or timeout error here instead means something earlier in the process did not finish correctly, most commonly a mismatched listener address or a broker that has not actually finished starting up yet.

Getting comfortable with this exact check now pays off directly in the next few topics, since creating listing describing and deleting a topic through the CLI all start from this same basic bootstrap server connection.

---

## 10. Choosing Where To Actually Place The Folder

Where the extracted folder ends up living is entirely a matter of convention rather than a technical requirement, and different communities settle on slightly different habits worth knowing about.

A personal machine used purely for learning often just keeps the extracted folder sitting in a home directory alongside other downloads, which is completely fine and avoids needing elevated permissions for anything.

A shared server intended for longer term use more commonly places it under a system wide location such as /opt, making it visible and manageable for anyone with appropriate access rather than tied to one specific user's home folder.

Adding the bin folder to your shell's PATH environment variable is a small convenience worth doing once you are past the very first experiment, letting you type kafka-topics.sh directly from any directory instead of always typing the full path to it.

Neither choice is permanent or hard to change later. Moving the folder afterward is just a matter of moving files and updating any PATH entry or script that referenced the old location.

---

## 11. Resetting Or Removing A Local Installation Cleanly

Because Kafka lives entirely as ordinary files, cleaning it up completely is refreshingly simple compared to uninstalling a typical application with a scattered registry of settings.

Deleting the extracted Kafka folder removes the software itself. Separately deleting whatever directory log.dirs pointed to removes the actual stored topic data, and both need to happen for a truly clean slate.

> **A stale data directory is a common source of confusing test results**
> 
> Reformatting storage and starting a broker again while an old log.dirs directory from a previous cluster identity still exists on disk can produce confusing metadata mismatches. When genuinely starting fresh for a new experiment, clearing out the old data directory alongside reformatting avoids this entirely.

This same simplicity is exactly why spinning up a brand new throwaway Kafka install for a quick experiment costs almost nothing. Extract, format, start, and later just delete the whole folder without leaving anything meaningful behind on the system.

This is also a genuinely good habit to build early. Rather than fearing a fresh reinstall when something feels off, treating it as a cheap, fast reset tends to save far more time than trying to carefully diagnose a confusing local setup issue by hand.

---

## 12. Common Installation Mistakes

- Skipping the Java version check and hitting confusing startup errors that have nothing to do with Kafka itself
- Forgetting the one time storage format step on a brand new KRaft setup
- Editing server.properties while a broker from an old configuration is still running in the background
- Confusing the logs folder holding broker diagnostics with log.dirs holding actual topic data

Every one of these produces a confusing symptom that looks like a deeper Kafka problem the first time you hit it, when the actual fix is almost always small and mechanical once you know where to look.

Working through this list once, deliberately, before your first real attempt at starting a broker is a worthwhile few minutes that saves a lot of guessing later.

---

## 13. Quick Answers To The First Questions

#### 1. Do I need to install ZooKeeper separately to run modern Kafka

No. A fresh download running in KRaft mode, the default for current versions, needs no separate ZooKeeper installation at all. That older dependency was fully removed from the project as covered back in the cluster topic.

#### 2. Can I run Kafka on Windows

Yes, through a Windows specific set of batch scripts included in the same download, or by running Kafka inside a Linux environment such as WSL, which many Windows developers prefer for closer parity with how production servers actually run it.

#### 3. Does installing Kafka require root or administrator privileges

Not inherently. Extracting the archive and running it from a regular user's own folder works fine for learning. Only binding to a privileged low numbered network port would require elevated permissions, which the default configuration avoids entirely.

#### 4. How much disk space does a fresh installation need

The extracted software itself is a modest download, well under a gigabyte. The real disk usage that matters long term comes from whatever data your topics actually accumulate afterward, governed by the retention settings covered in the topic module.

#### 5. Can multiple versions of Kafka coexist on the same machine

Yes. Since each version simply lives in its own separate extracted folder with its own scripts, running different versions side by side for testing or comparison causes no conflict as long as their data directories and ports stay separate.

#### 6. Is a build script or compiler needed to install Kafka

No. The official download is already a compiled, ready to run binary distribution. Building Kafka from its own source code is possible for contributors to the project itself but is entirely unnecessary for ordinary use.

#### 7. What happens if I start two brokers pointing at the same log.dirs by accident

This produces file locking errors or corrupted metadata since two separate broker processes cannot safely share one data directory. Each broker needs its own distinct log.dirs, exactly as the multi broker setups from the cluster topic assumed.

#### 8. Does the Kafka download include example configuration for a multi broker setup

Yes, typically as extra sample property files inside the config folder showing how a second or third broker's configuration would differ, which the next topic in this module builds on directly for a local multi broker setup.

---

**Key Takeaways**

- Kafka installs as a plain folder of Java based scripts rather than a traditional native application, which is why the same download works across every major operating system.
- A compatible Java runtime, generally version 11 or newer, has to be in place before Kafka can run at all.
- The extracted folder's bin, config, libs, and logs directories cover nearly everything you will ever touch, with log.dirs inside server.properties, not the logs folder, holding your actual topic data.
- Modern KRaft mode requires one extra one time step before the first start, generating a cluster uuid and formatting the storage directory with it.
- A tarball install, a package manager install, and Docker all lead to the same running broker, differing only in how much setup work is handled automatically for you.
- Running kafka-topics.sh with the list flag against a freshly started broker is the simplest real proof it is alive, with an empty list being exactly the right answer before any topic exists.
- Because Kafka lives entirely as ordinary files, resetting or removing an installation is as simple as deleting the extracted folder and its data directory, making throwaway experiments genuinely cheap.

