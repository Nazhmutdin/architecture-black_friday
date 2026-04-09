#!/bin/bash

docker compose exec -T mongo-router mongosh --port 27024 --quiet <<EOF
use somedb

print("--- Sharding Status ---");
sh.status();
print("\n");

print("--- Shard Distribution for somedb.helloDoc ---");
db.helloDoc.getShardDistribution();
print("\n");

print("--- Total Documents in somedb.helloDoc ---");
let documentCount = db.helloDoc.count();
print("Total documents: " + documentCount);
EOF
