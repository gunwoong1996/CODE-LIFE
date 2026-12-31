$ErrorActionPreference = 'Stop'
$dest = Join-Path $PSScriptRoot '../game/python.bin'
$url = 'https://www.python.org/ftp/python/3.15.3/python-3.15.3-embed-amd64.zip'
$expected = '7A81E95E5D28752C0A22B3EB6511738CE22749C78D58785BCD41678477B1BE50'
if (Test-Path -LiteralPath $dest) {
    $current = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
    if ($current -eq $expected) { return }
    if ($current -ne '76F238F606250C87C6BEAC75DCCD35EE99070A13490555936ABB6CB64ECCE3D0') {
        throw 'Unexpected python.bin. Check the file before replacing it.'
    }
}
$temp = "$dest.$([guid]::NewGuid()).tmp"
try {
    Invoke-WebRequest -Uri $url -OutFile $temp
    if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -ne $expected) {
        throw 'Unexpected Python package checksum'
    }
    Move-Item -LiteralPath $temp -Destination $dest -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
}
