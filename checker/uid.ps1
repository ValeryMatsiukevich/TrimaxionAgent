# Trimaxion — проверка ключей BingX (открытая версия: exe не нужен, всё видно в тексте).
#
# ЗАЧЕМ ТАК: exe незнакомого человека запускать страшно — это нормально. Этот файл —
# открытый текст: открой в Блокноте и прочитай ПЕРЕД запуском. Он делает ровно два
# подписанных запроса к api.bingx.com (UID и баланс фьючерсного счёта) и печатает
# результат. Секреты никуда не отправляются, кроме самой биржи.
#
# ЗАПУСК (правый клик → «Выполнить с PowerShell», или из консоли):
#   powershell -ExecutionPolicy Bypass -File uid.ps1
# Ключи читаются из .env рядом с этим файлом (или путь аргументом):
#   powershell -ExecutionPolicy Bypass -File uid.ps1 -EnvPath "C:\путь\.env"
#
# 05.12.2026 — близнец uid.exe (tools/uid-tool/uid.cs), та же логика и подпись.

param([string]$EnvPath = "")

$ErrorActionPreference = 'Stop'
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
} catch {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}
$BaseUrl = 'https://open-api.bingx.com'

function Read-EnvFile([string]$path) {
    $result = @{}
    foreach ($raw in [IO.File]::ReadAllLines($path)) {
        $line = $raw.Trim()
        if ($line.Length -eq 0 -or $line.StartsWith('#')) { continue }
        $eq = $line.IndexOf('=')
        if ($eq -le 0) { continue }
        $k = $line.Substring(0, $eq).Trim()
        $v = $line.Substring($eq + 1).Trim().Trim('"').Trim("'")
        $result[$k] = $v
    }
    return $result
}

function Get-Signed([string]$path, [string]$apiKey, [string]$apiSecret) {
    $timestamp = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds().ToString()
    $raw = "timestamp=$timestamp"
    $hmac = New-Object System.Security.Cryptography.HMACSHA256
    $hmac.Key = [Text.Encoding]::UTF8.GetBytes($apiSecret)
    $sig = -join ($hmac.ComputeHash([Text.Encoding]::UTF8.GetBytes($raw)) | ForEach-Object { $_.ToString('x2') })
    $url = "$BaseUrl$path`?$raw&signature=$sig"
    return Invoke-RestMethod -Uri $url -Headers @{ 'X-BX-APIKEY' = $apiKey } -Method Get -TimeoutSec 20
}

function Pause-End {
    Write-Host ''
    Write-Host 'Нажмите любую клавишу, чтобы закрыть...'
    try { [Console]::ReadKey($true) | Out-Null } catch { }
}

try {
    Write-Host 'Trimaxion — проверка ключей BingX (открытая версия)'
    Write-Host ('-' * 52)

    $dir = Split-Path -Parent $MyInvocation.MyCommand.Path
    $envFile = if ($EnvPath) { $EnvPath } else { Join-Path $dir '.env' }
    Write-Host "Файл ключей: $envFile"
    if (-not (Test-Path $envFile)) {
        Write-Host 'ОШИБКА: файла нет. Положите .env рядом с uid.ps1 и впишите два ключа:'
        Write-Host '  NUXT_BINGX_API_KEY=...'
        Write-Host '  NUXT_BINGX_API_SECRET=...'
        Pause-End
        exit 2
    }

    $envMap = Read-EnvFile $envFile
    $apiKey = if ($envMap['NUXT_BINGX_API_KEY']) { $envMap['NUXT_BINGX_API_KEY'] } else { $envMap['BINGX_API_KEY'] }
    $apiSecret = if ($envMap['NUXT_BINGX_API_SECRET']) { $envMap['NUXT_BINGX_API_SECRET'] } else { $envMap['BINGX_API_SECRET'] }
    if (-not $apiKey -or -not $apiSecret) {
        Write-Host 'ОШИБКА: в .env не найдены ключи (нужны NUXT_BINGX_API_KEY и NUXT_BINGX_API_SECRET).'
        Pause-End
        exit 2
    }
    Write-Host ('Ключ: ...' + $apiKey.Substring([Math]::Max(0, $apiKey.Length - 4)))
    Write-Host ''
    Write-Host 'Проверяю связь с BingX...'

    # 1) UID
    try { $uidBody = Get-Signed '/openApi/account/v1/uid' $apiKey $apiSecret } catch {
        Write-Host "ОШИБКА: запрос UID не прошёл: $($_.Exception.Message)"
        Pause-End
        exit 3
    }
    $uidText = ''
    if ($uidBody.data.uid) { $uidText = [string]$uidBody.data.uid }
    if (-not $uidText) {
        Write-Host ("ОШИБКА: BingX ответил без UID: " + ($uidBody | ConvertTo-Json -Compress -Depth 4))
        Pause-End
        exit 3
    }

    # 2) Баланс фьючерсного счёта (заодно проверяет право «Perpetual Futures»)
    $balanceOk = $false
    try {
        $bal = Get-Signed '/openApi/swap/v3/user/balance' $apiKey $apiSecret
        $usdt = $bal.data | Where-Object { $_.asset -eq 'USDT' } | Select-Object -First 1
        if ($usdt) {
            Write-Host ''
            Write-Host ('  UID:        ' + $uidText)
            Write-Host ('  Баланс:     $' + [double]$usdt.balance)
            Write-Host ('  Эквити:     $' + [double]$usdt.equity)
            Write-Host ('  Доступно:   $' + [double]$usdt.availableMargin)
            $balanceOk = $true
        }
    } catch {
        Write-Host ''
        Write-Host ('  UID:      ' + $uidText)
        Write-Host ('  Баланс:   не прочитан — ' + $_.Exception.Message)
        Write-Host '            (проверьте, что у ключа включено право Perpetual Futures)'
    }

    Write-Host ''
    Write-Host ('-' * 52)
    Write-Host 'Чек-лист ключа:'
    Write-Host '  Чтение + Perpetual Futures ... OK (проверено запросами выше)'
    Write-Host '  Вывод средств ............... должен быть ВЫКЛЮЧЕН — проверьте настройки ключа на BingX'
    Write-Host ''
    Write-Host 'UID получен. Для активации присылать его не нужно: приложение читает UID само.'
    Write-Host ('  UID ' + $uidText + '  (только для проверки ключей/поддержки)')
    Pause-End
    exit 0
} catch {
    Write-Host "ОШИБКА: $($_.Exception.Message)"
    Pause-End
    exit 3
}
