# Деплой одной командой. Положите файл в корень проекта (рядом с package.json).
$Server = 'f0658645@IP_СЕРВЕРА'        # <-- впишите IP из панели
$Remote = 'domains/wfrd-trs-core.ru'
$Url    = 'https://wfrd-trs-core.ru'

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Check($step) { if ($LASTEXITCODE -ne 0) { throw "Ошибка на шаге: $step" } }

$remoteScript = @'
set -e
cd ~/domains/wfrd-trs-core.ru
tar -czf ../trs-backup.tar.gz --exclude=node_modules --exclude=uploads app shared public_html package.json package-lock.json
rm -rf app/web/src app/api/src shared/core shared/ui
tar -xzf deploy.tar.gz
npm install
npm run db:generate
npm run build
npx esbuild app/api/src/passenger.ts --bundle --platform=node --format=esm --packages=external --alias:@app/shared=./shared/core/index.ts --outfile=app/api/dist/passenger.js
sed -i 's#\.\./\.\./\.\./web/dist/#../../web/dist/#' app/api/dist/passenger.js
cp app/web/dist/index.html app/web/dist/app.js app/web/dist/app.css public_html/
mkdir -p app/api/tmp
touch app/api/tmp/restart.txt
rm deploy.tar.gz deploy.sh
'@

$tmp = Join-Path $env:TEMP 'deploy.sh'
[IO.File]::WriteAllText($tmp, $remoteScript.Replace("`r", ''))

Write-Host '1/3 Упаковка...'
tar -czf deploy.tar.gz --exclude=node_modules --exclude=dist --exclude=tmp --exclude=uploads --exclude=.env* app shared package.json package-lock.json
Check 'упаковка'

Write-Host '2/3 Отправка...'
scp deploy.tar.gz $tmp "${Server}:$Remote/"
Check 'отправка'
Remove-Item deploy.tar.gz

Write-Host '3/3 Сборка на сервере...'
ssh $Server "bash -l $Remote/deploy.sh"
Check 'сборка на сервере'

Start-Sleep -Seconds 3
$r = Invoke-RestMethod "$Url/api/health"
if ($r.ok) { Write-Host 'Готово, сайт работает.' -ForegroundColor Green }
