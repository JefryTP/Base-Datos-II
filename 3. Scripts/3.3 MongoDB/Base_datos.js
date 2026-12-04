use cargasegura_nosql;
const distritos = ["Ate", "Miraflores", "San Isidro", "Los Olivos", "Chorrillos"];
const tipos = ["DANO", "ROBO", "PERDIDA"];

for (let i = 1; i <= 500; i++) {
  db.inventarios_mudanza.insertOne({
    viaje_id: i,
    cliente_id: i,
    distrito_origen: distritos[i % 5],
    items: [
      { descripcion: "TV 55 pulgadas #" + i, fragil: true, valor_estimado: NumberDecimal("1200.00") },
      { descripcion: "Sofa 3 cuerpos #" + i, fragil: false, valor_estimado: NumberDecimal("850.00") }
    ]
  });

  db.polizas_mudanza.insertOne({
    poliza_id: 1000 + i,
    viaje_id: i,
    cliente_id: i,
    cobertura: i % 2 === 0 ? "TOTAL" : "BASICA",
    fecha_emision: new Date("2026-11-14T10:00:00Z"),
    vigencia: new Date("2026-11-15T10:00:00Z"),
    estado: "VIGENTE"
  });

  db.reclamos_siniestros.insertOne({
    reclamo_id: i,
    poliza_id: 1000 + i,
    tipo_incidente: tipos[i % 3],
    monto_reclamado: NumberDecimal(String(400 + (i % 900))),
    fecha_reclamo: new Date("2026-11-14T18:00:00Z"),
    estado_evaluacion: i % 4 === 0 ? "CERRADO" : "EN_EVALUACION"
  });
}