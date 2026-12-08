<# :
@echo off
title Repack Safe Installer

net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$c = (Get-Content -LiteralPath '%~f0' -Raw); Invoke-Expression $c"
set "PS_EXIT=%ERRORLEVEL%"
if not "%PS_EXIT%"=="0" (
    echo.
    echo PowerShell returned an unexpected error. The window will close automatically.
    timeout /t 5 /nobreak >nul
)
exit /b 0
#>


# ============================================================
# REPACK SAFE INSTALLER - BILINGUAL BETA5.9
# Author: Nuno Ricardo
# Languages: Portuguese (PT-PT) / English (EN)
# Based on BETA5.4 workflow with self-deploying recovery worker and startup recovery
# ============================================================

Add-Type -AssemblyName System.Windows.Forms
$Host.UI.RawUI.WindowTitle = "Repack Safe Installer"
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Prevent accidental QuickEdit text selection from suspending console output
# and the automatic cleanup/countdown while the installer is running.
try {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class RepackConsoleMode {
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
    public static void DisableQuickEdit() {
        IntPtr handle = GetStdHandle(-10); // STD_INPUT_HANDLE
        uint mode;
        if (handle != IntPtr.Zero && GetConsoleMode(handle, out mode)) {
            const uint ENABLE_QUICK_EDIT_MODE = 0x0040;
            const uint ENABLE_EXTENDED_FLAGS = 0x0080;
            mode = (mode & ~ENABLE_QUICK_EDIT_MODE) | ENABLE_EXTENDED_FLAGS;
            SetConsoleMode(handle, mode);
        }
    }
}
'@ -ErrorAction Stop
    [RepackConsoleMode]::DisableQuickEdit()
} catch {
    # This is a convenience safeguard; installation can continue if unavailable.
}

function Get-Text {
    param([string]$Key)
    $PT = @{
        "ChooseLanguage" = "SELECIONA O IDIOMA / SELECT LANGUAGE"
        "Portuguese" = "1 - Português"
        "English" = "2 - English"
        "InvalidLanguage" = "Opção inválida. Escolhe 1 ou 2."
        "Title" = "REPACK SAFE INSTALLER"
        "Subtitle" = "Desenvolvido por Nuno Ricardo"
        "NoExe" = "[ERRO] Não foi encontrado nenhum ficheiro executável (.exe)!"
        "PutBeside" = "Coloca este script na mesma pasta do instalador."
        "PressEnter" = "Prime ENTER para sair"
        "Detected" = "Instalador detetado"
        "WaitingFolder" = "A aguardar a seleção da pasta de destino..."
        "FolderDescription" = "Seleciona a raiz da unidade onde pretendes criar a pasta Games:"
        "Cancelled" = "[CANCELADO] Nenhuma pasta foi selecionada."
        "CheckingSpace" = "A verificar o espaço disponível em"
        "LowSpaceTitle" = "AVISO: POUCO ESPAÇO LIVRE"
        "RepackSize" = "Tamanho dos ficheiros de origem"
        "FreeSpace" = "Espaço livre"
        "Recommended" = "Espaço recomendado (estimativa)"
        "ContinueQuestion" = "Queres continuar mesmo assim? (S/N)"
        "Aborted" = "[CANCELADO] Instalação interrompida pelo utilizador."
        "RamDetected" = "Memória RAM detetada"
        "Destination" = "Disco selecionado / destino dos jogos"
        "TempFolder" = "Pasta temporária"
        "Shortening" = "A criar um caminho curto para a pasta de origem"
        "ConfigTemp" = "A configurar a pasta temporária"
        "Pagefile" = "A manter a configuração de memória virtual do Windows"
        "PagefileWarning" = "[INFO] A memória virtual existente será mantida; não será criado um ficheiro de paginação adicional que exigiria reinício."
        "Defender" = "A configurar exclusões do Microsoft Defender"
        "SystemTuning" = "A aplicar ajustes temporários ao processador"
        "Starting" = "A iniciar o instalador"
        "InstallIn" = "Indica esta pasta no instalador do jogo:"
        "KeepOpen" = "Aguarda que o instalador e os processos auxiliares terminem."
        "Complete" = "PROCESSO DO INSTALADOR TERMINADO - A EXECUTAR LIMPEZA"
        "SubstRemoved" = "Mapeamento de unidade virtual removido."
        "SearchStarted" = "Serviço de indexação iniciado."
        "PowerRestored" = "Definições originais do processador restauradas e verificadas."
        "PagefileRestored" = "Configuração de memória virtual processada."
        "DefenderRemoved" = "Exclusões temporárias selecionadas removidas."
        "TempRemoved" = "Pasta temporária removida."
        "Finished" = "Instalação concluída. Definições originais do processador restauradas."
        "Step" = "PASSO"
        "HighPriority" = "A iniciar o instalador e a monitorizar os descompressores..."
        "NoFreeDrive" = "Não foi encontrada uma letra de unidade livre para o caminho curto."
        "NoDestinationDrive" = "Não foi possível identificar a unidade de destino."
        "RootOnly" = "Seleciona a raiz da unidade (por exemplo E:\), não uma subpasta."
        "PowerPlanError" = "[ERRO] Não foi possível identificar o plano de energia ativo. A instalação foi cancelada para proteger o processador."
        "PowerCaptureError" = "[ERRO] Não foi possível guardar uma definição de energia. A instalação foi cancelada para evitar deixar o processador limitado."
        "PowerSaved" = "[OK] Valores originais de energia do processador guardados:"
        "PowerSavedDetail" = "Boost AC/DC: {0}/{1}; limite máximo AC/DC: {2}%/{3}%"
        "PowerWillRestore" = "Estes são os valores que serão repostos no final."
        "PowerAlreadyLimited" = "[AVISO] O processador já estava com Boost 0 e limite 99% antes de iniciar. Esses valores serão preservados."
        "GamesFolder" = "Pasta de jogos"
        "SuggestedGameFolder" = "Pasta sugerida para este jogo"
        "StepSubst" = "A criar um caminho curto para a pasta de origem"
        "StepTemp" = "A configurar a pasta temporária"
        "StepMemory" = "A manter as definições de memória virtual do Windows"
        "StepDefender" = "A configurar exclusões do Microsoft Defender"
        "StepCpu" = "A aplicar ajustes temporários ao processador"
        "StepInstaller" = "A iniciar o instalador"
        "TemporaryCpuApplied" = "[OK] Ajustes temporários aplicados: Boost 0 / limite máximo 99% (AC e DC)."
        "DefenderAddWarning" = "[AVISO] Não foi possível adicionar todas as exclusões do Microsoft Defender. A instalação vai continuar."
        "SearchStopWarning" = "[AVISO] Não foi possível parar o Windows Search. A instalação vai continuar."
        "SearchStartWarning" = "[AVISO] Não foi possível reiniciar o Windows Search."
        "SearchAlreadyStopped" = "O Windows Search já estava parado; o estado original foi preservado."
        "GenericError" = "[ERRO] Ocorreu um problema durante a preparação ou instalação. Consulta os avisos apresentados acima."
        "CriticalPowerError" = "[ERRO CRÍTICO] Não foi possível confirmar a reposição das definições de energia do processador."
        "PowerDoNotAssume" = "NÃO consideres a reposição concluída. Verifica as definições de energia antes de voltar a instalar."
        "PowerConfirmedDetail" = "Valores confirmados: Boost AC/DC {0}/{1}; limite AC/DC {2}%/{3}%"
        "RealGameExclusion" = "[OK] Exclusão permanente limitada à pasta real do jogo:"
        "GameFolderNotFound" = "[AVISO] Não foi possível identificar a pasta real do jogo. Não foi criada qualquer exclusão permanente."
        "DefenderUpdateWarning" = "[AVISO] Não foi possível atualizar as exclusões do Microsoft Defender."
        "TempDeleteWarning" = "[AVISO] Não foi possível remover completamente a pasta temporária."
        "InstallErrorEnd" = "O processo terminou com um erro. Consulta as mensagens acima."
        "PowerNotVerifiedEnd" = "A instalação terminou, mas a reposição das definições do processador NÃO foi confirmada."
        "PowerNotVerifiedWarning" = "ATENÇÃO: A reposição do processador NÃO foi validada. Verifica as definições de energia antes de voltares a utilizar o computador para outra instalação."
        "Closing" = "A fechar automaticamente em {0} segundos..."
        "VirtualDrive" = "Unidade virtual temporária"
        "TempPath" = "Pasta temporária"
        "SourcePath" = "Pasta de origem"
        "SelectedDrive" = "Unidade selecionada / destino dos jogos"
        "Ram" = "Memória RAM detetada"
        "DefenderRemovedDetail" = "Exclusões temporárias adicionadas por esta execução removidas."
        "PagefileInfo" = "Configuração de memória virtual existente preservada; não foi criado qualquer ficheiro de paginação adicional."
        "RestoreFailed" = "A reposição de uma ou mais definições de energia falhou."
    }
    $EN = @{
        "ChooseLanguage" = "SELECT LANGUAGE / SELECIONA O IDIOMA"
        "Portuguese" = "1 - Portugues"
        "English" = "2 - English"
        "InvalidLanguage" = "Invalid option. Choose 1 or 2."
        "Title" = "REPACK SAFE INSTALLER"
        "Subtitle" = "Developed by Nuno Ricardo"
        "NoExe" = "[ERROR] No executable installer (.exe) was found!"
        "PutBeside" = "Place this script in the same folder as the installer."
        "PressEnter" = "Press ENTER to exit"
        "Detected" = "Detected installer"
        "WaitingFolder" = "Waiting for destination folder selection..."
        "FolderDescription" = "Select the root of the drive where the Games folder will be created:"
        "Cancelled" = "[CANCELLED] No destination folder was selected."
        "CheckingSpace" = "Checking available space on"
        "LowSpaceTitle" = "WARNING: LOW FREE SPACE"
        "RepackSize" = "Source files size"
        "FreeSpace" = "Free space"
        "Recommended" = "Recommended space (estimate)"
        "ContinueQuestion" = "Do you want to continue anyway? (Y/N)"
        "Aborted" = "[CANCELLED] Installation aborted by the user."
        "RamDetected" = "Detected RAM"
        "Destination" = "Selected drive / games destination"
        "TempFolder" = "Temporary folder"
        "Shortening" = "Creating a short path for the source folder"
        "ConfigTemp" = "Configuring temporary folder"
        "Pagefile" = "Keeping the Windows virtual memory configuration"
        "PagefileWarning" = "[INFO] Existing virtual memory settings will be kept; no extra pagefile requiring a reboot will be created."
        "Defender" = "Configuring Microsoft Defender exclusions"
        "SystemTuning" = "Applying temporary processor adjustments"
        "Starting" = "Starting the installer"
        "InstallIn" = "Set this folder in the game installer:"
        "KeepOpen" = "Wait until the installer and helper processes finish."
        "Complete" = "INSTALLER PROCESS FINISHED - RUNNING CLEANUP"
        "SubstRemoved" = "Virtual drive mapping removed."
        "SearchStarted" = "Search indexing service started."
        "PowerRestored" = "Original processor power settings restored and verified."
        "PagefileRestored" = "Virtual memory configuration processed."
        "DefenderRemoved" = "Selected temporary exclusions removed."
        "TempRemoved" = "Temporary folder removed."
        "Finished" = "Installation complete. Original processor settings restored."
        "Step" = "STEP"
        "HighPriority" = "Starting installer and monitoring decompression processes..."
        "NoFreeDrive" = "No free drive letter was found for the short path."
        "NoDestinationDrive" = "Could not identify the destination drive."
        "RootOnly" = "Select the drive root (for example, E:\), not a subfolder."
        "PowerPlanError" = "[ERROR] Could not identify the active power plan. Installation was cancelled to protect the processor."
        "PowerCaptureError" = "[ERROR] Could not save a processor power setting. Installation was cancelled to avoid leaving the processor limited."
        "PowerSaved" = "[OK] Original processor power settings saved:"
        "PowerSavedDetail" = "Boost AC/DC: {0}/{1}; maximum processor state AC/DC: {2}%/{3}%"
        "PowerWillRestore" = "These are the values that will be restored at the end."
        "PowerAlreadyLimited" = "[WARNING] The processor was already set to Boost 0 and a 99% maximum before launch. Those values will be preserved."
        "GamesFolder" = "Games folder"
        "SuggestedGameFolder" = "Suggested game folder"
        "StepSubst" = "Creating a short path for the source folder"
        "StepTemp" = "Configuring the temporary folder"
        "StepMemory" = "Keeping the existing Windows virtual memory settings"
        "StepDefender" = "Configuring Microsoft Defender exclusions"
        "StepCpu" = "Applying temporary processor adjustments"
        "StepInstaller" = "Starting the installer"
        "TemporaryCpuApplied" = "[OK] Temporary adjustments applied: Boost 0 / maximum processor state 99% (AC and DC)."
        "DefenderAddWarning" = "[WARNING] Not all Microsoft Defender exclusions could be added. Installation will continue."
        "SearchStopWarning" = "[WARNING] Windows Search could not be stopped. Installation will continue."
        "SearchStartWarning" = "[WARNING] Windows Search could not be restarted."
        "SearchAlreadyStopped" = "Windows Search was already stopped; its original state was preserved."
        "GenericError" = "[ERROR] A problem occurred during preparation or installation. Check the messages above."
        "CriticalPowerError" = "[CRITICAL ERROR] The processor power settings could not be verified after restoration."
        "PowerDoNotAssume" = "Do NOT assume restoration succeeded. Check the power settings before starting another installation."
        "PowerConfirmedDetail" = "Verified values: Boost AC/DC {0}/{1}; maximum processor state AC/DC {2}%/{3}%"
        "RealGameExclusion" = "[OK] Permanent exclusion limited to the actual game folder:"
        "GameFolderNotFound" = "[WARNING] The actual game folder could not be identified. No permanent exclusion was created."
        "DefenderUpdateWarning" = "[WARNING] Microsoft Defender exclusions could not be updated."
        "TempDeleteWarning" = "[WARNING] The temporary folder could not be completely removed."
        "InstallErrorEnd" = "The process ended with an error. Check the messages above."
        "PowerNotVerifiedEnd" = "Installation finished, but processor power settings were NOT verified as restored."
        "PowerNotVerifiedWarning" = "WARNING: Processor restoration was NOT verified. Check the power settings before starting another installation."
        "Closing" = "Closing automatically in {0} seconds..."
        "VirtualDrive" = "Temporary virtual drive"
        "TempPath" = "Temporary folder"
        "SourcePath" = "Source folder"
        "SelectedDrive" = "Selected drive / games destination"
        "Ram" = "Detected RAM"
        "DefenderRemovedDetail" = "Temporary exclusions added by this run have been removed."
        "PagefileInfo" = "Existing virtual memory settings preserved; no additional paging file was created."
        "RestoreFailed" = "One or more processor power settings could not be restored."
    }
    if ($script:Language -eq "EN") { return $EN[$Key] }
    return $PT[$Key]
}

Clear-Host
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "              REPACK SAFE INSTALLER" -ForegroundColor White
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  1 - Português (Portugal)" -ForegroundColor White
Write-Host "  2 - English" -ForegroundColor White
do {
    $LanguageChoice = Read-Host "1 = Português (Portugal) | 2 = English"
} until ($LanguageChoice -in @("1","2"))
$script:Language = if ($LanguageChoice -eq "2") { "EN" } else { "PT" }

$RecoveryWorkerContent = @'
$ErrorActionPreference = "Stop"
$root = Join-Path $env:ProgramData "RepackSafeInstaller"
$journal = Join-Path $root "recovery.json"
$log = Join-Path $root "recovery.log"
$taskName = "RepackSafeInstaller-Recovery"

function Write-RecoveryLog {
    param([string]$Message, [string]$Level = "INFO")
    try {
        $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"), $Level, $Message
        Add-Content -LiteralPath $log -Value $line -Encoding UTF8
    } catch {}
}
function Invoke-RecoveryStep {
    param([string]$Name, [scriptblock]$Action)
    try {
        & $Action
        Write-RecoveryLog ("{0}: OK" -f $Name)
        return $true
    } catch {
        Write-RecoveryLog ("{0}: FAILED - {1}" -f $Name, $_.Exception.ToString()) "ERROR"
        return $false
    }
}

try {
    if (-not (Test-Path -LiteralPath $journal)) {
        Write-RecoveryLog "No recovery journal found; nothing to restore."
        try { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue } catch {}
        exit 0
    }

    $s = Get-Content -LiteralPath $journal -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    Write-RecoveryLog ("Recovery started. Status={0}; CreatedUtc={1}" -f $s.Status, $s.CreatedUtc)
    $allOk = $true

    # 1. Restore the exact original processor settings first.
    $powerOk = Invoke-RecoveryStep "Restore processor power settings" {
        $scheme = [string]$s.PowerSchemeGuid
        $subgroup = [string]$s.ProcessorSubgroupGuid
        if ([string]::IsNullOrWhiteSpace($scheme) -or [string]::IsNullOrWhiteSpace($subgroup)) { throw "Power scheme/subgroup GUID missing from journal." }
        foreach ($setting in @("PERFBOOSTMODE", "PROCTHROTTLEMAX")) {
            $guid = [string]$s.PowerSettingGuids.$setting
            if ([string]::IsNullOrWhiteSpace($guid)) { throw "Setting GUID missing: $setting" }
            foreach ($mode in @("AC", "DC")) {
                $key = "${mode}_$setting"
                $property = $s.SavedPower.PSObject.Properties[$key]
                if ($null -eq $property) { throw "Saved power value missing: $key" }
                $value = [int]$property.Value
                if ($mode -eq "AC") { & powercfg.exe /setacvalueindex $scheme $subgroup $guid $value | Out-Null }
                else { & powercfg.exe /setdcvalueindex $scheme $subgroup $guid $value | Out-Null }
                if ($LASTEXITCODE -ne 0) { throw "powercfg failed for $key (exit $LASTEXITCODE)." }
            }
        }
        & powercfg.exe /setactive $scheme | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "powercfg /setactive failed (exit $LASTEXITCODE)." }
    }
    if (-not $powerOk) { $allOk = $false }

    # 2. Verify AC/DC values using the stable AC/DC tokens, not localized labels.
    $verifyOk = Invoke-RecoveryStep "Verify processor power settings" {
        $scheme = [string]$s.PowerSchemeGuid
        $subgroup = [string]$s.ProcessorSubgroupGuid
        foreach ($setting in @("PERFBOOSTMODE", "PROCTHROTTLEMAX")) {
            $guid = [string]$s.PowerSettingGuids.$setting
            $output = (& powercfg.exe /query $scheme $subgroup $guid 2>&1 | Out-String)
            if ($LASTEXITCODE -ne 0) { throw "powercfg query failed for $setting." }
            foreach ($mode in @("AC", "DC")) {
                $key = "${mode}_$setting"
                $property = $s.SavedPower.PSObject.Properties[$key]
                if ($null -eq $property) { throw "Saved power value missing: $key" }
                $expected = [int]$property.Value
                $found = $false
                foreach ($line in ($output -split "`r?`n")) {
                    if ($line -match ("(?i)\b" + $mode + "\b") -and $line -match "0x([0-9a-f]{1,8})\s*$") {
                        $actual = [Convert]::ToInt32($Matches[1], 16)
                        if ($actual -eq $expected) { $found = $true }
                        break
                    }
                }
                if (-not $found) { throw "Power verification failed for $key; expected $expected." }
            }
        }
    }
    if (-not $verifyOk) { $allOk = $false }

    # 3. Restore Windows Search only when this run stopped it.
    if ([bool]$s.SearchStoppedByUs) {
        $searchOk = Invoke-RecoveryStep "Restore Windows Search" {
            $service = Get-Service -Name WSearch -ErrorAction Stop
            if ($service.Status -ne "Running") { Start-Service -Name WSearch -ErrorAction Stop }
            $service = Get-Service -Name WSearch -ErrorAction Stop
            if ($service.Status -ne "Running") { throw "WSearch is not Running after Start-Service." }
        }
        if (-not $searchOk) { $allOk = $false }
    } else { Write-RecoveryLog "Windows Search was not stopped by this run; left unchanged." }

    # 4. Remove only temporary Defender exclusions recorded as newly added.
    $defenderOk = Invoke-RecoveryStep "Restore Defender exclusions" {
        $paths = @($s.TempExclusionsToRemove | Where-Object { $_ -and $_.ToString().Trim() })
        if ($paths.Count -gt 0) {
            if (-not (Get-Command Get-MpPreference -ErrorAction SilentlyContinue)) { throw "Microsoft Defender PowerShell cmdlets are unavailable." }
            $current = @((Get-MpPreference -ErrorAction Stop).ExclusionPath)
            $toRemove = @()
            foreach ($path in $paths) { if ($current -contains [string]$path) { $toRemove += [string]$path } }
            if ($toRemove.Count -gt 0) {
                Remove-MpPreference -ExclusionPath $toRemove -ErrorAction Stop
            }
            $after = @((Get-MpPreference -ErrorAction Stop).ExclusionPath)
            foreach ($path in $paths) { if ($after -contains [string]$path) { throw "Temporary Defender exclusion remains: $path" } }
        }
    }
    if (-not $defenderOk) { $allOk = $false }

    # 5. Remove the SUBST mapping if it still exists; already absent is success.
    if ([bool]$s.SubstCreated -and $s.SubstDrive) {
        $substOk = Invoke-RecoveryStep "Remove SUBST mapping" {
            $drive = ([string]$s.SubstDrive).TrimEnd('\')
            $escaped = [regex]::Escape($drive)
            $listing = (& "$env:SystemRoot\System32\subst.exe" 2>&1 | Out-String)
            if ($listing -match ("(?im)^\s*" + $escaped + "\\:\s*=>")) {
                & "$env:SystemRoot\System32\subst.exe" $drive /d | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "subst /d failed for $drive (exit $LASTEXITCODE)." }
            }
            $after = (& "$env:SystemRoot\System32\subst.exe" 2>&1 | Out-String)
            if ($after -match ("(?im)^\s*" + $escaped + "\\:\s*=>")) { throw "SUBST mapping still exists for $drive." }
        }
        if (-not $substOk) { $allOk = $false }
    } else { Write-RecoveryLog "No SUBST mapping was created by this run." }

    # 6. Remove only the uniquely named temp directory recorded in the journal.
    if ([bool]$s.TempCreated -and $s.TempDir) {
        $tempOk = Invoke-RecoveryStep "Remove temporary directory" {
            $temp = [System.IO.Path]::GetFullPath([string]$s.TempDir)
            if ($temp -notmatch '^[A-Za-z]:\\Repack_Temp_[A-Za-z0-9_-]+\\?$') { throw "Refusing unexpected temp path: $temp" }
            if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
            if (Test-Path -LiteralPath $temp) { throw "Temporary directory still exists: $temp" }
        }
        if (-not $tempOk) { $allOk = $false }
    } else { Write-RecoveryLog "No temporary directory was created by this run." }

    if ($allOk) {
        Remove-Item -LiteralPath $journal -Force -ErrorAction Stop
        Write-RecoveryLog "All recorded recovery steps verified. Journal removed."
        try { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction Stop; Write-RecoveryLog "Recovery task removed." }
        catch { Write-RecoveryLog ("Could not remove recovery task: {0}" -f $_.Exception.Message) "WARN" }
        exit 0
    }

    Write-RecoveryLog "Recovery incomplete. Journal and scheduled task retained for another attempt." "ERROR"
    exit 2
} catch {
    Write-RecoveryLog ("FATAL ERROR: {0}`r`nStack: {1}" -f $_.Exception.ToString(), $_.ScriptStackTrace) "FATAL"
    exit 3
}

'@

# Always deploy the embedded recovery worker before checking for a pending journal.
# This makes the BAT fully self-contained: no external PS1 file is required.
$PendingRoot = Join-Path $env:ProgramData "RepackSafeInstaller"
$PendingWorker = Join-Path $PendingRoot "Recover-RepackSafeInstaller.ps1"
if (-not (Test-Path -LiteralPath $PendingRoot)) {
    New-Item -ItemType Directory -Path $PendingRoot -Force -ErrorAction Stop | Out-Null
}
& icacls.exe $PendingRoot /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not secure the recovery directory." }
[System.IO.File]::WriteAllText($PendingWorker, $RecoveryWorkerContent, (New-Object System.Text.UTF8Encoding($false)))

# Recover an interrupted previous run before allowing a new installation.
$PendingRoot = Join-Path $env:ProgramData "RepackSafeInstaller"
$PendingJournal = Join-Path $PendingRoot "recovery.json"
$PendingWorker = Join-Path $PendingRoot "Recover-RepackSafeInstaller.ps1"
if (Test-Path -LiteralPath $PendingJournal) {
    Clear-Host
    Write-Host "RECOVERY / RECUPERAÇÃO: previous session needs recovery." -ForegroundColor Yellow
    Write-Host "Restoring saved Windows settings / A repor as definições guardadas..." -ForegroundColor Cyan
    if (-not (Test-Path -LiteralPath $PendingWorker)) {
        Write-Host "Recovery worker missing / Ficheiro de recuperação em falta. Do not continue / Não continues." -ForegroundColor Red
        Read-Host "Press ENTER to close"
        exit 2
    }
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $PendingWorker
    if ($LASTEXITCODE -ne 0 -or (Test-Path -LiteralPath $PendingJournal)) {
        Write-Host "Recovery not verified / Recuperação não confirmada. A new installation is blocked / Nova instalação bloqueada." -ForegroundColor Red
        Read-Host "Press ENTER to close"
        exit 3
    }
    Write-Host "Previous session recovered / Sessão anterior recuperada com sucesso." -ForegroundColor Green
    Start-Sleep -Seconds 2
}

function Show-Header {
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "                   REPACK SAFE INSTALLER                    " -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ("              " + (Get-Text "Subtitle")) -ForegroundColor Gray
    Write-Host ""
}

Clear-Host
Show-Header

# 1. Find an executable in the script folder (same selection logic as v3)
$Origem = $env:SCRIPT_DIR
if ([string]::IsNullOrWhiteSpace($Origem)) {
    $Origem = (Get-Location).Path
}

$Executaveis = @(Get-ChildItem -LiteralPath $Origem -Filter "*.exe" -File -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -notmatch "Verify|QuickSFV|unins|dxwebsetup|vcredist|powershell|cmd"
})

if ($Executaveis.Count -eq 0) {
    Write-Host (Get-Text "NoExe") -ForegroundColor Red
    Write-Host (Get-Text "PutBeside") -ForegroundColor Gray
    Read-Host (Get-Text "PressEnter")
    exit 0
}

$SetupEscolhido = $Executaveis | Where-Object { $_.Name -match "^setup\.exe$" } | Select-Object -First 1
if (-not $SetupEscolhido) {
    $SetupEscolhido = $Executaveis | Sort-Object Length -Descending | Select-Object -First 1
}
$NomeExe = $SetupEscolhido.Name
Write-Host ((Get-Text "Detected") + " : ") -NoNewline -ForegroundColor Gray
Write-Host $NomeExe -ForegroundColor Green
Write-Host ""

# 2. Select destination
Write-Host (Get-Text "WaitingFolder") -ForegroundColor Yellow
$FolderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
$FolderBrowser.Description = Get-Text "FolderDescription"
$FolderBrowser.ShowNewFolderButton = $true

if ($FolderBrowser.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host (Get-Text "Cancelled") -ForegroundColor Red
    Start-Sleep -Seconds 2
    exit 0
}

$DestinoEscolhido = $FolderBrowser.SelectedPath.TrimEnd('\')
$Disco = [System.IO.Path]::GetPathRoot($FolderBrowser.SelectedPath).TrimEnd('\')
if (-not $Disco -or $Disco.Length -lt 2 -or $DestinoEscolhido -ine $Disco) {
    Write-Host (Get-Text "NoDestinationDrive") -ForegroundColor Red
    Write-Host (Get-Text "RootOnly") -ForegroundColor Yellow
    Start-Sleep -Seconds 4
    exit 0
}

# Suggest a clean per-game folder under <drive>:\Games; detect the actual folder after setup.
$DiscoRoot = $Disco + "\"
$GamesRoot = Join-Path $DiscoRoot "Games"
$SourceFolderName = Split-Path -Leaf $Origem
$GameFolderName = $SourceFolderName -replace '\s*\[[^\]]*\]\s*', ' ' -replace '(?i)\b(repack|fitgirl|dodi)\b', ''
$GameFolderName = ($GameFolderName -replace '[<>:"/\\|?*]', '').Trim().TrimEnd('.')
if ([string]::IsNullOrWhiteSpace($GameFolderName)) { $GameFolderName = [IO.Path]::GetFileNameWithoutExtension($NomeExe) }
$ProposedGameDir = Join-Path $GamesRoot $GameFolderName
$Suffix = 2
while (Test-Path -LiteralPath $ProposedGameDir) {
    $ProposedGameDir = Join-Path $GamesRoot ("{0} ({1})" -f $GameFolderName, $Suffix)
    $Suffix++
}
# Do not create the game's folder in advance: some installers normalize the
# product name (for example, dropping a leading "The") and create a different path.
$GameDir = $null
$TempDir = Join-Path $DiscoRoot ("Repack_Temp_" + [guid]::NewGuid().ToString("N").Substring(0,8))

# 3. Estimate available space (2.2x is a heuristic, not a guarantee)
Write-Host ((Get-Text "CheckingSpace") + " $Disco...") -ForegroundColor Gray
$TamanhoRepackBytes = (Get-ChildItem -LiteralPath $Origem -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
if (-not $TamanhoRepackBytes) { $TamanhoRepackBytes = 0 }
$TamanhoRepackGB = [math]::Round($TamanhoRepackBytes / 1GB, 1)
$EspacoRecomendadoGB = [math]::Round($TamanhoRepackGB * 2.2, 1)
$DriveLetter = $Disco.Substring(0,1)
$DriveInfo = Get-PSDrive -Name $DriveLetter -ErrorAction SilentlyContinue
$EspacoLivreGB = if ($DriveInfo) { [math]::Round($DriveInfo.Free / 1GB, 1) } else { 0 }

if ($EspacoLivreGB -lt $EspacoRecomendadoGB) {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Yellow
    Write-Host (Get-Text "LowSpaceTitle") -ForegroundColor Yellow
    Write-Host "============================================================" -ForegroundColor Yellow
    Write-Host ("  " + (Get-Text "RepackSize") + ": $TamanhoRepackGB GB") -ForegroundColor White
    Write-Host ("  " + (Get-Text "FreeSpace") + ": $EspacoLivreGB GB") -ForegroundColor Red
    Write-Host ("  " + (Get-Text "Recommended") + ": $EspacoRecomendadoGB GB (~2.2x)") -ForegroundColor Gray
    $answer = Read-Host (Get-Text "ContinueQuestion")
    if (($script:Language -eq "EN" -and $answer -notmatch "^[Yy]") -or ($script:Language -eq "PT" -and $answer -notmatch "^[Ss]")) {
        Write-Host (Get-Text "Aborted") -ForegroundColor Red
        Start-Sleep -Seconds 2
    exit 0
    }
}

# 4. Detect RAM and capture the exact original processor power settings.
# The installation adjustment is temporary: Boost OFF and maximum processor state 99%.
# Original AC/DC values and the active power plan are restored in finally.
$CompSys = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$RamGB = if ($CompSys) { [math]::Round($CompSys.TotalPhysicalMemory / 1GB) } else { 0 }

# Capture active power plan and all four values. Do not proceed if capture is incomplete.
$PowerSchemeGuid = $null
$SavedPower = @{}
$PowerRestoreVerified = $false
$activePower = (& powercfg.exe /getactivescheme 2>&1 | Out-String)
if ($activePower -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
    $PowerSchemeGuid = $Matches[1]
}
# Use explicit Windows GUIDs instead of aliases to avoid ambiguity.
$ProcessorSubgroupGuid = '54533251-82be-4824-96c1-47b60b740d00'
$PowerSettingGuids = @{
    'PERFBOOSTMODE' = 'be337238-0d82-4146-a960-4f3749d470c7'
    'PROCTHROTTLEMAX' = 'bc5038f7-23e0-4960-96da-33abaf5935ec'
}
function Get-PowerSettingIndex {
    param([string]$Scheme, [string]$Setting, [ValidateSet('AC','DC')][string]$Mode)
    $settingGuid = $PowerSettingGuids[$Setting]
    if (-not $settingGuid) { throw "Unknown processor power setting: $Setting" }
    $query = (& powercfg.exe /query $Scheme $ProcessorSubgroupGuid $settingGuid 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) { throw "powercfg query failed for $Setting ($Mode)." }
    $label = if ($Mode -eq 'AC') { 'Current AC Power Setting Index' } else { 'Current DC Power Setting Index' }
    $pattern = '(?im)^\s*' + [regex]::Escape($label) + ':\s*0x([0-9a-fA-F]+)\s*$'
    if ($query -match $pattern) { return [Convert]::ToInt32($Matches[1], 16) }
    throw "Could not parse $label for $Setting."
}
if (-not $PowerSchemeGuid) {
    Write-Host (Get-Text "PowerPlanError") -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit 0
}
$PowerCaptureFailed = $false
try {
    foreach ($setting in @('PERFBOOSTMODE','PROCTHROTTLEMAX')) {
        foreach ($mode in @('AC','DC')) {
            $value = Get-PowerSettingIndex -Scheme $PowerSchemeGuid -Setting $setting -Mode $mode
            if ($null -eq $value) { throw 'A processor power value could not be read.' }
            $SavedPower["${mode}_$setting"] = $value
        }
    }
} catch {
    $PowerCaptureFailed = $true
}
if ($PowerCaptureFailed -or $SavedPower.Count -ne 4) {
    Write-Host (Get-Text "PowerCaptureError") -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit 0
}
Write-Host (Get-Text "PowerSaved") -ForegroundColor Green
Write-Host ("     " + ((Get-Text "PowerSavedDetail") -f $SavedPower['AC_PERFBOOSTMODE'], $SavedPower['DC_PERFBOOSTMODE'], $SavedPower['AC_PROCTHROTTLEMAX'], $SavedPower['DC_PROCTHROTTLEMAX'])) -ForegroundColor Gray
Write-Host ("     " + (Get-Text "PowerWillRestore")) -ForegroundColor Gray
if ($SavedPower['AC_PERFBOOSTMODE'] -eq 0 -and $SavedPower['DC_PERFBOOSTMODE'] -eq 0 -and $SavedPower['AC_PROCTHROTTLEMAX'] -eq 99 -and $SavedPower['DC_PROCTHROTTLEMAX'] -eq 99) {
    Write-Host (Get-Text "PowerAlreadyLimited") -ForegroundColor Yellow
}

$SearchService = Get-Service -Name "WSearch" -ErrorAction SilentlyContinue
$SearchWasRunning = ($SearchService -and $SearchService.Status -eq "Running")

$VDrive = @("W:", "Y:", "V:", "X:") | Where-Object { -not (Test-Path $_) } | Select-Object -First 1
if (-not $VDrive) {
    Write-Host (Get-Text "NoFreeDrive") -ForegroundColor Red
    Start-Sleep -Seconds 4
    exit 0
}

# Create destination folders only after the user has accepted the space check.
if (-not (Test-Path -LiteralPath $GamesRoot)) {
    New-Item -ItemType Directory -Path $GamesRoot -Force -ErrorAction Stop | Out-Null
}
# Snapshot existing Games subfolders so the actual installer-created folder
# can be identified after setup finishes, without creating an empty duplicate.
$ExistingGameFolders = @()
if (Test-Path -LiteralPath $GamesRoot) {
    $ExistingGameFolders = @(Get-ChildItem -LiteralPath $GamesRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
}

Clear-Host
Show-Header
Write-Host ((Get-Text "Detected") + ": $NomeExe") -ForegroundColor Green
Write-Host ((Get-Text "Ram") + ": $RamGB GB") -ForegroundColor Green
Write-Host ((Get-Text "SelectedDrive") + ": $Disco ($EspacoLivreGB GB)") -ForegroundColor Green
Write-Host ((Get-Text "GamesFolder") + ": " + $GamesRoot) -ForegroundColor Green
Write-Host ((Get-Text "SuggestedGameFolder") + ": " + $ProposedGameDir) -ForegroundColor Green
Write-Host ((Get-Text "TempPath") + ": $TempDir") -ForegroundColor Green
Write-Host ""

# State flags allow cleanup to remove only resources created by this run.
$SubstCreated = $false
$TempCreated = $false
$DefenderAdded = $false
$TempExclusionsToRemove = @()
$InstallerStarted = $false
$SearchStoppedByUs = $false
$OriginalTemp = $env:TEMP
$OriginalTmp = $env:TMP
$OriginalLocation = (Get-Location).Path
$TrackedPids = New-Object 'System.Collections.Generic.HashSet[int]'
$InstallError = $null


# ============================================================
# BETA5.9 ADDITIVE RECOVERY LAYER
# The BETA5.4 installation workflow remains in place. This layer
# records original state and registers a SYSTEM recovery task
# before the first system change.
# ============================================================
$RecoveryRoot = Join-Path $env:ProgramData "RepackSafeInstaller"
$RecoveryJournal = Join-Path $RecoveryRoot "recovery.json"
$RecoveryWorker = Join-Path $RecoveryRoot "Recover-RepackSafeInstaller.ps1"
$RecoveryTaskName = "RepackSafeInstaller-Recovery"
$RecoveryRegistered = $false
$RecoveryState = [ordered]@{
    SchemaVersion = 1
    CreatedUtc = [DateTime]::UtcNow.ToString('o')
    UpdatedUtc = [DateTime]::UtcNow.ToString('o')
    Status = "PREPARED"
    PowerSchemeGuid = $PowerSchemeGuid
    ProcessorSubgroupGuid = $ProcessorSubgroupGuid
    PowerSettingGuids = $PowerSettingGuids
    SavedPower = $SavedPower
    SearchWasRunning = [bool]$SearchWasRunning
    SearchStoppedByUs = $false
    SubstDrive = $VDrive
    SubstCreated = $false
    TempDir = $TempDir
    TempCreated = $false
    TempExclusionsToRemove = @()
}

function Write-RecoveryJournal {
    param([Parameter(Mandatory=$true)]$State)
    if (-not (Test-Path -LiteralPath $RecoveryRoot)) {
        New-Item -ItemType Directory -Path $RecoveryRoot -Force -ErrorAction Stop | Out-Null
    }
    $State.UpdatedUtc = [DateTime]::UtcNow.ToString('o')
    $json = $State | ConvertTo-Json -Depth 8
    $tmp = Join-Path $RecoveryRoot ("recovery." + [guid]::NewGuid().ToString('N') + ".tmp")
    try {
        [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $RecoveryJournal) {
            # Replace on the same volume; if Replace is unavailable, use Move after preserving old file.
            try {
                [System.IO.File]::Replace($tmp, $RecoveryJournal, $null, $true)
            } catch {
                $backup = $RecoveryJournal + ".bak"
                if (Test-Path -LiteralPath $backup) { Remove-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue }
                Move-Item -LiteralPath $RecoveryJournal -Destination $backup -Force -ErrorAction Stop
                try { Move-Item -LiteralPath $tmp -Destination $RecoveryJournal -Force -ErrorAction Stop }
                catch {
                    if (Test-Path -LiteralPath $backup) { Move-Item -LiteralPath $backup -Destination $RecoveryJournal -Force -ErrorAction SilentlyContinue }
                    throw
                }
                Remove-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue
            }
        } else {
            [System.IO.File]::Move($tmp, $RecoveryJournal)
        }
    } finally {
        if (Test-Path -LiteralPath $tmp) {
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        }
    }
}


# Recovery worker was deployed at startup, before pending recovery was checked.

# Persist the original values before creating the recovery task or applying any tweak.
Write-RecoveryJournal -State $RecoveryState

$taskCommand = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $RecoveryWorker + '"'
& schtasks.exe /Create /TN $RecoveryTaskName /SC ONSTART /RU SYSTEM /RL HIGHEST /TR $taskCommand /F | Out-Null
if ($LASTEXITCODE -ne 0) {
    Remove-Item -LiteralPath $RecoveryJournal -Force -ErrorAction SilentlyContinue
    throw "Could not register the independent recovery task. No system tuning will be applied."
}
$RecoveryRegistered = $true


try {
    # 5. Prepare environment.
    Write-Host ("[1/6] " + (Get-Text "StepSubst") + " ($VDrive)...") -ForegroundColor White
    & "$env:SystemRoot\System32\subst.exe" $VDrive $Origem
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$VDrive\")) {
        throw "SUBST could not create the virtual source drive."
    }
    $SubstCreated = $true
    $RecoveryState.SubstCreated = $true
    Write-RecoveryJournal -State $RecoveryState

    Write-Host ("[2/6] " + (Get-Text "StepTemp") + "...") -ForegroundColor White
    if (-not (Test-Path -LiteralPath $TempDir)) {
        New-Item -ItemType Directory -Path $TempDir -Force -ErrorAction Stop | Out-Null
        $TempCreated = $true
        $RecoveryState.TempCreated = $true
        Write-RecoveryJournal -State $RecoveryState
    }
    $env:TEMP = $TempDir
    $env:TMP = $TempDir

    Write-Host ("[3/6] " + (Get-Text "StepMemory") + "...") -ForegroundColor White
    Write-Host ("      " + (Get-Text "PagefileWarning")) -ForegroundColor DarkYellow

    Write-Host ("[4/6] " + (Get-Text "StepDefender") + "...") -ForegroundColor White
    # Temporary exclusions for source, SUBST path and temp. Only this game's folder persists.
    try {
        $RequestedExclusions = @($Origem, "$VDrive\", $TempDir)
        $ExistingExclusions = @((Get-MpPreference -ErrorAction Stop).ExclusionPath)
        $TemporaryCandidates = @($Origem, "$VDrive\", $TempDir)
        $TempExclusionsToRemove = @($TemporaryCandidates | Where-Object {
            $candidate = $_
            -not ($ExistingExclusions | Where-Object { $_ -ieq $candidate })
        })
        $RecoveryState.TempExclusionsToRemove = @($TempExclusionsToRemove)
        Write-RecoveryJournal -State $RecoveryState
        Add-MpPreference -ExclusionPath $RequestedExclusions -ErrorAction Stop
        $DefenderAdded = $true
    } catch {
        Write-Host (Get-Text "DefenderAddWarning") -ForegroundColor DarkYellow
    }

    Write-Host ("[5/6] " + (Get-Text "StepCpu") + "...") -ForegroundColor White
    # Keep the known installation workaround, but only after successful capture above.
    $RecoveryState.Status = "TUNING_AND_INSTALLING"
    Write-RecoveryJournal -State $RecoveryState
    & powercfg.exe /setacvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $($PowerSettingGuids['PERFBOOSTMODE']) 0 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply temporary AC Boost setting.' }
    & powercfg.exe /setdcvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $($PowerSettingGuids['PERFBOOSTMODE']) 0 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply temporary DC Boost setting.' }
    & powercfg.exe /setacvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $($PowerSettingGuids['PROCTHROTTLEMAX']) 99 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply temporary AC processor limit.' }
    & powercfg.exe /setdcvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $($PowerSettingGuids['PROCTHROTTLEMAX']) 99 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply temporary DC processor limit.' }
    & powercfg.exe /setactive $PowerSchemeGuid | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not activate the temporary power settings.' }
    Write-Host (Get-Text "TemporaryCpuApplied") -ForegroundColor Yellow
    if ($SearchWasRunning) {
        try {
            Stop-Service -Name "WSearch" -Force -ErrorAction Stop
            $SearchStoppedByUs = $true
            $RecoveryState.SearchStoppedByUs = $true
            Write-RecoveryJournal -State $RecoveryState
        } catch {
            Write-Host (Get-Text "SearchStopWarning") -ForegroundColor DarkYellow
        }
    }

    Write-Host ("[6/6] " + (Get-Text "StepInstaller") + "...") -ForegroundColor White
    Write-Host ""
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ((Get-Text "InstallIn") + " '$ProposedGameDir'.") -ForegroundColor Yellow
    Write-Host (Get-Text "KeepOpen") -ForegroundColor Yellow
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""

    # 6. Start installer and monitor descendants, retaining observed PIDs even if parents exit.
    Set-Location "$VDrive\"
    Write-Host (Get-Text "HighPriority") -ForegroundColor Cyan
    $Processo = Start-Process -FilePath "$VDrive\$NomeExe" -PassThru -ErrorAction Stop
    $InstallerStarted = $true
    try { $Processo.PriorityClass = "High" } catch {}
    $RootPid = [int]$Processo.Id
    $IdlePolls = 0

    do {
        Start-Sleep -Seconds 1
        $allProc = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue)
        $byPid = @{}
        foreach ($proc in $allProc) { $byPid[[int]$proc.ProcessId] = $proc }

        $descendants = New-Object 'System.Collections.Generic.HashSet[int]'
        $changed = $true
        while ($changed) {
            $changed = $false
            foreach ($proc in $allProc) {
                $pidNow = [int]$proc.ProcessId
                $parentNow = [int]$proc.ParentProcessId
                if (($parentNow -eq $RootPid -or $descendants.Contains($parentNow) -or $TrackedPids.Contains($parentNow)) -and
                    -not $TrackedPids.Contains($pidNow) -and -not $descendants.Contains($pidNow)) {
                    [void]$descendants.Add($pidNow)
                    $changed = $true
                }
            }
        }

        foreach ($childPid in $descendants) {
            [void]$TrackedPids.Add([int]$childPid)
            $child = $byPid[[int]$childPid]
            if ($child -and $child.Name -match '^cls-(magic2|srep|lolz).*_x64\.exe$') {
                try {
                    $childProc = Get-Process -Id $childPid -ErrorAction Stop
                    if ($childProc.PriorityClass -ne "High") { $childProc.PriorityClass = "High" }
                } catch {}
            }
        }

        $rootAlive = $byPid.ContainsKey($RootPid)
        $trackedAlive = @($TrackedPids | Where-Object { $byPid.ContainsKey([int]$_) }).Count -gt 0
        if (-not $rootAlive -and -not $trackedAlive) { $IdlePolls++ } else { $IdlePolls = 0 }
    } while ($rootAlive -or $trackedAlive -or $IdlePolls -lt 15)
}
catch {
    $InstallError = $_
    Write-Host ""
    Write-Host (Get-Text "GenericError") -ForegroundColor Red
}
finally {
    # 7. Always restore system state and remove temporary resources, even after errors.
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host (Get-Text "Complete") -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""

    try { Set-Location $env:SystemDrive } catch {}
    $RecoveryCleanupVerified = $true

    if ($SubstCreated) {
        & "$env:SystemRoot\System32\subst.exe" $VDrive /d | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host ("[OK] " + (Get-Text "SubstRemoved")) -ForegroundColor Green
        } else {
            $RecoveryCleanupVerified = $false
        }
    }

    if ($SearchStoppedByUs) {
        try {
            Start-Service -Name "WSearch" -ErrorAction Stop
            Write-Host ("[OK] " + (Get-Text "SearchStarted")) -ForegroundColor Green
        } catch {
            $RecoveryCleanupVerified = $false
            Write-Host (Get-Text "SearchStartWarning") -ForegroundColor DarkYellow
        }
    } elseif (-not $SearchWasRunning) {
        Write-Host ("[OK] " + (Get-Text "SearchAlreadyStopped")) -ForegroundColor Green
    }

    # Restore environment variables inherited by this PowerShell process.
    $env:TEMP = $OriginalTemp
    $env:TMP = $OriginalTmp
    try { Set-Location $OriginalLocation } catch {}

    # Restore exact original AC/DC processor values and verify them before countdown.
    try {
        if (-not $PowerSchemeGuid -or $SavedPower.Count -ne 4) {
            throw 'Original processor power settings were not fully captured.'
        }
        foreach ($setting in @('PERFBOOSTMODE','PROCTHROTTLEMAX')) {
            foreach ($mode in @('AC','DC')) {
                $saved = [int]$SavedPower["${mode}_$setting"]
                $settingGuid = $PowerSettingGuids[$setting]
                if ($mode -eq 'AC') {
                    & powercfg.exe /setacvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $settingGuid $saved | Out-Null
                } else {
                    & powercfg.exe /setdcvalueindex $PowerSchemeGuid $ProcessorSubgroupGuid $settingGuid $saved | Out-Null
                }
                if ($LASTEXITCODE -ne 0) { throw "Failed to restore $setting ($mode)." }
            }
        }
        & powercfg.exe /setactive $PowerSchemeGuid | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Failed to reactivate the original power plan.' }

        $PowerRestoreVerified = $true
        foreach ($setting in @('PERFBOOSTMODE','PROCTHROTTLEMAX')) {
            foreach ($mode in @('AC','DC')) {
                $actual = Get-PowerSettingIndex -Scheme $PowerSchemeGuid -Setting $setting -Mode $mode
                $expected = [int]$SavedPower["${mode}_$setting"]
                if ($null -eq $actual -or $actual -ne $expected) {
                    $PowerRestoreVerified = $false
                    throw "Verification failed for $setting ($mode). Expected $expected; got $actual."
                }
            }
        }
        Write-Host ("[OK] " + (Get-Text "PowerRestored")) -ForegroundColor Green
        Write-Host ("     " + ((Get-Text "PowerConfirmedDetail") -f $SavedPower['AC_PERFBOOSTMODE'], $SavedPower['DC_PERFBOOSTMODE'], $SavedPower['AC_PROCTHROTTLEMAX'], $SavedPower['DC_PROCTHROTTLEMAX'])) -ForegroundColor Gray
    } catch {
        $PowerRestoreVerified = $false
        Write-Host (Get-Text "CriticalPowerError") -ForegroundColor Red
        Write-Host (Get-Text "PowerDoNotAssume") -ForegroundColor Red
    }
    Write-Host ("[OK] " + (Get-Text "PagefileInfo")) -ForegroundColor Green

    # Identify the real installation folder created by the setup program.
    # Installers may normalize the displayed product name, so never assume the
    # suggested folder is the final path and never leave an exclusion on an empty folder.
    $NewGameFolders = @()
    if (Test-Path -LiteralPath $GamesRoot) {
        $NewGameFolders = @(Get-ChildItem -LiteralPath $GamesRoot -Directory -ErrorAction SilentlyContinue | Where-Object {
            $ExistingGameFolders -notcontains $_.FullName -and
            (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue | Select-Object -First 1)
        })
    }
    if ($NewGameFolders.Count -eq 1) {
        $GameDir = $NewGameFolders[0].FullName
    } elseif ($NewGameFolders.Count -gt 1) {
        # If setup created multiple top-level folders, choose the one containing
        # the greatest total file size; this normally identifies the game root.
        $FolderSizes = foreach ($folder in $NewGameFolders) {
            $bytes = (Get-ChildItem -LiteralPath $folder.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            [pscustomobject]@{ Path = $folder.FullName; Bytes = [long]$bytes }
        }
        $GameDir = ($FolderSizes | Sort-Object Bytes -Descending | Select-Object -First 1).Path
    }

    # Remove temporary exclusions and retain only the detected, non-empty game folder.
    try {
        if ($TempExclusionsToRemove.Count -gt 0) {
            Remove-MpPreference -ExclusionPath $TempExclusionsToRemove -ErrorAction SilentlyContinue
        }
        if ($GameDir -and (Test-Path -LiteralPath $GameDir)) {
            Add-MpPreference -ExclusionPath $GameDir -ErrorAction Stop
            Write-Host ((Get-Text "RealGameExclusion") + " $GameDir") -ForegroundColor Green
        } else {
            Write-Host (Get-Text "GameFolderNotFound") -ForegroundColor DarkYellow
        }
        Write-Host ("[OK] " + (Get-Text "DefenderRemoved")) -ForegroundColor Green
    } catch {
        $RecoveryCleanupVerified = $false
        Write-Host (Get-Text "DefenderUpdateWarning") -ForegroundColor DarkYellow
    }

    # Remove Repack_Temp only if it is the dedicated folder used by this run.
    if (Test-Path -LiteralPath $TempDir) {
        try { Remove-Item -LiteralPath $TempDir -Recurse -Force -ErrorAction Stop } catch {}
    }
    if (-not (Test-Path -LiteralPath $TempDir)) {
        Write-Host ("[OK] " + (Get-Text "TempRemoved")) -ForegroundColor Green
    } else {
        $RecoveryCleanupVerified = $false
        Write-Host (Get-Text "TempDeleteWarning") -ForegroundColor DarkYellow
    }

    # Remove recovery protection only when all critical restoration/cleanup checks pass.
    $tempCleanupOk = -not (Test-Path -LiteralPath $TempDir)
    if ($PowerRestoreVerified -and $tempCleanupOk -and $RecoveryCleanupVerified) {
        try {
            Remove-Item -LiteralPath $RecoveryJournal -Force -ErrorAction Stop
            if ($RecoveryRegistered) {
                & schtasks.exe /Delete /TN $RecoveryTaskName /F | Out-Null
            }
            # Keep the recovery worker file for the next run; it is overwritten safely.
        } catch {
            Write-Host "[WARNING] Recovery journal/task could not be fully removed; recovery remains armed." -ForegroundColor Yellow
        }
    } else {
        $RecoveryState.Status = "RECOVERY_PENDING"
        try { Write-RecoveryJournal -State $RecoveryState } catch {}
        Write-Host "[WARNING] Recovery protection remains active because cleanup was not fully verified." -ForegroundColor Yellow
    }
}

Write-Host ""
if ($InstallError) {
    Write-Host (Get-Text "InstallErrorEnd") -ForegroundColor Yellow
} elseif ($PowerRestoreVerified) {
    Write-Host (Get-Text "Finished") -ForegroundColor Green
} else {
    Write-Host (Get-Text "PowerNotVerifiedEnd") -ForegroundColor Yellow
}
if (-not $PowerRestoreVerified) {
    Write-Host (Get-Text "PowerNotVerifiedWarning") -ForegroundColor Red
}
for ($seconds = 5; $seconds -ge 1; $seconds--) {
    Write-Host ((Get-Text "Closing") -f $seconds) -ForegroundColor Gray
    Start-Sleep -Seconds 1
}
    exit 0