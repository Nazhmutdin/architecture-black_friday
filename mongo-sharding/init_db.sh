#!/bin/bash

sleep 2

docker compose exec -T configSrv mongosh --port 27017 --quiet <<EOF1
rs.initiate(
  {
    _id : "config_server",
       configsvr: true,
    members: [
      { _id : 0, host : "configSrv:27017" }
    ]
  }
)
EOF1

sleep 2

docker compose exec -T mongoShard1 mongosh --port 27018 --quiet <<EOF2
rs.initiate(
    {
      _id : "mongoShard1",
      members: [
        { _id : 0, host : "mongoShard1:27018" }
      ]
    }
)
EOF2

sleep 2

docker compose exec -T mongoShard2 mongosh --port 27019 --quiet <<EOF3
rs.initiate(
    {
      _id : "mongoShard2",
      members: [
        { _id : 1, host : "mongoShard2:27019" }
      ]
    }
  )
EOF3

sleep 3

docker compose exec -T mongo-router mongosh --port 27020 --quiet <<EOF4
sh.addShard("mongoShard1/mongoShard1:27018");
sh.addShard("mongoShard2/mongoShard2:27019");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insert({age:i, name:"ly"+i})
EOF4