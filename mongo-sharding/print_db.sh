#!/bin/bash

docker compose exec -T mongo-router mongosh --port 27020 --quiet <<EOF1
use somedb
db.helloDoc.countDocuments()
EOF1

docker compose exec -T mongoShard1 mongosh --port 27018 --quiet <<EOF2
use somedb
db.helloDoc.countDocuments()
EOF2

docker compose exec -T mongoShard2 mongosh --port 27019 --quiet <<EOF3
use somedb
db.helloDoc.countDocuments()
EOF3