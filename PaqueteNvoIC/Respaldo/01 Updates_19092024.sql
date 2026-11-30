/***************ACTUALIZACION DE CONTACTOS*********************/
/**********COMS********************/

--Historico
Update ContD SET ContactoEspecifico = m.Proveedor FROM ContD d
--select * FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN LomasHist.dbo.Compra m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL

--Base productiva
Update ContD SET ContactoEspecifico = m.Proveedor FROM ContD d
--select * FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN Compra m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL

/**********GAS********************/

--Historico
Update d SET ContactoEspecifico = m.Acreedor FROM ContD d
--SELECT * FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN LomasHist.dbo.Gasto m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' --AND D.Ejercicio= 2012
AND d.ContactoEspecifico IS NULL

--Base Productiva
Update d SET ContactoEspecifico = m.Acreedor 
--SELECT * FROM ContD d
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN Gasto m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL

/**********CXP********************/
--Historico
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN LomasHist.dbo.CXP m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL

--Base Productiva
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN CXP m ON mf.OID = m.ID
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL

/**********CXP endosos********************/
--Historico
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN LomasHist.dbo.CXP m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL AND d.Haber IS NOT NULL AND d.Debe IS NULL


Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
JOIN LomasHist.dbo.CXP m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL AND d.Debe IS NOT NULL AND d.Haber IS NULL


--Base productiva
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN CXP m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL AND d.Haber IS NOT NULL AND d.Debe IS NULL

Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
JOIN CXP m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL AND d.Debe IS NOT NULL AND d.Haber IS NULL


/**********DIN********************/
--Historico
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXP'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN LomasHist.dbo.CXP m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 

--Base Productiva
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXP'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CXP m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '205-101-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 

--Solo Controladoras
Update d SET ContactoEspecifico = do.ContactoEspecifico
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID AND c.OrigenTipo = 'CTRL/E'
JOIN ContD do ON do.ID = TRY_CONVERT(int, c.OrigenID) AND d.Cuenta = do.Cuenta
WHERE  d.Cuenta = '205-101-000'

/**********CONTREG********************/
Update cr SET ContactoEspecifico = d.ContactoEspecifico
--SELECT top 1000 * 
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
WHERE cr.ContactoEspecifico IS NULL
AND cr.Cuenta = '205-101-000' 

UPDATE d SET d.ContactoEspecifico = c.Contacto
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
join Cont c ON d.ID = c.ID 
WHERE cr.ContactoEspecifico IS NULL
AND cr.Cuenta = '205-101-000' 
--AND d.Id = 1246211
AND c.Estatus = 'CONCLUIDO'

UPDATE cr SET cr.ContactoEspecifico = c.Contacto
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
join Cont c ON d.ID = c.ID 
WHERE cr.ContactoEspecifico IS NULL
AND cr.Cuenta = '205-101-000' 
--AND d.Id = 1246211
AND c.Estatus = 'CONCLUIDO'

UPDATE d SET d.ContactoEspecifico = c.Contacto
FROM  ContD d 
join Cont c ON d.ID = c.ID 
WHERE d.ContactoEspecifico IS NULL
AND d.Cuenta = '205-101-000' 
AND c.Estatus = 'CONCLUIDO'
