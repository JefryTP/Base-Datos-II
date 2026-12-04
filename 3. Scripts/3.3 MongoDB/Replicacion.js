// Comandos de arranque en terminal (Windows):
// mongod --replSet rsCargaSegura --port 27017 --dbpath C:\data\rs0 --bind_ip localhost
// mongod --replSet rsCargaSegura --port 27018 --dbpath C:\data\rs1 --bind_ip localhost
// mongod --replSet rsCargaSegura --port 27019 --dbpath C:\data\rs2 --bind_ip localhost

// Inicializar Replica Set en nodo primario (puerto 27017):
rs.initiate({
  _id: "rsCargaSegura",
  members: [
    { _id: 0, host: "localhost:27017" },
    { _id: 1, host: "localhost:27018" },
    { _id: 2, host: "localhost:27019", arbiterOnly: true }
  ]
});
rs.status();

// Escritura en primario y lectura verificada en secundario (puerto 27018):
use cargasegura_nosql;
db.inventarios_mudanza.insertOne({ viaje_id: 9999, distrito_origen: "Ate", items: [] });

db.getMongo().setReadPref("secondary");
use cargasegura_nosql;
db.inventarios_mudanza.find({ viaje_id: 9999 });