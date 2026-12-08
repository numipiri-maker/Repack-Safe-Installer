# Repack Safe Installer --- Project History

This document records the evolution of Repack Safe Installer, including
technical decisions, issues found during testing, and the changes
introduced between versions.

The purpose is not to present only successful results: observed problems
are part of the development process and help explain why later versions
changed.

## Project origins

Repack Safe Installer began as a personal Windows script to prepare and
monitor installer execution. The idea evolved through practical testing,
with particular attention to long source paths, system resource usage,
helper decompression processes, and restoring Windows settings.

From the beginning, the goal was to provide an auxiliary tool: the user
supplies the installer and chooses the destination; the script prepares
temporary conditions, monitors execution, and attempts to clean up and
restore the system afterwards.

## Early versions and the move to a bilingual interface

The first iterations established the execution flow: locate the
executable, select the destination, prepare temporary directories,
launch the installer, and monitor its completion.

The next stage introduced a bilingual Portuguese (Portugal) and English
interface, with messages centralized in a translation system. The
project also developed a clearer separation between temporary operations
and the need to preserve the user's existing Windows configuration.

## BETA3 --- Bilingual workflow consolidation

The BETA3 line developed the bilingual interface and preparation
workflow. Work covered language selection, installer detection,
destination selection, temporary folders, Microsoft Defender exclusions,
system adjustments, and completion messages.

Testing showed that translation must cover more than headings: all
status messages, warnings, and errors must follow the selected language.

## BETA4 --- Environment preparation and monitoring

BETA4 consolidated several preparation and monitoring operations,
including a SUBST virtual drive to shorten the source folder path,
temporary directory management, Defender exclusions, and monitoring of
helper processes.

Testing identified areas for improvement in passing paths containing
special characters, final cleanup, and how the CMD window completed the
process.

The SUBST drive was retained for a specific functional reason: it
provides a short path to the source folder, such as `V:\`, instead of a
long directory path. It is a temporary virtual mapping, not a physical
drive or a duplicate of the files.

## BETA5 --- First documented installation test

BETA5 retained the temporary processor adjustments used during testing:
Boost disabled (`PERFBOOSTMODE=0`) and maximum processor state set to
99% (`PROCTHROTTLEMAX=99`). The intention was to reduce boost behaviour
during installation while restoring the original values afterwards.

In a test with *The Legend of Zelda: Ocarina of Time*, the installer
reported **39 minutes and 16 seconds**. Verification showed **41 correct
files and zero errors**. The game was launched to the main menu of the
software/emulator used in the test.

BETA5 also confirmed removal of the temporary folder and SUBST drive, as
well as the observed restoration of processor settings and Defender
exclusion handling.

### Issue identified

The test revealed a mismatch between the folder name suggested by the
script and the folder name actually created by the installer. Two
similarly named folders were observed: one empty and another containing
the installed files.

This showed that the script should not assume the installer will use
exactly the suggested folder name. Detection of the actual installation
folder needed to be more robust.

## BETA5.1 --- Installation folder detection changes

BETA5.1 aimed to avoid creating the final game folder in advance and
instead allow the installer to create its own folder. The goal was to
identify the folder actually created and limit the permanent Defender
exclusion to that location.

Testing showed that the processor restoration routine could display a
success message even when the final values did not match the expected
reference values. A later query showed Boost `0` and maximum processor
state `99%`, while the test environment was expected to be Boost `2` and
maximum state `100%`.

The values were manually corrected on the test computer. This result led
to a stricter review of power-setting capture, restoration, and
verification.

## BETA5.2 --- Verified restoration and folder detection issue

BETA5.2 was prepared to capture the processor's AC/DC values, apply
temporary adjustments, and query the settings again after restoration.

The installation test reported **36 minutes and 18 seconds**, and
verification showed **41/41 files without errors**. However, the script
could not identify a single actual game folder and did not create a
permanent exclusion.

After the run, the game folder could not be found in the observed
destination. The exact cause was not established. Review of the
available code did not identify an explicit instruction intended to
delete `Games` or the game folder; therefore, the disappearance was not
conclusively attributed to the cleanup routine.

This incident reinforced the need to verify the final folder's existence
before considering a run complete and to ensure temporary cleanup cannot
affect the installation destination.

## BETA5.3 --- Successful full installation test

BETA5.3 introduced the bilingual revision and improvements to actual
game-folder detection, while retaining the SUBST drive, temporary
cleanup, and verified processor-setting restoration.

### Installation test

-   Destination drive: `G:` (SSD).
-   Destination folder: `G:\Games`.
-   Installer-reported duration: **36 minutes and 27 seconds**.
-   CRC verification: **41/41 files, zero errors**.
-   Actual game folder identified and preserved after cleanup.
-   `G:\Repack_Temp` removed.
-   SUBST virtual drive removed.
-   Temporary Defender exclusions removed.
-   Permanent exclusion limited to the identified actual game folder.
-   Windows Search started at the end.
-   Processor settings restored and verified: Boost `2/2`, maximum state
    `100/100%`.
-   The game was launched to its main menu.

This was the most complete documented installation test in the project
up to that point.

### Bilingual interface

The interface was observed in Portuguese (Portugal) and English. The
initial English preparation stage was visually checked and the displayed
messages were consistent with the selected language. A complete
installation in English was not performed.

## BETA5.4 --- Automatic shutdown after completion or cancellation

BETA5.4 was based on BETA5.3 and focused on console behaviour after the
installer finished or was cancelled.

A change was introduced to prevent the CMD window from depending on a
click to resume execution. The console's QuickEdit setting was also
handled to reduce the chance that accidental text selection could
suspend output and the countdown.

### Cancellation test

The installer was started and then cancelled without performing another
full installation. The user observed that cleanup and restoration ran
without clicking the CMD window and that the window closed
automatically.

The processor settings were confirmed to have returned to the test
environment's reference values: - Boost: `2` for AC and DC. - Maximum
processor state: `100%` for AC and DC.

This test validates the observed cancellation path in BETA5.4. Full
installation and game launch were validated in BETA5.3, not repeated in
BETA5.4.


## BETA5.5 to BETA5.8 --- Recovery development

After BETA5.4, development focused on protection against unexpected interruption. Several approaches were tried to record temporary session state, create a startup recovery task, and restore Windows settings if the main process stopped unexpectedly.

Issues were found in the recovery workflow and the implementation was revised. These intermediate builds should not be treated as final validated releases; confirmed results are documented for BETA5.9.

## BETA5.9 --- Recovery integrated into the BAT

BETA5.9 retains the BETA5.4 installation workflow and adds a recovery layer. The BAT itself generates the PowerShell recovery worker under `C:\ProgramData\RepackSafeInstaller`, records session state in `recovery.json`, and registers a scheduled task that runs as `SYSTEM` at Windows startup.

If the main process is interrupted, the recovery mechanism attempts to restore the original processor values, Windows Search state, temporary Defender exclusions, SUBST mapping, and temporary directory. If recovery cannot be verified, the journal and task are retained for another attempt and a new installation is blocked while recovery remains pending.

### BETA5.9 tests confirmed by the user

- Full installation completed successfully.
- The Repack Safe Installer process was forcibly terminated during an installation while the external installer remained open.
- Windows was restarted after the interruption.
- After startup, the temporary processor adjustments were no longer active.
- `recovery.json` was absent and the `RepackSafeInstaller-Recovery` scheduled task had been removed.

These results were observed on the documented test computer. They do not guarantee universal compatibility or recovery on every system.

## Documented test environment

  Component                         Environment
  --------------------------------- ---------------------------------
  Operating system                  Windows 11
  Build                             `10.0.26300.10075`
  Processor                         AMD Ryzen 7 5700X
  Cores / threads                   8 / 16
  Detected RAM                      32 GB
  Power plan                        Ultimate Performance
  GPU observed during launch test   NVIDIA GeForce RTX 3070 Ti 8 GB

## Project status

BETA5.9 passed the user-reported full-installation test and the forced-interruption/restart recovery test, including observed restoration of processor settings and removal of the recovery journal and scheduled task.

BETA5.3 demonstrated a successful full installation on the test
computer, including file verification, preservation of the final folder,
cleanup, and launch to the main menu.

BETA5.4 demonstrated the cancellation path with automatic cleanup, CMD
shutdown without a click, and processor-setting restoration.

These results are promising, but they were obtained in a limited test
environment. Compatibility with other computers, Windows versions, and
installers still requires community validation.

## Project principles

-   Do not distribute or host installers or installed content.
-   Keep the source code available for inspection.
-   Explain temporary changes made to Windows.
-   Attempt to restore original settings and verify the restoration.
-   Do not create permanent Defender exclusions based on assumed paths.
-   Document problems as well as successes.
-   Do not claim universal compatibility without supporting tests.

------------------------------------------------------------------------

**Project developed by Nuno Ricardo.**
