![Repack Safe Installer](assets/repack-safe-installer-banner.png)

# Repack Safe Installer

**An independent utility to prepare and monitor software installation processes using installer files supplied by the user.**

- **Author:** Nuno Ricardo
- **Languages:** Portuguese (Portugal) / English
- **Platform:** Windows
- **Documented version:** BETA5.4 — release candidate
- **Repository:** [GitHub — Repack Safe Installer](https://github.com/numipiri-maker/Repack-Safe-Installer)

> Repack Safe Installer does not include, host, provide, or distribute games, installers, copyrighted files, cracks, keys, or unauthorized copies. Users must provide their own files and ensure they have the right to use them.

## Contents

- [What it is](#what-it-is)
- [Features](#features)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [How to use](#how-to-use)
- [What the tool changes](#what-the-tool-changes)
- [Security and transparency](#security-and-transparency)
- [Testing](#testing)
- [Known limitations](#known-limitations)
- [License and third-party trademarks](#license-and-third-party-trademarks)

## What it is

Repack Safe Installer is a Windows `.bat` script that uses PowerShell to prepare the environment, launch an installer located in the same folder as the script, and monitor the process until it finishes or is cancelled.

The project started as an effort to make the execution of certain installers more controlled, particularly when long source paths, system resource usage, and helper decompression processes may be involved. Its purpose is to automate temporary tasks and attempt to restore the previous Windows state when the process ends.

The tool does not modify or replace the contents of the installer supplied by the user.

## Features

- Bilingual interface: Portuguese (Portugal) and English.
- Detection of an installer executable in the script folder.
- Destination drive selection and use of a `Games` folder.
- Short source path created through a temporary `SUBST` virtual drive, using an available drive letter.
- `Repack_Temp` temporary folder on the destination drive and temporary `TEMP` / `TMP` redirection.
- Temporary processor power adjustments during installation: Boost mode disabled and maximum processor state set to 99%.
- Capture of original AC/DC power values and restoration attempt followed by read-back verification.
- Selected temporary Microsoft Defender exclusions during the process.
- Detection of the actual installation folder so that, when uniquely identified, a permanent exclusion can be limited to that folder.
- Installer and selected decompression helper process monitoring.
- Windows Search service stop/restart handling based on the initial state observed.
- Removal of the virtual drive and temporary folder at the end.
- Automatic CMD window completion without requiring a click to resume execution.

## Screenshots

The following images show the interface, the tool in operation, and selected results observed during project testing.

### Environment preparation

![Portuguese preparation interface](assets/01-interface-preparacao-pt-blurred.png)

### Repack Safe Installer in operation

![Repack Safe Installer with multiple monitoring windows](assets/02-four-windows-soft-blur.png)

### File verification

![41 files verified with zero CRC errors](assets/03-verification-41-of-41.png)

### Processor settings restoration

![Processor original settings restoration test](assets/04-cpu-restore-test.png)

## Requirements

- Windows 10 or Windows 11.
- Windows PowerShell available on Windows.
- Administrator privileges: the script requests UAC elevation when required.
- A user-supplied `.exe` installer placed in the same folder as the script.
- Sufficient free space on the source and destination drives.

Behaviour may vary depending on Windows version, security policies, antivirus software, permissions, installer type, helper processes, and hardware configuration.

## How to use

1. Download the `.bat` file from the GitHub **Releases** section, once a release has been published.
2. Place the script in the same folder as the `.exe` installer you intend to run.
3. Run the script. Accept the UAC prompt if elevated permissions are requested.
4. Select Portuguese or English.
5. Select the destination drive root where the `Games` folder will be created.
6. Read the available-space warnings and confirm whether you want to continue.
7. When the installer opens, use the destination path displayed by Repack Safe Installer.
8. Do not forcibly close the Repack Safe Installer window while the installer or helper processes are still running.
9. When the installer finishes or is cancelled, wait for automatic cleanup and restoration.

The SUBST drive letter is selected automatically from available letters. It may appear in Explorer or Windows tools while the script is running. It is not a physical drive and does not duplicate files. It is removed when the process ends.

## What the tool changes

During execution, the tool may:

- Request administrator privileges.
- Create and remove a SUBST virtual drive pointing to the source folder.
- Create `Games` and `Repack_Temp` on the selected destination drive.
- Temporarily change `TEMP` and `TMP` in the process environment used to launch the installer.
- Temporarily change two processor power settings: `PERFBOOSTMODE` and `PROCTHROTTLEMAX`.
- Add temporary Microsoft Defender exclusions and, if the actual game folder is identified unambiguously, retain an exclusion for that folder.
- Temporarily stop Windows Search if it was running and attempt to restore its initial state.
- Launch the installer and monitor associated processes.

In the documented test environment, the original processor settings were Boost `2` (Aggressive) and maximum processor state `100%`, for both AC and DC. During installation, Boost `0` and a `99%` maximum processor state were used. These values are specific to the tested system. The script should capture and restore the values found on each computer rather than assume they are always `2` and `100`.

**Important:** Microsoft Defender exclusions reduce malware protection for excluded locations. A permanent exclusion for the game folder should only be retained when the actual folder has been identified. Users should review exclusions in Windows Security after running the tool.

The tool does not create an additional paging file. Existing virtual memory settings are preserved.

## Security and transparency

The script runs an external installer supplied by the user with elevated permissions. It should only be used with files whose source and legitimacy have been checked by the user.

Before running it:

- Verify the source and integrity of the installer.
- Review this repository's source code.
- Read elevation prompts and proposed system changes.
- Do not use the tool with unknown or suspicious files.
- Keep backups of important data.

Repack Safe Installer is provided **"as is"**, without a guarantee of universal compatibility or error-free operation. Users are responsible for the files they execute and their system security decisions.

## Testing

### Documented test environment

| Component | Environment |
|---|---|
| Operating system | Windows 11 |
| Windows build | `10.0.26300.10075` |
| Processor | AMD Ryzen 7 5700X |
| Cores / threads | 8 / 16 |
| Power plan | Ultimate Performance |
| Detected RAM | 32 GB |
| GPU observed during launch test | NVIDIA GeForce RTX 3070 Ti 8 GB |

### Installation test — BETA5.3

- Destination: `G:` drive (SSD), under `G:\Games`.
- Installer-reported duration: **36 minutes 27 seconds**.
- Verification: **41/41 files**, zero CRC errors.
- The actual game folder remained in the destination after cleanup.
- `Repack_Temp` was removed.
- The SUBST virtual drive was removed.
- Temporary exclusions were removed.
- An exclusion limited to the identified actual game folder was retained.
- Windows Search was started at the end.
- Processor power settings were restored and verified: Boost `2/2` and maximum state `100/100%`.
- The game was launched to the main menu of the relevant software/emulator.

This test confirms the result on that computer and with that installer. It does not represent compatibility testing across all games, installers, or system configurations.

### Cancellation and automatic shutdown test — BETA5.4

The installer was started and then cancelled without completing a full installation. The user observed that the script performed cleanup and closed without requiring a click on the CMD window. The processor was also confirmed to have returned to the test system's reference values: Boost `2/2` and maximum state `100/100%`.

This validates the observed cancellation path; it does not replace a full installation test of BETA5.4.

### Interface test

The interface was observed in Portuguese (Portugal) and English. The English selection was visually checked during the preparation stage. A complete installation conducted in English was not performed.

## Known limitations

- Testing has been performed on one main computer.
- Installation-folder detection depends on the folder structure created by the installer. If a single actual folder cannot be identified, the tool should not create a permanent exclusion based on an assumption.
- Different installers may use helper processes, directories, or behaviours that have not been tested.
- Restoring Windows services and settings depends on permissions and the system's state.
- A successful test does not guarantee the same result on other hardware or Windows versions.

Reports of issues and tests on different configurations are welcome through [GitHub Issues](https://github.com/numipiri-maker/Repack-Safe-Installer/issues).

## License and third-party trademarks

This project is released under the **Apache License 2.0**. See the `LICENSE` file.

Repack Safe Installer is an independent project and is not affiliated with, sponsored by, or endorsed by Microsoft, hardware manufacturers, game developers or publishers, or third-party distribution groups or services.

Third-party product, game, company, and brand names are used only for identification, reference, or descriptive purposes. All respective rights belong to their owners.

The project does not include, host, provide, or distribute games, protected installers, copyrighted content, cracks, keys, license-bypass tools, or unauthorized copies. Users are responsible for ensuring they have the necessary rights to use the files they provide to the tool.

---

**Developed by Nuno Ricardo.**
