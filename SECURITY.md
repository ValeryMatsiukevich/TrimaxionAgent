# Безопасность и проверка файлов / Security & verification

Текущая сборка (Release `v3.4.0`):

| Файл | Размер | SHA-256 | VirusTotal |
|---|---|---|---|
| `Trimaxion-Agent-Setup.exe` | 102081 КБ | `1a8484f11bed30ee883b6a4cffb8efd8631465dc2965aabada5c3dac0c6061da` | [отчёт](https://www.virustotal.com/gui/file/1a8484f11bed30ee883b6a4cffb8efd8631465dc2965aabada5c3dac0c6061da) |
| `Trimaxion-Agent-portable.zip` | 141730 КБ | `0a1787d6f5a99e8517e0bccfbf93e64d6111cc9a27b47407249d215680bd65d5` | [отчёт](https://www.virustotal.com/gui/file/0a1787d6f5a99e8517e0bccfbf93e64d6111cc9a27b47407249d215680bd65d5) |
| `trimaxion-checker.zip` | 6 КБ | `9806d5bb120181fcab7c8ea7f5a9f707a82363bddf225ec0634c993b31ca5cf1` | [отчёт](https://www.virustotal.com/gui/file/9806d5bb120181fcab7c8ea7f5a9f707a82363bddf225ec0634c993b31ca5cf1) |

## Как проверить (Windows)

PowerShell:

```powershell
Get-FileHash .\Trimaxion-Agent-Setup.exe -Algorithm SHA256
Get-FileHash .\Trimaxion-Agent-portable.zip -Algorithm SHA256
Get-FileHash .\trimaxion-checker.zip -Algorithm SHA256
```

Сверьте с таблицей выше (регистр букв не важен). Не совпало — не запускайте файл, напишите в чат поддержки.

Коротко — одна строка, если нужен только хэш:

```powershell
(Get-FileHash .\Trimaxion-Agent-Setup.exe -Algorithm SHA256).Hash
```

## Отчёт VirusTotal

Ссылка «отчёт» в таблице ведёт на страницу VirusTotal по хэшу файла: там видно, что ответили
70+ антивирусных движков ещё до скачивания. Отчёт существует, если файл этой сборки уже
загружали в VirusTotal; если страница пишет «файл не найден» — эта сборка ещё не загружалась,
тогда ориентируйтесь на сверку SHA-256.

Про ложные срабатывания — честно: у сборки нет платного сертификата подписи кода, поэтому
1–2 движка на эвристике иногда ругаются на неподписанный exe. Смотрите на ведущие движки
(Microsoft, Kaspersky, Bitdefender, ESET) и на число срабатываний: 0–2 из 70 при совпавшем
хэше — норма для неподписанных сборок. Ложное срабатывание Microsoft Defender снимается
бесплатно через форму Microsoft Security Intelligence (вариант «Software developer») —
обычно 24–48 часов.

## Что делает установленная программа

- Работает локально, телеметрии нет: API-ключи отправляются только на `api.bingx.com`
  (запросы подписываются ключом на вашем ПК).
- Ключ создаётся с правами «чтение + фьючерсы»; вывод средств выключен — этим ключом
  вывести деньги невозможно.
- Установщик и сборка не подписаны платным сертификатом (проект без бюджета), поэтому
  SmartScreen может показать предупреждение — это ожидаемо; сверяйте хэши.
- Активация офлайн-проверкой: приложение скачивает зашифрованный `license.bin` из этого
  релиза и сверяет с ним UID вашего API-ключа. Никаких сторонних серверов.

## Проверялка ключей

`checker/uid-launcher.bat` — запускатель из 5 строк; вся логика в `checker/uid.ps1`
(открытый текст, ~130 строк): два подписанных запроса к `api.bingx.com` (UID и баланс
фьючерсного счёта) и вывод результата. Откройте файл в Блокноте до запуска.

## Портативная версия

`Trimaxion-Agent-portable.zip` — та же программа без установщика: распакуйте в любую
папку и запустите `TrimaxionAgent.exe`. При первом запуске рядом создаётся `.env` только
с двумя ключами BingX. Хэш архива — в таблице выше.

## Пакетные менеджеры

Манифесты для `winget` лежат в `winget/`. Публикация в `microsoft/winget-pkgs`
выполняется отдельным PR владельцем; после принятия установка — `winget install Trimaxion.Agent`.

## Как сообщить о проблеме

Чат техподдержки: https://t.me/TrimaxionAgentChat · автор: https://t.me/Azvm9999
