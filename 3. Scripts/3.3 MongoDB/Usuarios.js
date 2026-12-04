use cargasegura_nosql;

// 1. Administrador: admin_cargasegura (Cristian Alberto Cajahuanca Alania)
db.createUser({
  user: 'admin_cargasegura',
  pwd: '********',
  roles: [{ role: 'dbOwner', db: 'cargasegura_nosql' }]
});
db.grantRolesToUser('admin_cargasegura', [{ role: 'dbOwner', db: 'cargasegura_nosql' }]);

// 2. Auditor solo lectura: auditor_siniestros (Sebastián Johan Omonte Revilla)
db.createUser({
  user: 'auditor_siniestros',
  pwd: '********',
  roles: [{ role: 'read', db: 'cargasegura_nosql' }]
});