$ErrorActionPreference = 'Stop'
$dest = Join-Path $PSScriptRoot '../game/python.bin'
$url = 'https://www.python.org/ftp/python/3.13.12/python-3.13.12-embed-amd64.zip'
$expected = '76F238F606250C87C6BEAC75DCCD35EE99070A13490555936ABB6CB64ECCE3D0'
if (-not (Test-Path -LiteralPath $dest)) {
    Invoke-WebRequest -Uri $url -OutFile $dest
}
if ((Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash -ne $expected) {
    throw 'Unexpected checksum for python.bin'
}
