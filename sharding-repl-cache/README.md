# sharding-repl-cache

MongoDB с шардированием и репликацией и кеширование в Redis. Роутер `mongos_router`, конфиг-сервер `configSrv`, два шарда, каждый из которых replica set из трёх нод: `shard1-1`, `shard1-2`, `shard1-3` и `shard2-1`, `shard2-2`, `shard2-3`. Приложение подключается к роутеру и кеширует ответы в `redis`.

## Запуск

Все команды выполняются из папки `sharding-repl-cache`.

```shell
docker compose up -d
```

## Инициализация шардирования и репликации

```shell
./scripts/mongo-init.sh
```

Скрипт делает следующее:

1. Инициализирует replica set конфиг-сервера `config_server`.
2. Для каждого шарда инициализирует replica set из трёх нод: `shard1` из `shard1-1`, `shard1-2`, `shard1-3` и `shard2` из `shard2-1`, `shard2-2`, `shard2-3`.
3. Добавляет шарды в роутер.
4. Включает шардирование базы `somedb` и коллекции `helloDoc` по хэшу поля `name`.
5. Заливает в коллекцию 1000 документов.

Redis отдельной настройки не требует, приложение подключается к нему через `REDIS_URL`.

## Проверка

Откройте http://localhost:8080. Там видно общее количество документов, список шардов с тремя нодами у каждого и `"cache_enabled": true`.

Реплики каждого шарда и их роли:

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet --eval 'rs.status().members.map(m => m.name + " " + m.stateStr)'
docker compose exec -T shard2-1 mongosh --port 27018 --quiet --eval 'rs.status().members.map(m => m.name + " " + m.stateStr)'
```

Количество документов в каждом шарде:

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet --eval 'db.getSiblingDB("somedb").helloDoc.countDocuments()'
docker compose exec -T shard2-1 mongosh --port 27018 --quiet --eval 'db.getSiblingDB("somedb").helloDoc.countDocuments()'
```

Кеш: первый вызов идёт в MongoDB и занимает около секунды, повторные в течение минуты отдаются из Redis быстрее 100 мс.

```shell
for i in 1 2 3; do curl -s -o /dev/null -w "%{time_total}s\n" http://localhost:8080/helloDoc/users; done
```
