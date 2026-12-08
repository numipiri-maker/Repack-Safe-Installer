# Changelog

## BETA5.9

- Added an embedded PowerShell recovery worker generated automatically by the BAT.
- Added a recovery journal at `C:\ProgramData\RepackSafeInstaller\recovery.json`.
- Added a Windows startup scheduled task running as `SYSTEM` to attempt recovery after unexpected interruption or restart.
- Added recovery logging and step-by-step verification.
- Recovery attempts to restore processor AC/DC settings, Windows Search state, temporary Defender exclusions, SUBST mapping, and the session temporary directory.
- Keeps recovery state and blocks a new installation when recovery is not fully verified.
- User-reported tests: successful full installation and successful recovery after forced termination and Windows restart.

## BETA5.4

- Previous published baseline, focused on automatic CMD completion after installation or cancellation.
- See the project history for earlier installation, restoration, and cancellation tests.
