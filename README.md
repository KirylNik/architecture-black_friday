# pymongo-api

Итоговый стенд лежит в папке `sharding-repl-cache`: MongoDB с двумя шардами, у каждого шарда три реплики, и кеширование в Redis. Промежуточные этапы лежат в `mongo-sharding` (только шардирование) и `mongo-sharding-repl` (шардирование и репликация).

Схема решения: `schema.drawio`, итоговый вариант на листе «5. CDN» (картинка `schema-5-cdn.png`).

## Как запустить

```shell
cd sharding-repl-cache
docker compose up -d
./scripts/mongo-init.sh
```

Скрипт настраивает репликацию конфиг-сервера и шардов, добавляет шарды в роутер, включает шардирование коллекции `somedb.helloDoc` и заливает 1000 документов.

## Как проверить

Откройте в браузере http://localhost:8080. Приложение покажет топологию `Sharded`, 1000 документов в `helloDoc`, два шарда по три ноды и `"cache_enabled": true`.

Реплики и количество документов в каждом шарде, а также проверку скорости кеша смотрите в `sharding-repl-cache/README.md`.

Если проект запущен на виртуальной машине, вместо localhost используйте её внешний IP:

```shell
curl --silent http://ifconfig.me
```

Документация API: http://localhost:8080/docs
