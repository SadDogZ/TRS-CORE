вход на сервак
ssh f0658645@141.8.193.176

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