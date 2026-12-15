<p align="center">
  <img src="screens/logo.png" alt="macSCP Logo" width="200"/>
</p>

<h1 align="center">macSCP</h1>

<p align="center">
  <a href="#installation">Installation</a> •
  <a href="#using-macscp">Using macSCP</a> •
  <a href="#screenshots">Screenshots</a>
</p>

macSCP is a free macOS app for managing files on your Mac, SFTP servers, Amazon S3, and S3-compatible services. Open two folders side by side to drag files between them, even when the folders are on different servers.

You can also edit text files in place, open an SSH terminal in the current remote folder, and organize saved connections into folders.

## Installation

macSCP requires macOS 15 (Sequoia) or later.

1. Download the latest [macSCP disk image (.dmg)](https://github.com/native-macos-apps/macSCP/releases/latest).
2. Open the disk image and drag **macSCP** into **Applications**.
3. Open **macSCP** from **Applications**.

## Using macSCP

### Connect to a server

By default, the left pane shows your home folder and the right pane shows **Servers**.

1. Click **+** or press **⌘N** to add a connection.
2. Name the connection and choose **SFTP** or **S3**.
   - **SFTP** — Enter the host, port (usually 22), and username. Enter your password or select an SSH key. To add a key from your Mac, click **Import Key…**.
   - **S3** — Enter your access key ID, secret access key, and region. Enter a bucket name to open it directly, or leave it blank to browse available buckets. For services such as MinIO or Cloudflare R2, enter the endpoint your provider gives you.
3. Save the connection, then open it from **Servers**.

To find a saved connection, search by name, host, or username. Press **⌘⇧N** to create a folder for related connections.

### Transfer files and folders

1. Open the source folder in one pane and the destination folder in the other. Choose **Local** for a folder on your Mac or **Servers** to open a saved connection.
2. Select one or more files or folders and drag them into the destination pane.
3. Click the transfer icon in the toolbar to check progress, cancel a transfer, or review recent transfers.

### Work with files

- **Browse** — Press **⌘R** to refresh the active pane or **⌘⇧.** to show or hide hidden files.
- **Manage files** — Right-click a file or folder to rename it, copy it, or choose **Get Info** to see its details.
- **Edit text** — Open a text file in the built-in editor. Choose **Save** to write your changes back to the original location.
- **Open a terminal** — While browsing an SFTP server, click the terminal button in the toolbar to start an SSH session in the current folder.

## Screenshots

| Connection Manager | New Connection |
|:--:|:--:|
| ![Connection Manager](screens/screen-1.png) | ![New Connection](screens/screen-2.png) |
| *Organize servers with folders, tags, and icons* | *Password or SSH key authentication* |

| Remote File Browser | Built-in Editor |
|:--:|:--:|
| ![File Browser](screens/screen-3.png) | ![File Editor](screens/screen-4.png) |
| *Finder-like interface with context menus* | *Edit remote files with syntax highlighting* |
