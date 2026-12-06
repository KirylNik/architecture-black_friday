# mongo-sharding

MongoDB с шардированием: роутер `mongos_router`, конфиг-сервер `configSrv`, два шарда `shard1` и `shard2`. Приложение подключается к роутеру.

## Запуск

Все команды выполняются из папки `mongo-sharding`.

```shell
docker compose up -d
```

## Инициализация шардирования

```shell
./scripts/mongo-init.sh
```

Скрипт делает следующее:

1. Инициализирует replica set конфиг-сервера `config_server`.
2. Инициализирует replica set шардов `shard1` и `shard2`.
3. Добавляет шарды в роутер.
4. Включает шардирование базы `somedb` и коллекции `helloDoc` по хэшу поля `name`.
5. Заливает в коллекцию 1000 документов.

## Проверка

Откройте http://localhost:8080. Там видно общее количество документов и список шардов.

Количество документов в каждом шарде:

```shell
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval 'db.getSiblingDB("somedb").helloDoc.countDocuments()'
docker compose exec -T shard2 mongosh --port 27018 --quiet --eval 'db.getSiblingDB("somedb").helloDoc.countDocuments()'
```
