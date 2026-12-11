<p align="center">
  <img src="screens/logo.png" alt="macSCP Logo" width="200"/>
</p>

<h1 align="center">macSCP</h1>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#screenshots">Screenshots</a> •
  <a href="#installation">Installation</a> •
  <a href="#building">Building</a> •
  <a href="#contributing">Contributing</a> •
  <a href="#license">License</a>
</p>

<p align="center">
  <a href="https://github.com/native-macos-apps/macSCP/releases"><img src="https://img.shields.io/github/v/release/native-macos-apps/macSCP" alt="Release"/></a>
  <a href="https://github.com/native-macos-apps/macSCP/releases"><img src="https://img.shields.io/github/downloads/native-macos-apps/macSCP/total" alt="Downloads"/></a>
  <img src="https://img.shields.io/badge/macOS-15.0%2B-blue?logo=apple" alt="macOS 15.0+"/>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-CC0--1.0-green" alt="License CC0"/></a>
  <a href="https://github.com/native-macos-apps/macSCP/stargazers"><img src="https://img.shields.io/github/stars/native-macos-apps/macSCP?style=social" alt="Stars"/></a>
</p>

---

<p align="center">
  <img src="screens/screen-1.png" alt="macSCP Connection Manager" width="800"/>
</p>
<p align="center"><em>Manage SFTP servers, S3 buckets, and SSH terminals from one native macOS app.</em></p>

---

## Overview

macSCP is a native macOS app built with SwiftUI for managing files on SFTP servers and Amazon S3, with a built-in SSH terminal for interactive server access.

## How macSCP Compares

| Feature | macSCP | Cyberduck | Transmit | FileZilla |
|---------|--------|-----------|----------|-----------|
| Native SwiftUI | Yes | No (Java) | Yes (AppKit) | No (wxWidgets) |
| SFTP | Yes | Yes | Yes | Yes |
| S3 / S3-compatible | Yes | Yes | Yes | Pro only |
| Built-in file editor | Yes | Yes | Yes | No |
| macOS Keychain | Yes | Yes | Yes | No |
| Free & open source | Yes | Yes (GPL) | No ($45) | Yes (GPL) |
| Dark mode | Yes | Yes | Yes | No |

## Features

### 🔐 **Secure Connection Management**
- **Multiple Authentication Methods**: Support for both password and SSH key-based authentication
- **Keychain Integration**: Securely store passwords in macOS Keychain
- **SSH Key Support**: Use your existing SSH private keys for authentication
- **Connection Profiles**: Save and organize multiple server connections with custom icons and descriptions

### ☁️ **Amazon S3 Support**
- **S3 & S3-Compatible Storage**: Connect to Amazon S3, MinIO, DigitalOcean Spaces, and other S3-compatible services
- **Bucket Browser**: Browse and manage S3 buckets with the same familiar interface
- **Access Key Authentication**: Secure authentication using AWS access keys
- **Region Support**: Connect to any AWS region or custom endpoints
- **Full File Operations**: Upload, download, delete, and manage objects in S3 buckets

### 📁 **Advanced File Management**
- **Full File Browser**: Navigate remote file systems with an intuitive Finder-like interface
- **File Operations**:
  - Create, delete, rename files and folders
  - Copy, cut, and paste operations with clipboard support
  - Upload and download files with progress tracking
  - Drag-and-drop file uploads
- **File Permissions**: View and understand Unix file permissions (rwxrwxrwx)
- **Quick Actions**: Context menu with common operations (Open, Download, Copy, Cut, Delete, Rename, Get Info)

### ✏️ **Built-in File Editor**
- **Syntax Highlighting**: Edit remote files directly with built-in text editor
- **Real-time Editing**: Open and modify files without downloading them first
- **Search Functionality**: Find text within files with integrated search
- **Multiple File Support**: Open multiple files in separate editor windows
- **Auto-save**: Changes are saved directly to the remote server

### 📊 **Organization & Workflow**
- **Folder Management**: Organize connections into custom folders (Production, Development, etc.)
- **Tagging System**: Tag connections for easy filtering and organization
- **Custom Icons**: Assign SF Symbols to connections for visual identification
- **Quick Search**: Filter connections by name or tags
- **Connection Counter**: See how many connections you have at a glance

### 🎨 **Native macOS Experience**
- **SwiftUI Interface**: Built entirely with SwiftUI for a modern, native feel
- **Dark Mode Support**: Fully supports macOS appearance modes
- **Multiple Windows**: Open multiple SSH sessions and file explorers simultaneously
- **Window Management**: Separate windows for file browser, editor, and file info
- **macOS Integration**: Follows macOS design patterns and conventions

### 📂 **Remote File Browser**
- **Dual Navigation**: Sidebar with favorites and locations, plus main file list view
- **File Metadata**: View file sizes, permissions, and modification dates
- **Breadcrumb Navigation**: Easy path navigation with breadcrumb bar
- **Folder Shortcuts**: Quick access to common system folders (home, root, etc.)
- **File Info Panel**: Detailed information about files and folders

### 🔄 **Transfer Operations**
- **Upload Progress**: Real-time progress tracking for file uploads
- **Download Manager**: Monitor download progress with visual feedback
- **Batch Operations**: Upload or download multiple files at once
- **Error Handling**: Clear error messages and recovery options

### 💻 **Built-in SSH Terminal**
- Open an interactive SSH shell in a dedicated macSCP window powered by SwiftTerm and `swift-nio-ssh`.
- Open the terminal from the connection list or the file browser toolbar. From the file browser, the shell can start in the current remote directory.
- Authenticate with the connection profile's password or imported SSH key.

### 🛠️ **Developer-Friendly**
- **SwiftData Persistence**: Modern data persistence using SwiftData
- **High-Performance Native SFTP**: Built-in pipelined SFTP engine based on Apple's `swift-nio-ssh`
- **NIO Foundation**: Leverages SwiftNIO for high-performance networking
- **Combine Framework**: Reactive programming for smooth UI updates

## Screenshots

| Connection Manager | New Connection |
|:--:|:--:|
| ![Connection Manager](screens/screen-1.png) | ![New Connection](screens/screen-2.png) |
| *Organize servers with folders, tags, and icons* | *Password or SSH key authentication* |

| Remote File Browser | Built-in Editor |
|:--:|:--:|
| ![File Browser](screens/screen-3.png) | ![File Editor](screens/screen-4.png) |
| *Finder-like interface with context menus* | *Edit remote files with syntax highlighting* |

## Installation

### Download
1. Download the latest release from the [Releases](https://github.com/native-macos-apps/macSCP/releases) page
2. Open the `.dmg` file
3. Drag macSCP to your Applications folder
4. Launch macSCP from Applications

If your installed copy still checks for updates from the old repository, install a release built with the new Sparkle feed from [GitHub Releases](https://github.com/native-macos-apps/macSCP/releases).

### Requirements
- macOS 15.0 (Sequoia) or later
- For SFTP: SSH access to remote servers
- For S3: AWS access key and secret key (or S3-compatible credentials)

## Building

### Prerequisites

- Xcode 16.0 or later
- macOS 15.0 SDK or later
- Swift 5.9 or later

### Dependencies

macSCP uses Swift Package Manager for dependency management. Required packages:
- [swift-nio-ssh](https://github.com/apple/swift-nio-ssh) - Apple's official SSHv2 implementation
- [AWS SDK for Swift](https://github.com/awslabs/aws-sdk-swift) - AWS SDK for Swift (S3 support)
- [SwiftNIO](https://github.com/apple/swift-nio) - High-performance networking

### Build Instructions

To build and launch from the terminal, run this command from the repository root.

```bash
./run-local.sh
```

The script uses the installed Xcode toolchain via `xcodebuild`, signs the app ad hoc, and launches a fresh instance of `build/macSCP.app`.

To build from the Xcode app, follow these steps.

1. Clone the repository:
   ```bash
   git clone https://github.com/native-macos-apps/macSCP.git
   cd macSCP
   ```

2. Open the project in Xcode:
   ```bash
   open macSCP.xcodeproj
   ```

3. Wait for Swift Package Manager to resolve dependencies

4. Select your development team in the project settings:
   - Select the project in the navigator
   - Go to "Signing & Capabilities"
   - Select your Team

5. Build and run:
   - Press `⌘R` or click the Run button
   - Or use the build script: `./create-dmg.sh`

### Creating a DMG

Use the build script to create an ad hoc-signed Release DMG locally. The version defaults to the closest Git tag and can be overridden with `MACSCP_VERSION`.

```bash
./create-dmg.sh
```

### Building a signed test DMG in GitHub Actions

Export the Apple Development signing identity, including its private key, as a password-protected `.p12` from **Xcode → Settings → Accounts → Manage Certificates** on the Mac that holds the key. The downloaded `development.cer` contains the public certificate. Use the macOS development provisioning profile for `com.macscp.macSCP` that includes that certificate and the Macs used for testing.

Add the following repository secrets under **Settings → Secrets and variables → Actions**. [GitHub's signing guide](https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications)

| Secret | Value |
| --- | --- |
| `APPLE_DEVELOPMENT_P12_BASE64` | Output of `base64 -i macSCP-development.p12` |
| `APPLE_DEVELOPMENT_P12_PASSWORD` | Password used to export the `.p12` |
| `MACSCP_DEVELOPMENT_PROFILE_BASE64` | Output of `base64 -i macSCP_Mac_Development.provisionprofile` |

Select a branch in **Actions → Build and Release → Run workflow**, enter a version, and download the `macSCP-test-dmg` artifact. Install it on a Mac registered in the profile. Select Desktop in the Local pane and save a test connection with a password. Quit and reopen the same app twice, then check Desktop access and verify the password is available when editing the connection.

### Publishing a GitHub release

Version tags publish a universal macOS app signed with Developer ID Application and hardened runtime. The workflow signs the DMG, waits for Apple notarization, staples the ticket, and checks the DMG with Gatekeeper before publishing. [Release workflow](.github/workflows/release.yml)

Configure these repository secrets under **Settings → Secrets and variables → Actions**.

| Secret | Value |
| --- | --- |
| `APPLE_DEVELOPER_ID_P12_BASE64` | Base64-encoded password-protected Developer ID Application identity for team `PVTM39BSFL` |
| `APPLE_DEVELOPER_ID_P12_PASSWORD` | Password for the Developer ID `.p12` |
| `APPLE_NOTARY_APPLE_ID` | Apple Account associated with team `PVTM39BSFL` |
| `APPLE_NOTARY_APP_SPECIFIC_PASSWORD` | App-specific password for the Apple Account |
| `SPARKLE_PRIVATE_KEY` | EdDSA private key matching `SUPublicEDKey` |

An App Store Connect team API key can authenticate notarization with `APPLE_NOTARY_KEY_BASE64`, `APPLE_NOTARY_KEY_ID`, and `APPLE_NOTARY_ISSUER_ID`. The workflow signs the final, stapled DMG for Sparkle and updates the appcast after publishing. [Apple notarization documentation](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)

To retry an unpublished release after fixing its packaging scripts, run **Build and Release** from `main` and specify the existing `release_tag`. The workflow builds the tagged app source with the packaging scripts from the selected workflow revision.

## Architecture

macSCP is built with modern Swift and SwiftUI patterns:

- **SwiftUI**: Entire UI built with declarative SwiftUI
- **SwiftData**: Model persistence and data management
- **Combine**: Reactive state management
- **Native SFTP Engine**: High-performance pipelined SFTP based on Apple's `swift-nio-ssh`
- **AWS SDK for Swift**: AWS S3 protocol implementation
- **SwiftNIO**: Non-blocking I/O for network operations
- **MVVM Pattern**: Clean separation of concerns
- **Async/Await**: Modern concurrency for smooth performance

### Key Components

- **Models**: `Connection`, `ConnectionFolder`, `RemoteFile`, `S3Credentials`
- **Sessions**:
  - `SFTPSession` - SFTP protocol operations
  - `SSHTerminalSession` - Interactive SSH shell sessions
  - `S3Session` - AWS S3 protocol operations
- **Repositories**:
  - `FileRepository` - SFTP file operations
  - `S3FileRepository` - S3 file operations
  - `ConnectionRepository` - Connection management
- **Services**:
  - `KeychainService` - Secure credential storage
  - `ClipboardService` - Clipboard operations
  - `WindowManager` - Window management
- **Views**: Modular SwiftUI views for each feature

## Contributing

Contributions are welcome! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Commit your changes**: `git commit -m 'Add amazing feature'`
4. **Push to the branch**: `git push origin feature/amazing-feature`
5. **Open a Pull Request**

### Development Guidelines

- Follow Swift style guidelines
- Write clear commit messages
- Add comments for complex logic
- Test your changes thoroughly
- Update documentation as needed

## Security

macSCP takes security seriously:

- Passwords and AWS credentials are stored securely in macOS Keychain
- Imported SSH private keys are stored in macOS Keychain. The built-in terminal signs in memory without creating temporary key files or passing the private key to an external terminal.
- SFTP and built-in terminal sessions use SSH encryption and verify server host keys.
- All S3 connections use HTTPS encryption
- Zero telemetry or external tracking - 100% offline & private
- All code is open source for transparency


## Roadmap

Future features under consideration:

- [x] Built-in SSH terminal
- [ ] File synchronization
- [ ] Bookmarks and favorites
- [x] Split-pane view
- [ ] Import/export connections
- [ ] iCloud sync for connections

## Troubleshooting

### SFTP Connection Issues

- **Can't connect**: Verify host, port, username, and credentials
- **Authentication failed**: Check password or SSH key permissions
- **Timeout**: Check firewall settings and network connectivity

### S3 Connection Issues

- **Access Denied**: Verify your access key and secret key are correct
- **Bucket not found**: Check the bucket name and region settings
- **Invalid credentials**: Ensure IAM user has S3 permissions (s3:ListBucket, s3:GetObject, s3:PutObject)

### File Operations

- **Permission denied**: Ensure your user has appropriate file permissions
- **Upload failed**: Check available disk space on remote server
- **Editor won't open**: Verify file is a text file and not too large

### General

- **App won't launch**: Check macOS version requirements (15.0+)
- **Crashes**: Check Console.app for crash logs and report issues

## License

This project is licensed under CC0 1.0 Universal - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Uses [swift-nio-ssh](https://github.com/apple/swift-nio-ssh) & [SwiftNIO](https://github.com/apple/swift-nio) by Apple
- S3 support powered by [AWS SDK for Swift](https://github.com/awslabs/aws-sdk-swift)
- Icons from SF Symbols by Apple
- Inspired by classic SCP clients and modern macOS design

## Support

See [GitHub Issues](https://github.com/native-macos-apps/macSCP/issues) for the project’s issue tracker.

---

<p align="center">
  If you find macSCP useful, please consider giving it a <a href="https://github.com/native-macos-apps/macSCP">star on GitHub</a>!
</p>

<p align="center">
  Made with ❤️ for the macOS community
</p>

<p align="center">
  <a href="#top">Back to top</a>
</p>
