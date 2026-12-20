#Requires -Version 5.1

# https://learn.microsoft.com/en-us/deployedge/configure-microsoft-edge

Write-Output "Do not allow Microsoft Edge to pre-launch at Windows startup, when the system is idle, and each time Microsoft Edge is closed"
Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\MicrosoftEdge\Main' -ValueName 'AllowPrelaunch' -Type 'REG_DWORD' -Data '0'

Write-Output "Do not allow Microsoft Edge to start and load the Start and New Tab page at Windows startup and each time Microsoft Edge is closed"
Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\MicrosoftEdge\TabPreloader' -ValueName 'AllowTabPreloading' -Type 'REG_DWORD' -Data '0'

#region MicrosoftEdgeUpdate.exe
    # https://joji.me/en-us/blog/understanding-the-edge-and-edge-webview2-update-logs

    Write-Output "Control updater's communication ONLY with Configuration Service"
    # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#updaterexperimentationandconfigurationservicecontrol
    Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\EdgeUpdate' -ValueName 'UpdaterExperimentationAndConfigurationServiceControl' -Type 'REG_DWORD' -Data '2'

    Write-Output "Let users update all Edge apps on metered connections"
    # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#meteredupdatesdefault
    Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\EdgeUpdate' -ValueName 'MeteredUpdatesDefault' -Type 'REG_DWORD' -Data '2'

    $EdgeApps = @{
        '0D50BFEC-CD6A-4F9A-964C-C7416E3ACB10' = 'Edge Dev';
        '2CD8A007-E189-409D-A2C8-9AF4EF3C72AA' = 'Edge Beta';
        '56EB18F8-B008-4CBD-B6D2-8C97FE7E9062' = 'Edge Stable';
        '65C35B14-6C1D-4122-AC46-7148CC9D6497' = 'Edge Canary';
        'C50565E9-CCCF-44B4-BA15-5AC5C6569197' = 'Copilot'
    }

    $EdgeApps.Keys | ForEach-Object -Process {
        Write-Output "Do not allow installation for Microsoft $($EdgeApps[$_]) over MicrosoftEdgeUpdate.exe"
        # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#allow-installation
        # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#allow-installation-2
        Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\EdgeUpdate' -ValueName "Install{${_}}" -Type 'REG_DWORD' -Data '0'

        Write-Output "Override update policy for Microsoft $($EdgeApps[$_]) over MicrosoftEdgeUpdate.exe"
        # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#update-policy-override
        # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#update-policy-override-2
        Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\EdgeUpdate' -ValueName "Update{${_}}" -Type 'REG_DWORD' -Data '0'
    }

    # https://forums.mydigitallife.net/threads/force-edge-canary-on-windows-7-to-be-default-browser-possible.81234/post-1582143
    Write-Output "Override (redirect) channels cdp names"
    # https://ntlite.com/community/threads/ntlite-v2-3-8-8889-doesnt-fully-remove-edge-unlike-8850.3007/post-28529
    '64', '86' | ForEach-Object -Process {
        $arch = $_
        '', 'Wow6432Node\' | ForEach-Object -Process {
            $wow = $_
            '', '-zdp', '-critical' | ForEach-Object -Process {
                Set-RegistryValue "HKLM\zSOFTWARE\${wow}Microsoft\EdgeUpdateDev\CdpNames" -ValueName "msedge-stable-win-x${arch}${_}" -Type 'REG_SZ' -Data "msedge-internal-win-x${arch}"
            }
        }
    }
#endregion

#region Microsoft Edge WebView2
    # https://developer.microsoft.com/en-us/microsoft-edge/webview2/

    Write-Output "Control updater's communication ONLY with Configuration Service"
    # https://learn.microsoft.com/en-us/deployedge/microsoft-edge-update-policies#updaterexperimentationandconfigurationservicecontrol
    Set-RegistryValue 'HKLM\zSOFTWARE\Policies\Microsoft\Edge\WebView2' -ValueName 'ExperimentationAndConfigurationServiceControl' -Type 'REG_DWORD' -Data '1'
#endregion