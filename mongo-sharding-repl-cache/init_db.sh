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

sleep 5

docker compose exec -T mongoShard1-primary mongosh --port 27018 --quiet <<EOF2
rs.initiate(
    {
      _id : "mongoShard1",
      members: [
        { _id : 0, host : "mongoShard1-primary:27018" },
        { _id : 1, host : "mongoShard1-1:27019" },
        { _id : 2, host : "mongoShard1-2:27020" }
      ]
    }
)
EOF2

sleep 5

docker compose exec -T mongoShard2-primary mongosh --port 27021 --quiet <<EOF3
rs.initiate(
    {
      _id : "mongoShard2",
      members: [
        { _id : 0, host : "mongoShard2-primary:27021" },
        { _id : 1, host : "mongoShard2-1:27022" },
        { _id : 2, host : "mongoShard2-2:27023" }
      ]
    }
  )
EOF3

sleep 5

docker compose exec -T mongo-router mongosh --port 27024 --quiet <<EOF4
sh.addShard("mongoShard1/mongoShard1-primary:27018");
sh.addShard("mongoShard2/mongoShard2-primary:27021");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insert({age:i, name:"ly"+i})
EOF4