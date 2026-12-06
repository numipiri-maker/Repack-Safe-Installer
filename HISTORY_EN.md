# HISTORY_EN.md
# The Story Behind Repack Safe Installer

## 1. How It All Started

Repack Safe Installer was born out of a real problem: persistent difficulties when installing highly compressed games on Windows.

Installations frequently displayed errors associated with `Unarc.dll` and `ISDone.dll`. Sometimes the process failed almost immediately, at around 0.1%. On other occasions, it progressed to 5%, 6%, or 8%, sometimes getting a little further before ending with an error.

The behaviour was inconsistent. The same installation could fail at different points, without any obvious explanation.

Initially, the downloads themselves were suspected. Some files were deleted, and other versions of the same games were tried.

The first tests involved FitGirl repacks. Later, DODI repacks were also tested. Since the problems continued with both sources, it gradually became apparent that the cause might not be exclusively related to the downloaded files.

This investigation eventually led to the development of Repack Safe Installer.

## 2. Initial Troubleshooting Attempts

Before developing a custom tool, several commonly suggested solutions for `Unarc.dll` and `ISDone.dll` errors were tested.

These included:

- Copying and replacing `ISDone.dll` and `Unarc.dll` in the `System32` and `SysWOW64` folders.
- Installing different versions of the Microsoft Visual C++ Redistributables.
- Following troubleshooting procedures found in videos and online guides.
- Consulting the troubleshooting recommendations available for FitGirl repacks.
- Running installers as administrator.
- Trying Windows 7 and Windows 8 compatibility modes.
- Testing installations in Windows Safe Mode.
- Changing RAM frequency through the BIOS.
- Modifying Windows virtual memory settings.
- Testing different installation destination drives.

None of these attempts provided a consistent solution.

### 2.1. Safe Mode Testing

Installation in Windows Safe Mode was also tested, with the intention of reducing interference from Windows services and background processes.

During this procedure, an additional difficulty occurred: after restarting, the BitLocker recovery key was required to regain access to the protected volume.

Even after resolving that situation, installation errors continued.

### 2.2. RAM Testing

The computer's RAM was initially configured to operate at 3600 MHz.

As part of the investigation, its frequency was reduced to 2400 MHz to determine whether memory-related instability could be responsible for the failures.

The problems continued.

This test did not establish that RAM frequency was the cause of the errors.

## 3. The Computer Configuration

The initial tests were carried out on a computer with the following configuration:

| Component | Configuration |
|---|---|
| Processor | AMD Ryzen 7 5700X |
| Cores | 8 |
| RAM | 32 GB DDR4 |
| Initial RAM frequency | 3600 MHz |
| C: drive | M.2 NVMe SSD |
| G: drive | SSD |
| Other storage | Two HDDs |

The C: drive contained Windows and had approximately 15 GB of free space at the time of the initial tests.

Installers and installation destinations were tested across different drives.

One of the most important aspects of this investigation was discovering that changing the installation destination did not necessarily change where the installer performed all its temporary operations.

## 4. The TEMP and TMP Discovery

One of the decisive moments came when the Windows environment variables were examined.

Even when installation files were stored on another drive and the game was going to be installed somewhere else, the `TEMP` and `TMP` variables still pointed to the Windows temporary directory, normally located on the C: drive.

This meant that extraction processes could continue using the C: drive for temporary operations, regardless of the selected installation destination.

With only around 15 GB of free space on that drive, this possibility deserved further investigation.

The hypothesis was straightforward: the installer might need additional temporary storage during decompression, even when the selected game installation drive had sufficient free space.

### 4.1. The First Test with an Alternative TEMP Folder

A temporary folder was created on another drive, initially using a location such as:

`E:\Temp`

The `TEMP` and `TMP` variables were redirected to that folder.

The installer began behaving differently and was able to make noticeably more progress.

However, an error occurred again, this time at approximately 3.4%.

This change was an important clue, but it was not yet a definitive solution.

### 4.2. The Idea Behind the Main Feature

Following this discovery, a central idea began to take shape:

**If the installer needs temporary storage during decompression, why not use a temporary folder on the installation destination drive itself?**

This could prevent temporary operations from depending exclusively on the available free space on the Windows drive.

This became one of the fundamental features of Repack Safe Installer.

## 5. Investigating Processor Performance

Processor behaviour was also observed during testing.

The AMD Ryzen 7 5700X operated at different frequencies depending on the selected settings and operating conditions.

Several Windows power management settings were tested, including:

- `PERFBOOSTMODE`
- `PROCTHROTTLEMAX`

One of the tested configurations disabled Boost mode through `PERFBOOSTMODE 0` and limited the processor's maximum performance setting through `PROCTHROTTLEMAX 99`.

During certain tests, the processor operated at frequencies close to 3.7 GHz.

This change was considered a possible way to improve stability during prolonged decompression operations.

However, it was not possible to demonstrate that limiting Boost was, by itself, responsible for resolving the installation problems.

For this reason, this feature should be understood as a performance management experiment rather than a universal solution for installation errors.

## 6. Virtual Memory Management

Windows virtual memory was also part of the investigation.

Changes to the page file configuration were tested, including the possibility of using a drive other than the Windows drive.

Initially, some changes appeared to produce improvements, but no conclusive relationship could be established between those settings and successful installations.

Later, during project testing, warnings appeared indicating that additional virtual memory could not be configured on a particular drive.

In those situations, the program continued running without the intended additional configuration.

It is important to distinguish between virtual memory already managed by Windows and an additional configuration that the program may attempt to apply.

## 7. Using SUBST

Another difficulty identified during development was the use of excessively long source paths.

When installers are stored in folders with long names and several directory levels, some processes may encounter difficulties related to path length.

To reduce this problem, the `SUBST` command was introduced.

This command allows a drive letter to be temporarily associated with an existing folder.

For example, a source folder with a lengthy path can be accessed through a temporary virtual drive instead.

The program selects an available drive letter, such as W:, Y:, V:, or X:, and associates it with the folder containing the installer.

**This virtual drive is not a physical storage device.**

Its sole purpose is to shorten the path used to access the source files.

The feature was retained because it addresses a real need identified during testing.

## 8. The Evolution into an Automated Tool

After several manual experiments, it became clear that it would be more practical to combine the main changes into a single program.

Instead of manually changing environment variables, creating temporary folders, modifying power settings, and preparing the installer, the goal became automating these operations.

This was how the development of Repack Safe Installer began.

The tool was designed as a Batch (`.bat`) file, also using PowerShell to perform operations that would be more difficult to implement using traditional CMD commands alone.

Choosing the `.bat` format was intentional.

The project is not intended to hide its operation inside a compiled executable. Its code should remain accessible, editable, and understandable.

## 9. Main Features Developed

Over the different versions, the program began bringing together several Windows preparation operations.

### 9.1. Administrator Privileges

Some of the required operations need administrator privileges.

The program uses the Windows UAC mechanism to request elevation when necessary.

### 9.2. Installer Detection

The program scans the source folder for executable files.

It attempts to identify the main installer, prioritising a file named `setup.exe` and using additional criteria when necessary.

Some auxiliary executables are excluded, such as file verifiers, uninstallers, and installers for additional components.

Automatic selection is a convenience feature, but it does not guarantee that the correct executable will always be selected for every repack.

### 9.3. Destination Folder Selection

A window is displayed so the user can select where the game will be installed.

The selected drive is also considered when creating the temporary folder.

### 9.4. TEMP and TMP Redirection

The program prepares a temporary folder on the destination drive.

One of the locations used during testing was:

`G:\Repack_Temp`

The `TEMP` and `TMP` variables are redirected to this location during execution.

This feature aims to reduce dependence on the free space available on the C: drive.

### 9.5. Available Space Check

The program calculates an estimated space requirement based on the size of the source folder.

A reference margin of approximately 2.2 times the source folder size was used.

This value is an operational estimate, not a guarantee that sufficient space will be available for every installer.

### 9.6. Process Priority

The installer is launched with High priority.

The intention is to give installation-related processes greater priority, although this may affect the computer's responsiveness during demanding operations.

### 9.7. Windows Search Preparation

The `WSearch` service, which is associated with Windows search indexing, is temporarily stopped during installation.

At the end, the program attempts to restore the service to its previous operating state.

### 9.8. Microsoft Defender Exclusions

During development, the ability to add Microsoft Defender exclusions for certain locations used during installation was introduced.

The locations considered include:

- Source folder.
- Virtual path created through SUBST.
- Temporary folder.
- Destination drive.

Excluding the destination drive is particularly broad.

It means that Defender's real-time protection may stop scanning files on that drive, which has important security implications.

In the versions examined, the destination drive exclusion was not automatically removed during final cleanup, unlike some of the other exclusions.

This decision and its behaviour must be clearly documented and evaluated before use.

## 10. The First Significant Results

One of the important moments in development occurred during testing with Red Dead Redemption.

After several attempts and changes to the program, a successful installation was completed.

The process took close to two hours.

This result was particularly significant because it demonstrated that the approach was producing positive results on the test computer.

However, it was not possible to conclude that every individual change introduced was directly responsible for the successful installation.

The result provided practical confirmation that further development was worthwhile.

## 11. Interface and User Experience Improvements

As the number of features increased, it became necessary to improve the presentation of messages and user interaction.

The goal was to make it clearer what the program was doing at each stage.

The elements that needed explanation included:

- Source folder selection.
- Destination folder selection.
- Temporary folder creation.
- Use of a SUBST virtual drive.
- Windows configuration preparation.
- Installer execution.
- Restoration of settings at the end.

The use of virtual drive letters, for example, could cause confusion when users saw a new drive appear in Windows File Explorer.

It therefore became important to explain that this was only a temporary virtual path, not a new physical drive.

The project also evolved towards displaying messages in Portuguese and English, allowing users from different countries to understand the tool.

## 12. Publishing the Project on GitHub

As the project developed, the need arose to organise it and make it publicly available.

The following repository was created:

https://github.com/numipiri-maker/Repack-Safe-Installer

Publishing on GitHub makes it possible to:

- Make the source code available.
- Maintain the development history.
- Document features.
- Record changes and improvements.
- Allow others to examine how the program works.
- Receive suggestions and contributions.

The documentation was organised to include a project overview in Portuguese and an English version.

The intention is to keep the project accessible and transparent while preserving identification of its original author.

## 13. Project Licence

The repository uses the Apache License 2.0.

This licence allows the use, modification, distribution, and commercial use of the code, provided its conditions are respected.

Among other requirements, applicable copyright and licence notices must be preserved.

Changes made by third parties must be appropriately identified.

The objective is to allow the project to be used and improved by others without losing its connection to its original source.

## 14. Evolution to BETA3

As the project progressed, a bilingual version identified as BETA3 was created.

This version represented another stage in organising the program and improving the user experience.

The interface included messages in Portuguese and English while maintaining the execution structure based on Batch and PowerShell.

Testing continued to focus on preparing the Windows environment, redirecting temporary folders, managing processes, and launching installers.

BETA3 also served as a basis for identifying aspects that needed further improvement.

## 15. The Legend of Zelda: Ocarina of Time Test

On December 6, 2026, another significant test was carried out, this time using an installation of The Legend of Zelda: Ocarina of Time.

The selected destination was:

`G:\Legend of Zelda - Ocarina of Time`

The temporary folder used was:

`G:\Repack_Temp`

During the test, the program displayed a warning indicating that additional virtual memory could not be configured on the selected drive.

Execution continued without that configuration.

### 15.1. Installation Result

The installation was completed in:

**39 minutes and 10 seconds.**

The verification screen displayed the following results:

| Verification | Result |
|---|---:|
| Files checked | 41 |
| Correct files | 41 |
| Errors found | 0 |

This was a particularly positive result: all 41 files shown in the verification process were considered correct.

### 15.2. DirectX Installation

After verification, the DirectX installation stage was executed.

The installer finished by indicating that an equal or newer version was already installed on the system.

This stage ended without needing to replace the existing version.

### 15.3. Launching the Game

After installation, the game was opened through the Fritchii v6.5 emulator.

It was possible to reach the main menu.

Shader preparation subsequently began, which is an operation associated with the emulator itself.

Shader preparation is not part of the repack installation and should not be confused with the verification of the installed files.

The test did not yet include complete gameplay validation, controller configuration, or an extended gaming session.

Therefore, the result should be described accurately: the installation was completed, the files were verified without errors, and the game reached the emulator's main menu.

## 16. Performance Observations During the Zelda Test

Changes in processor operating frequency were observed during the test.

During installation, values close to 3.38 GHz were recorded.

After the process was completed and the power settings had been restored, a value close to 4.39 GHz was observed.

This difference is consistent with the temporary changes to the performance settings used by the program.

However, the observed values depend on the computer's operating conditions and do not represent fixed or guaranteed frequencies.

## 17. Evolution to BETA4

Following the tests carried out with the previous version, several important improvements were identified.

BETA4 was prepared as an attempt to make execution and final cleanup more careful.

The changes introduced include:

### 17.1. Preserving Existing Power Settings

Instead of assuming fixed values when restoring processor settings, the new approach attempts to save the existing values before execution.

At the end, it attempts to restore the previous configuration.

This change aims to prevent the program from leaving the computer with power settings different from those originally configured.

### 17.2. Original Windows Search State

The new approach attempts to identify whether the Windows Search service was running before installation began.

The objective is to avoid starting a service that was already stopped before the program was used.

### 17.3. Monitoring Auxiliary Processes

An attempt was introduced to monitor auxiliary processes used by certain decompression methods.

The process names considered include:

- `cls-magic2`
- `cls-srep`
- `cls-lolz`

The intention is to prevent the tool from considering the installation completely finished while relevant auxiliary processes are still running.

This feature requires additional practical validation because monitoring child processes can be complex when installers create and terminate multiple processes.

### 17.4. Preserving the Temporary Folder

An important change was the decision to stop automatically deleting the folder:

`Repack_Temp`

The folder is now preserved after installation.

This decision makes it possible to examine the files and temporary directories left behind by the process, helping with future investigations and diagnostics.

During testing, temporary subfolders with names similar to the following were observed:

- `is-IMCBB.tmp`
- `is-MQJVC.tmp`

These directories were identified inside `Repack_Temp`.

It is important not to confuse these temporary directories with data files that may remain in the game's own installation folder.

### 17.5. Automatic Window Closing

A change was also prepared for the final window behaviour.

The intention is to allow the window to close automatically after a waiting period, while still allowing the user to press a key to close it immediately.

### 17.6. Virtual Memory Configuration

In this version, the attempt to create an additional virtual memory configuration on the destination drive was abandoned.

The approach is to retain the virtual memory configuration already managed by Windows.

This change aims to avoid additional operations that may fail or require unnecessary restarts.

## 18. Limitations and Aspects Still Requiring Validation

Despite the positive results, the project remains under development.

It is important to distinguish between implemented features, results actually observed, and hypotheses that still require testing.

The aspects requiring further attention include:

- Correct automatic executable selection across different types of repacks.
- Monitoring decompression auxiliary processes.
- Restoring Windows settings correctly if execution is unexpectedly interrupted.
- Proper management of Microsoft Defender exclusions.
- Validating temporary folder behaviour with different installers.
- Confirming behaviour on computers with different hardware configurations.
- Evaluating the effects of High process priority on normal computer use.

BETA4 has been prepared and generated, but it should not be considered fully validated simply because it has been created.

A real Windows execution and additional testing are still required.

## 19. What This Project Aims to Solve

Repack Safe Installer does not claim to fix every `Unarc.dll` or `ISDone.dll` error.

These errors can have different causes, including problems with files, memory, storage, permissions, system settings, or other factors.

The project's proposal is more specific:

**Temporarily prepare the Windows environment in an attempt to make certain repack installations more stable.**

The project aims to automate operations that would otherwise have to be performed manually and are not always obvious to the user.

The discovery that TEMP and TMP folders may continue using the Windows drive even when the installation destination is another drive was one of the main motivations behind the development of this tool.

## 20. A Tool Created from a Real Problem

Repack Safe Installer was not born from a theoretical exercise or an abstract idea.

It came from repeated failed attempts, research, experimentation, changes to Windows settings, and the need to find a practical approach to a specific problem.

The project gradually evolved:

1. Identifying installation errors.
2. Trying conventional troubleshooting solutions.
3. Testing different repacks.
4. Testing different storage drives.
5. Investigating the TEMP and TMP environment variables.
6. Redirecting temporary operations.
7. Automating Windows configuration changes.
8. Introducing SUBST to shorten paths.
9. Integrating process and service management features.
10. Creating a bilingual interface.
11. Publishing the project on GitHub.
12. Continuing testing and development of the BETA versions.

Each attempt contributed to a better understanding of installer behaviour and helped identify possible improvements.

Not every experiment produced positive results. Some had no effect, others produced temporary improvements, and some raised new questions.

These attempts are part of the project's history and are just as important to its documentation as the successful tests.

## 21. Project Status

Repack Safe Installer is currently under development and testing.

The results observed so far include:

- Successful installation of Red Dead Redemption, in a process that took close to two hours.
- Installation of The Legend of Zelda: Ocarina of Time completed in 39 minutes and 10 seconds.
- Verification of 41 files without errors during the Zelda test.
- Access to the game's main menu through the Fritchii v6.5 emulator.
- Identification of possible improvements to Windows settings restoration.
- Introduction of an approach that preserves temporary files to support diagnostics.

These results were obtained in a specific test environment and do not guarantee that the program will work on every computer or with every repack.

## 22. Author and Acknowledgements

**Author:** Nuno Ricardo

**Project:** Repack Safe Installer

**Repository:** https://github.com/numipiri-maker/Repack-Safe-Installer

The project was developed from a personal need through research, experimentation, and independent development.

The documentation aims to preserve not only the final result but also the journey that led to its creation.

The intention is to provide a transparent tool whose operation can be examined, understood, and improved by the community.

---

*Document recording the history and evolution of Repack Safe Installer. This content should be updated as new tests are performed, issues are corrected, and new versions are developed.*
