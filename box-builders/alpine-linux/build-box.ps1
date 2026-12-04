$ErrorActionPreference = 'Stop'

$keyPath = Join-Path $env:TEMP ('alpine-packer-' + [guid]::NewGuid().ToString('N'))
$httpKey = Join-Path $PSScriptRoot 'packer\http\rootkey'
$createdHttpKey = $false

try {
    if (Test-Path -LiteralPath $httpKey) {
        throw 'packer\http\rootkey already exists; remove it and retry.'
    }

    $metadata = [Text.Encoding]::UTF8.GetString(
        (Invoke-WebRequest -UseBasicParsing -Uri 'https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/x86_64/latest-releases.yaml').Content
    )
    $release = [regex]::Match(
        $metadata,
        '(?s)title: "Virtual".*?file: ([^\r\n]+).*?sha256: ([0-9a-f]{64})'
    )
    if (-not $release.Success) {
        throw 'Could not find Alpine Virtual ISO metadata.'
    }

    $keyProcessInfo = New-Object System.Diagnostics.ProcessStartInfo
    $keyProcessInfo.FileName = 'ssh-keygen.exe'
    $keyProcessInfo.Arguments = '-q -t ed25519 -N "" -f "' + $keyPath + '"'
    $keyProcessInfo.UseShellExecute = $false
    $keyProcess = [System.Diagnostics.Process]::Start($keyProcessInfo)
    $keyProcess.WaitForExit()
    if ($keyProcess.ExitCode -ne 0) {
        throw 'Could not create the temporary Packer SSH key.'
    }

    [IO.File]::WriteAllText(
        $httpKey,
        [IO.File]::ReadAllText($keyPath + '.pub').Trim(),
        [Text.Encoding]::ASCII
    )
    $createdHttpKey = $true

    $env:PKR_VAR_alpine_iso_file = $release.Groups[1].Value.Trim()
    $env:PKR_VAR_alpine_iso_sha256 = $release.Groups[2].Value
    $env:PKR_VAR_root_ssh_private_key_file = $keyPath

    Write-Host ('Building with Alpine ISO: ' + $env:PKR_VAR_alpine_iso_file)

    & packer init 'packer\alpine.pkr.hcl'
    if ($LASTEXITCODE -ne 0) {
        throw 'Packer plugin initialization failed.'
    }

    & packer validate 'packer\alpine.pkr.hcl'
    if ($LASTEXITCODE -ne 0) {
        throw 'Packer validation failed.'
    }

    & packer build -force 'packer\alpine.pkr.hcl'
    if ($LASTEXITCODE -ne 0) {
        throw 'Packer build failed.'
    }
}
finally {
    Remove-Item -LiteralPath $keyPath -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath ($keyPath + '.pub') -ErrorAction SilentlyContinue
    if ($createdHttpKey) {
        Remove-Item -LiteralPath $httpKey -ErrorAction SilentlyContinue
    }
}
