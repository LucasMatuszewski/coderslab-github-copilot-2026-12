<#
.SYNOPSIS
    Temporary PowerShell session with glab logged in to the training GitLab.

.DESCRIPTION
    Optional helper for GitLab courses. Your company glab login stays untouched:
    the script uses a temporary GLAB_CONFIG_DIR, clears inherited GitLab tokens for the
    session, asks for the token in a hidden field, checks the account with `glab api user`
    and opens a child PowerShell session. After `exit` it restores the previous variables
    and deletes the temporary directory. The token never goes into process arguments,
    history or a file.

    The token is in this session's GITLAB_TOKEN variable, so Codex started in it can see it.
    This is deliberate: the `elevated` sandbox on Windows runs as a different user and
    cannot read the glab token from Windows Credential Manager.

.EXAMPLE
    .\glab-course-session.ps1 -GitLabHost gitlab.example.com -Project group/project -MergeRequest 1
#>
param(
    [Parameter(Mandatory = $true)][string]$GitLabHost,
    [string]$Project,
    [int]$MergeRequest
)

$ErrorActionPreference = 'Stop'
$GitLabHost = ($GitLabHost -replace '^https?://', '') -replace '/.*$', ''
$glab = (Get-Command glab -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$temporaryConfig = Join-Path ([System.IO.Path]::GetTempPath()) ('glab-course-' + [guid]::NewGuid())
$settings = @{
    GLAB_CONFIG_DIR          = $temporaryConfig
    GITLAB_HOST              = $GitLabHost
    GITLAB_API_HOST          = $GitLabHost
    GITLAB_REPO              = $null
    GLAB_API_PROTOCOL        = 'https'
    GLAB_ENABLE_CI_AUTOLOGIN = 'false'
    GLAB_DEBUG               = 'false'
    GLAB_DEBUG_HTTP          = 'false'
    GLAB_SKIP_TLS_VERIFY     = 'false'
    GLAB_CHECK_UPDATE        = 'false'
    GITLAB_TOKEN             = $null
    GITLAB_ACCESS_TOKEN      = $null
    OAUTH_TOKEN              = $null
    CI_JOB_TOKEN             = $null
    GITLAB_SUBFOLDER         = $null
    GIT_ASKPASS              = $null
    SSH_ASKPASS              = $null
    GIT_TERMINAL_PROMPT      = '1'
}
if ($Project) {
    $settings['GITLAB_REPO'] = "https://$GitLabHost/$Project"
}
$previous = @{}
foreach ($name in $settings.Keys) {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}

try {
    foreach ($name in $settings.Keys) {
        [Environment]::SetEnvironmentVariable($name, $settings[$name], 'Process')
    }
    [System.IO.Directory]::CreateDirectory($temporaryConfig) | Out-Null
    $secureToken = Read-Host 'Training GitLab token' -AsSecureString
    $env:GITLAB_TOKEN = [Net.NetworkCredential]::new('', $secureToken).Password
    if (-not $env:GITLAB_TOKEN) {
        throw 'The token is empty.'
    }
    $response = & $glab api user --hostname $GitLabHost
    if ($LASTEXITCODE -ne 0) {
        throw "glab api user exited with code $LASTEXITCODE. Check the host and the token."
    }
    $account = $response | ConvertFrom-Json
    Write-Host "Training GitLab $GitLabHost, account $($account.username)."
    if ($Project) {
        Write-Host "Default project: $Project."
    }
    if ($MergeRequest) {
        Write-Host 'Commands for the exercise:'
        Write-Host "  glab mr view $MergeRequest --comments"
        Write-Host "  glab mr diff $MergeRequest"
    }
    Write-Host 'Start Codex in this session. Close it with exit.'
    & (Get-Process -Id $PID).Path -NoProfile
}
finally {
    foreach ($name in $settings.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process')
    }
    if (Test-Path -LiteralPath $temporaryConfig) {
        Remove-Item -LiteralPath $temporaryConfig -Recurse -Force
    }
}
