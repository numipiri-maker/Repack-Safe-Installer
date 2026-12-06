# Repack Safe Installer

**A Windows utility born from real installation problems and developed through an extensive process of troubleshooting, testing and learning.**

**Repack Safe Installer** is a bilingual Windows utility (Portuguese and English), designed to prepare the Windows environment before demanding installation and decompression processes.

The project started after repeated installation failures involving errors such as `Unarc.dll` and `ISDone.dll`, despite trying several commonly recommended troubleshooting methods.

## 🚀 How to use

1. Download the latest version of the `.bat` file.
2. Place it in the folder containing the installation files.
3. Run it as Administrator.
4. Select your preferred language.
5. Choose the destination drive and folder.
6. Follow the on-screen instructions.

## ⚙️ Features

- Automatic installer detection.
- Temporary directory configuration (`TEMP` and `TMP`).
- Temporary virtual drive mapping through `SUBST` to shorten source file paths.
- System environment preparation before installation.
- Temporary processor power settings configuration.
- Launching the installer with elevated process priority.
- Microsoft Defender exclusion management.
- Monitoring of selected decompression helper processes.
- Restoration of selected system settings after installation.

The availability and behavior of some features may vary depending on the Windows version and computer configuration.

## ⚠️ Important information

- Administrator permissions are required.
- The utility temporarily changes certain Windows settings.
- Microsoft Defender exclusions may reduce protection against threats. Always review the exclusions that are applied.
- Additional virtual memory configuration is not guaranteed on every drive.
- Temporary files may be retained for diagnostic purposes.
- Only use installation files from sources you trust.

## 🧪 Testing

The project has been tested on its creator's computer, including successfully completed installations and file integrity verification.

Results obtained on one specific hardware configuration do not guarantee the same behavior on other computers.

Community testing and feedback are welcome.

## 📖 Project history

This project did not start as an abstract idea. It started with a real problem.

After numerous installation failures, experiments, configuration changes and unsuccessful troubleshooting attempts, the idea of developing a dedicated solution began to take shape.

The complete journey, including the problems encountered, experiments, discoveries and test results, is documented in:

➡️ [HISTORY_EN.md — The Story Behind Repack Safe Installer](HISTORY_EN.md)
## 👨‍💻 Author

Created by **Nuno Ricardo**.

Released under the **Apache License 2.0**.

[Versão em português](README.md) · [Project history](HISTORY.md)
