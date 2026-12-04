use cargasegura_nosql;

db.createCollection("inventarios_mudanza");
db.createCollection("polizas_mudanza");
db.createCollection("reclamos_siniestros");

db.inventarios_mudanza.createIndex({ viaje_id: 1 });
db.inventarios_mudanza.createIndex({ "items.fragil": 1 });

db.polizas_mudanza.createIndex({ poliza_id: 1 }, { unique: true });
db.polizas_mudanza.createIndex({ viaje_id: 1 });

db.reclamos_siniestros.createIndex({ reclamo_id: 1 }, { unique: true });
db.reclamos_siniestros.createIndex({ poliza_id: 1 });