# Compression with gzip and tar

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Data Compression, Directory Listing, File Metadata, Directory Creation |
| Lab page | [https://labex.io/labs/compression-with-gzip-and-tar-636475](https://labex.io/labs/compression-with-gzip-and-tar-636475) |

> In this lab, you will learn how to compress files using gzip and tar in Linux. You will create compressed archives, compare file sizes to understand compression efficiency, and decompress files to restore original data.

## Steps

1. Introduction
2. Create a Compressed Archive *(checked)*
3. Compare Size: .tar vs .tar.gz *(checked)*
4. Decompress the File *(checked)*
5. Summary

---

## 1. Introduction

In the previous lab, you learned how to pack files into a single archive using `tar`. That solves the "many files become one file" problem, but it does not automatically make the archive smaller. This is where **compression** comes in.

In Linux, `tar` and `gzip` are often used together, but they do different jobs:

- `tar` bundles many files into one.
- `gzip` shrinks that bundle to save disk space.

This separation is worth understanding because beginners often think `.tar.gz` is one magical format. In reality, it is usually a tar archive that has then been compressed with gzip.

In this lab, you will combine these two tools to create compressed archives ending in `.tar.gz`. You will see firsthand how much space you can save and learn how to unpack them correctly.

## 2. Create a Compressed Archive

In this step, you will create a compressed archive of a directory containing configuration files.

First, let's look at the files we are about to compress. Navigate to the project directory and list the contents:

```bash
cd ~/project
ls -l config_files
```

You should see several configuration files. These text files are perfect for compression because they contain repetitive data, which `gzip` handles very efficiently.

This is a useful theory point: compression works by finding patterns and repetition. Plain text, logs, and configuration files usually compress well, while already compressed formats such as JPEG, MP4, or ZIP often shrink very little.

To create a compressed archive, we use the `tar` command with a special ingredient: the `-z` flag. This flag tells `tar` to filter the archive through `gzip` compression.

The full command uses a combination of flags that can be remembered with the mnemonic **czvf**:

- **c**: **C**reate a new archive.
- **z**: Use g**Z**ip compression.
- **v**: **V**erbose (show the progress).
- **f**: **F**ile (specify the filename).

Run the following command to create a compressed file named `config.tar.gz`. Note that the standard extension for gzip-compressed tar files is `.tar.gz` or `.tgz`.

```bash
tar -czvf config.tar.gz config_files
```

You will see a list of files scrolling by as they are added to the archive. Once the command finishes, verify that your new vacuum-sealed file exists:

```bash
ls -l config.tar.gz
```

You have successfully created a compressed tarball! This single file contains the entire `config_files` directory and its contents, shrunk down significantly.

The `-z` flag is doing two jobs in sequence behind the scenes: first `tar` creates the archive stream, then `gzip` compresses that stream. Understanding that sequence makes later troubleshooting much easier.

*This step is checked by the lab.*

## 3. Compare Size: .tar vs .tar.gz

In this step, we will run an experiment. We will create a standard, uncompressed archive of the same files and compare its size to the compressed version. This will demonstrate just how effective compression is.

The `tar` command creates uncompressed archives by default if you simply omit the `-z` flag. This is like packing the clothes loosely in the box without vacuum sealing them. This is useful when speed is more important than space, or if the files are already compressed (like JPEG images or MP4 videos).

This tradeoff between speed and size appears often in operations work. Sometimes fast packaging matters more than disk savings, and sometimes minimizing transfer size matters more than CPU time.

Create an uncompressed archive named `config.tar`:

```bash
tar -cvf config.tar config_files
```

Notice that we used `-cvf` instead of `-czvf`. We simply dropped the `z`.

Now, let's compare the sizes. We will use the `ls` command with the `-h` (human-readable) flag to see the sizes in easier-to-read units (like KB or MB):

```bash
ls -lh config.tar config.tar.gz
```

Look closely at the file sizes. You should see that `config.tar.gz` is significantly smaller than `config.tar`. Because our configuration files contained repetitive text, the compression algorithm was able to shrink them down dramatically!

*This step is checked by the lab.*

## 4. Decompress the File

Finally, let's learn how to open our vacuum-sealed package. In this step, you will extract (decompress and unpack) the files from the `.tar.gz` archive.

Imagine you have transferred your `config.tar.gz` to a new server and need to restore the configuration. You cannot use the files while they are compressed; you must extract them first.

To extract a compressed archive, we use the `-x` (e**x**tract) flag. Since it is also compressed with gzip, we should ideally include the `-z` flag so `tar` knows to decompress it, although modern versions of `tar` can often detect this automatically.

It is still worth writing the explicit `-z` in beginner exercises because it reinforces the mental model: this file is both an archive and a compressed stream.

The full command is often remembered as **xzvf**:

- **x**: e**X**tract.
- **z**: Use g**Z**ip decompression.
- **v**: **V**erbose.
- **f**: **F**ile.

To avoid mixing these files with our current work, let's create a clean workspace called `restore`:

```bash
mkdir restore
```

Now, extract the archive into this new directory using the `-C` (change directory) option:

```bash
tar -xzvf config.tar.gz -C restore
```

The system will uncompress the data and then unpack the files into the `restore` folder. Verify your success by looking inside:

```bash
ls -R restore
```

You should see the original `config_files` directory restored to its original state.

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have mastered the basics of compression in Linux.

In this lab, you learned:

- **Compressing**: Using `tar -czvf` to create a space-saving "vacuum-sealed" archive (`.tar.gz`).
- **Comparing**: Seeing the difference in size between a raw bundle (`.tar`) and a compressed bundle (`.tar.gz`), proving the efficiency of clear text compression.
- **Decompressing**: Using `tar -xzvf` to restore your data from a compressed file.

You now have the power to save significant disk space and transfer files much faster. In the next lab, we will look at how to organize these backups with proper naming strategies!

