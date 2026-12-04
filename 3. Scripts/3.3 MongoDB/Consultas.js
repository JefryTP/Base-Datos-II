db.inventarios_mudanza.aggregate([
  { $unwind: "$items" },
  { $match: { "items.fragil": true } },
  { $group: { _id: "$distrito_origen", total_articulos_fragiles: { $sum: 1 }, valor_riesgo_fragil: { $sum: "$items.valor_estimado" } } },
  { $sort: { valor_riesgo_fragil: -1 } }
]);

db.reclamos_siniestros.find(
  { monto_reclamado: { $gt: 500 }, estado_evaluacion: { $ne: "CERRADO" } },
  { reclamo_id: 1, poliza_id: 1, tipo_incidente: 1, monto_reclamado: 1, _id: 0 }
).sort({ monto_reclamado: -1 });

db.reclamos_siniestros.aggregate([
  { $group: { _id: "$tipo_incidente", total_reclamos: { $sum: 1 }, monto_total: { $sum: "$monto_reclamado" } } },
  { $sort: { monto_total: -1 } }
]);