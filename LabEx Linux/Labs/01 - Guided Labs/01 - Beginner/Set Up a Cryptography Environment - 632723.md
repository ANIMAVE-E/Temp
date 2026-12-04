# Set Up a Cryptography Environment

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Lifecycle, Runtime Environment, Package Management, Package Updates, Package Repositories, TLS Security, Security Controls, Command Execution, Modules and Imports |
| Lab page | [https://labex.io/labs/linux-installing-cryptography-tools-and-environment-setup-632723](https://labex.io/labs/linux-installing-cryptography-tools-and-environment-setup-632723) |

> In this lab, you will learn how to set up a basic cryptography development environment on Ubuntu 22.04, including installing OpenSSL, Python, and the cryptography library.

## Steps

1. Introduction
2. Update Package List *(checked)*
3. Install OpenSSL *(checked)*
4. Install Python and pip *(checked)*
5. Install Cryptography Package *(checked)*
6. Verify Installation *(checked)*
7. Summary

---

## 1. Introduction

In this lab, you will set up a foundational environment for cryptographic development on an Ubuntu 22.04 system. A proper environment is crucial for both learning and implementing cryptographic principles securely. We will install two key components: OpenSSL, a robust and versatile command-line toolkit for general-purpose cryptography and secure communication, and the Python `cryptography` library, which provides high-level recipes and low-level interfaces to common cryptographic algorithms.

By the end of this lab, you will have a working environment ready for exploring encryption, hashing, digital signatures, and other cryptographic operations.

## 2. Update Package List

In this step, we will update the package list on our Ubuntu system. Before installing any new software, it's a best practice to synchronize the local package index with the central repositories. The `apt update` command downloads the package information from all configured sources, ensuring that we can install the latest available versions of software.

Note that this command does not upgrade any installed packages, it only refreshes the list of available packages.

Execute the following command in your terminal to update the package list. Since this operation modifies system-level package information, we need to use `sudo`.

```bash
sudo apt update
```

You will see output showing the package lists being fetched from the Ubuntu repositories. The output may vary slightly but will generally look like this:

```plaintext
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Get:2 http://archive.ubuntu.com/ubuntu jammy-updates InRelease [119 kB]
Get:3 http://security.ubuntu.com/ubuntu jammy-security InRelease [119 kB]
...
Fetched 3,334 kB in 2s (1,950 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
```

*This step is checked by the lab.*

## 3. Install OpenSSL

In this step, you will install OpenSSL. OpenSSL is a powerful and widely-used open-source toolkit for the Transport Layer Security (TLS) and Secure Sockets Layer (SSL) protocols. It also serves as a general-purpose cryptography library, providing a rich set of command-line tools for generating keys, creating certificates, encrypting/decrypting files, and more.

We will use the `apt install` command to install the `openssl` package. We'll also add the `-y` flag, which automatically confirms the installation, preventing the command from pausing to ask for your confirmation.

Run the following command in your terminal:

```bash
sudo apt install -y openssl
```

After the command completes, you will see output detailing the installation process, including the packages being installed and configured.

```plaintext
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
openssl is already the newest version (3.0.2-0ubuntu1.15).
0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded.
```

Your system may show that `openssl` is already installed, which is common on many base images. Running the command ensures it is present.

*This step is checked by the lab.*

## 4. Install Python and pip

In this step, we will ensure that Python and its package installer, `pip`, are installed. Python is a highly popular language for a wide range of applications, including cybersecurity and cryptography, due to its readability and extensive ecosystem of third-party libraries. `pip` is the standard tool for installing and managing these Python packages.

While the LabEx environment comes with Python pre-installed, running this command ensures that both `python3` and `python3-pip` are correctly installed and managed by the system's package manager.

Execute the following command to install both packages. Again, we use `-y` to proceed without interactive prompts.

```bash
sudo apt install -y python3 python3-pip
```

The output will confirm that the packages are being installed or are already at their newest version.

```plaintext
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
python3 is already the newest version (3.10.6-1~22.04).
python3-pip is already the newest version (22.0.2+dfsg-1ubuntu0.4).
0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded.
```

*This step is checked by the lab.*

## 5. Install Cryptography Package

In this step, you will install the `cryptography` package for Python. This is a modern, high-level library that provides a simple and safe way to use cryptographic algorithms. It is often referred to as "cryptography for humans" because it abstracts away many of the complex and error-prone details of low-level cryptographic APIs. It is actively developed and recommended for most Python applications that require cryptography.

We will use `pip`, the Python package installer we just verified, to download and install the `cryptography` library from the Python Package Index (PyPI).

Run the following command in your terminal:

```bash
pip install -U cryptography
```

You will see output from `pip` as it downloads and installs the package and its dependencies. `-U` flag is used to update the package to the latest version.

```plaintext
Successfully installed cffi-2.0.0 cryptography-46.0.3 typing-extensions-4.15.0
```

*This step is checked by the lab.*

## 6. Verify Installation

In this final step, we will verify that all the tools we've installed are working correctly. This is an important check to ensure our environment is properly configured before we start using it for development.

First, let's check the `openssl` command-line tool. Running it with the `version` argument will print its version information, confirming that the system can find and execute it.

```bash
openssl version
```

The output should display the installed version of OpenSSL.

```plaintext
OpenSSL 3.0.2 15 Mar 2022 (Library: OpenSSL 3.0.2 15 Mar 2022)
```

Next, let's verify that the Python `cryptography` library is correctly installed and can be imported by the Python interpreter. We can do this with a simple one-line command using the `-c` flag, which executes a string of code.

```bash
python -c "import cryptography"
```

If this command runs without producing any output, it means the import was successful. If there were an issue with the installation, Python would have printed an `ImportError` traceback. No output is a sign of success in this case.

With these two checks passed, your cryptography development environment is ready.

*This step is checked by the lab.*

## 7. Summary

Congratulations on completing this lab! You have successfully set up a basic but powerful environment for cryptographic development on Ubuntu.

In this lab, you have learned how to:

- Update your system's package lists using `apt update`.
- Install the essential `openssl` command-line toolkit.
- Install `python3` and its package manager, `pip`.
- Use `pip` to install the high-level `cryptography` Python library.
- Verify that all components are installed and accessible.

This environment provides the foundation you need to start exploring and implementing various cryptographic concepts, from simple hashing and encryption with OpenSSL to building complex secure applications in Python.

