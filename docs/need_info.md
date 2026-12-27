вход на сервак
ssh f0658645@141.8.193.176
cd ~/domains/wfrd-trs-core.ru/

количество файлов в проекте
find ~/domains/wfrd-trs-core.ru -type f | wc -l 

Deploy
1)npm run build -w @app/web
2) Загружаешь:
- app/api
- app/web/dist (содержимое сборки)
- shared
- package.json
- package-lock.json
3) не заменять .env
4) cmd
    cd ~/domains/wfrd-trs-core.ru
    npm install
    npx prisma generate -w @app/api
    npm run migrate:deploy -w @app/api
5)  Перезапустить приложение
    cd ~/domains/wfrd-trs-core.ru/app/api
    mkdir -p tmp
    touch tmp/restart.txt



Скрипт deploy.ps1 готов. Синтаксис серверной части и сборку бандла я проверил, но целиком на вашем сервере он ещё не запускался.

Настройка, один раз

Положите deploy.ps1 в корень локального проекта, рядом с package.json.
Откройте его в Блокноте и впишите IP вместо IP_СЕРВЕРА.
Настройте вход без пароля. Выполните в PowerShell на компьютере:
powershell
ssh-keygen -t ed25519          # на все вопросы Enter; если ключ уже есть, не перезаписывайте
$server = "f0658645@IP_СЕРВЕРА"
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub | ssh $server "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"

Такой ключ без пароля даёт доступ к серверу любому, кто получит его файл, поэтому никому его не передавайте.

Каждый деплой

powershell
cd C:\путь\к\проекту
powershell -ExecutionPolicy Bypass -File .\deploy.ps1

Скрипт отправляет app, shared и файлы package*.json, собирает проект и перезапускает его. .env, uploads, .htaccess и файлы Google он не заменяет. Перед обновлением старая версия сохраняется в ~/domains/trs-backup.tar.gz (только последняя).

Что учесть

Если меняли структуру базы (schema.prisma), скрипт миграции не применяет. Сначала сделайте копию базы в phpMyAdmin, затем на сервере выполните npm run migrate:deploy -w @app/api.
Все правки делайте локально: изменения кода прямо на сервере будут перезаписаны.