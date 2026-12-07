# Repack Safe Installer

**A Windows utility born from real installation problems and developed through an extensive process of troubleshooting, testing and learning.**

**Repack Safe Installer** is a bilingual Windows utility (Portuguese and English), designed to prepare the Windows environment before demanding installation and decompression processes.

The project started after repeated installation failures involving errors such as `Unarc.dll` and `ISDone.dll`, despite trying several commonly recommended troubleshooting methods.

## 🚀 How to use

1. Download the latest version of the `.bat` file.
2. Place it in the same folder as the installation files.
3. Double-click the `.bat` file to launch the program. **There is no need to manually run it as Administrator.**
4. If administrative privileges are required, Windows will automatically display a User Account Control (UAC) confirmation prompt.
5. Select your preferred language: Portuguese or English.
6. Choose the destination drive.
7. The program prepares the `Games` folder structure and suggests an installation path.
8. Enter the suggested path in the installer when prompted.
9. Wait until the installation and any additional components, including DirectX, have finished.

## ⚙️ Features

- Bilingual interface: Portuguese (Portugal) and English.
- Automatic installer detection.
- Destination drive available space verification.
- Organization of destination directories inside `Games`.
- Temporary directory configuration (`TEMP` and `TMP`).
- Temporary virtual drive mapping through `SUBST` to shorten source file paths.
- System environment preparation for demanding installation and decompression processes.
- Temporary processor power settings adjustments.
- Launching the installer with elevated process priority.
- Monitoring of selected decompression helper processes.
- Microsoft Defender exclusion management.
- Restoration and verification of the processor's original power settings.
- Restoration of the original Windows Search service state.
- Removal of temporary directories and the virtual drive after installation.
- Automatic Command Prompt window closure after the process is completed.

The availability and behavior of some features may vary depending on the Windows version and computer configuration.

## 💽 Temporary Virtual Drive (SUBST)

During installation preparation, Repack Safe Installer may create a temporary virtual drive, identified by a drive letter such as `W:` or another available letter.

This is not a physical disk or a real partition. It is a temporary mapping created through the Windows `SUBST` feature, allowing the source folder to be accessed through a shorter path.

**It is normal for this virtual drive to appear in File Explorer as an additional disk drive.**

- It does not represent a new physical disk.
- It does not occupy additional storage space.
- It is used temporarily to simplify access to installation files.
- It is automatically removed when the process finishes.

Do not remove or modify this virtual drive while installation is in progress.

## 🛡️ Microsoft Defender

The program manages temporary exclusions to reduce potential interference during the installation process.

After installation, temporary exclusions are removed and only the exclusion for the specific game installation folder is retained, when that folder can be correctly identified.

**Important:** Microsoft Defender exclusions reduce real-time protection for the files and folders involved. Only use this functionality with files obtained from sources you trust, and regularly review the exclusions configured in Windows.

## ⚠️ Important information

- Administrative privileges are required for certain operations. Windows automatically displays a permission request when necessary.
- Certain processor power settings are temporarily adjusted, and the program attempts to restore their original values after installation.
- Restoration of these settings is verified before the program closes.
- Microsoft Defender exclusions may reduce protection against security threats.
- Existing virtual memory settings are preserved; an additional paging file is not automatically created.
- The behavior of certain features may vary depending on the Windows version and computer configuration.
- Only use installation files from sources you trust.

## 🖥️ Author's Test Environment

Repack Safe Installer was developed and tested in the following environment:

- **Operating System:** Windows 11
- **Windows Build:** `10.0.26300.10075`
- **Processor:** AMD Ryzen 7 5700X
- **Cores / Threads:** 8 / 16
- **Power Plan:** Ultimate Performance

This configuration represents the author's test environment. Compatibility with other hardware configurations and Windows versions has not yet been comprehensively validated.

## 🧪 Testing

The project has been tested on its creator's computer, including successfully completed installations and file integrity verification.

During one test involving *The Legend of Zelda: Ocarina of Time*, installation was completed in 39 minutes and 16 seconds, with 41 files verified and zero errors.

The restoration of processor power settings, removal of temporary directories and retention of the Microsoft Defender exclusion only for the game folder were also confirmed.

Results obtained on one specific hardware configuration do not guarantee the same behavior on other computers.

**We are looking for users interested in testing the utility and helping evaluate its compatibility across different hardware configurations and Windows versions.**

Community testing and feedback are welcome.

## ⚖️ Disclaimer and Third-Party Rights

**Repack Safe Installer** is an independent Windows utility developed by Nuno Ricardo.

This project is not affiliated with, sponsored by, endorsed by, or associated with any game developer, publisher, repack group, or third-party software provider.

The utility does not include, host, distribute, or provide links to games, copyrighted installation files, cracks, license keys, or unauthorized copies of software.

Users are responsible for ensuring that the installation files they use are legally obtained and that their use complies with applicable laws and the relevant software licensing terms.

All third-party names, trademarks and product references belong to their respective owners and are used solely for identification, reference or descriptive purposes.

## 📖 Project History

This project did not start as an abstract idea. It started with a real problem.

After numerous installation failures, experiments, configuration changes and unsuccessful troubleshooting attempts, the idea of developing a dedicated solution began to take shape.

The complete journey, including the problems encountered, experiments, discoveries and test results, is documented in:

➡️ [HISTORY_EN.md — The Story Behind Repack Safe Installer](HISTORY_EN.md)

## 👨‍💻 Author

Created by **Nuno Ricardo**.

Released under the **Apache License 2.0**.

[Português](README.md) · [Project history](HISTORY_EN.md)
