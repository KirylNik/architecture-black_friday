#!/bin/bash
set -e

wait_for() {
  until docker compose exec -T "$1" mongosh --port "$2" --quiet --eval 'db.adminCommand("ping").ok' >/dev/null 2>&1; do
    sleep 1
  done
}

wait_primary() {
  until [ "$(docker compose exec -T "$1" mongosh --port "$2" --quiet --eval 'db.hello().isWritablePrimary')" = "true" ]; do
    sleep 1
  done
}

wait_for configSrv 27019
docker compose exec -T configSrv mongosh --port 27019 --quiet <<EOF
rs.initiate({ _id: "config_server", configsvr: true, members: [{ _id: 0, host: "configSrv:27019" }] })
EOF

for shard in shard1 shard2; do
  for node in 1 2 3; do
    wait_for $shard-$node 27018
  done
  docker compose exec -T $shard-1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: "$shard",
  members: [
    { _id: 0, host: "$shard-1:27018" },
    { _id: 1, host: "$shard-2:27018" },
    { _id: 2, host: "$shard-3:27018" }
  ]
})
EOF
done

wait_primary configSrv 27019
wait_primary shard1-1 27018
wait_primary shard2-1 27018
wait_for mongos_router 27017

docker compose exec -T mongos_router mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1/shard1-1:27018,shard1-2:27018,shard1-3:27018")
sh.addShard("shard2/shard2-1:27018,shard2-2:27018,shard2-3:27018")
sh.enableSharding("somedb")
sh.shardCollection("somedb.helloDoc", { name: "hashed" })
use somedb
for (var i = 0; i < 1000; i++) db.helloDoc.insertOne({ age: i, name: "ly" + i })
db.helloDoc.countDocuments()
EOF
