/****************************************************************************************************/
/*RESPALDAR LOS CONTACTOS DE CONTD Y CONTREG*/
/****************************************************************************************************/

--SELECT ID, Renglon, ContactoEspecifico INTO ContDContactoRespaldo FROM ContD
--SELECT RID, ContactoEspecifico INTO ContRegContactoRespaldo FROM ContREg

--Indices
--CREATE INDEX idx_ContDContactoRespaldo ON ContDContactoRespaldo (ID, Renglon);
--CREATE INDEX idx_ContRegContactoRespaldo ON ContRegContactoRespaldo (RID);

/****************************************************************************************************/
/*SELECT PARA CONOCER LOS FLUJOS QUE COMPONEN LA CUENTA A VERIFICAR*/
/****************************************************************************************************/

SELECT  
distinct cr.Modulo, c.OrigenTipo, c.Origen
FROM ContReg cr WITH(NOLOCK) 
JOIN Cont c WITH(NOLOCK) ON cr.Id = c.ID
join contd d on c.Id = d.Id and d.Cuenta = cr.Cuenta
WHERE cr.Cuenta = '115-102-000'
and d.ContactoEspecifico IS NULL
AND c.Estatus = 'CONCLUIDO'
Group by 
cr.Modulo, c.OrigenTipo, c.Origen
ORDER BY 
cr.Modulo, c.OrigenTipo, c.Origen



/****************************************************************************************************/
/*VENTAS*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'VTAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN CentroHist.dbo.Venta m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


Update ContD SET ContactoEspecifico = m.Cliente 
--SELECT *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'VTAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN Venta m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


/****************************************************************************************************/
/*COMPRAS*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN CentroHist.dbo.Compra m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


Update ContD SET ContactoEspecifico = m.Proveedor 
--SELECT *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN Compra m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL





/****************************************************************************************************/
/*COMPRAS QUE POR ALGUNA RAZON NO EXISTE EN TABLA COMPRA(NI EN HISTORICO) BUSCAR EN SU POSTERIOR FLUJO DE CXP QUE SI EXISTE*/
/****************************************************************************************************/

Update ContD SET ContactoEspecifico = m2.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
LEFT JOIN CentroHist.dbo.Compra m ON mf.OID = m.ID
Join movFlujo mfC ON mf.Omodulo = 'COMS'  AND mfc.Dmodulo = 'CXP' AND mf.OID = mfc.DID 
JOIN CentroHist.dbo.CXP m2 ON mfc.dID = m2.ID
WHERE d.Cuenta = '115-102-000' AND
m.ID IS NULL AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


Update ContD SET ContactoEspecifico = m2.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
LEFT JOIN Compra m ON mf.OID = m.ID
Join movFlujo mfC ON mf.Omodulo = 'COMS'  AND mfc.Dmodulo = 'CXP' AND mf.OID = mfc.DID 
JOIN CXP m2 ON mfc.dID = m2.ID
WHERE d.Cuenta = '115-102-000' AND
m.ID IS NULL AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL





/****************************************************************************************************/
/*GASTOS*/
/****************************************************************************************************/
Update d SET ContactoEspecifico = m.Acreedor 
--SELECT * 
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN Gasto m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


Update d SET ContactoEspecifico = m.Acreedor 
--SELECT * 
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN CentroHist.dbo.Gasto m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' --AND D.Ejercicio= 2012
AND d.ContactoEspecifico IS NULL



/****************************************************************************************************/
/*CXC MOVIMIENTOS QUE NOOO SON ENDOSO*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN CentroHist.dbo.CXC m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL



Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN CXC m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


/****************************************************************************************************/
/*CXC Los ENDOSOS DEL CLIENTE AL QUE SE LE CARGA LA DEUDA DEBE IS NOT NULL */
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN CentroHist.dbo.CXC m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Debe IS NOT NULL AND d.Haber IS NULL


Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN CXC m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Debe IS NOT NULL AND d.Haber IS NULL

/****************************************************************************************************/
/*CXC Los ENDOSOS DEL CLIENTE AL QUE SE LE QUITA LA DEUDA "HABER IS NOT NULL", SE BUSCA EL ANTECEDENTE DEL ENDOSO POR ESO OTRO MOV FLUJO */
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'CXC' AND mfo.DID = mf.OID
JOIN CentroHist.dbo.CXC m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Haber IS NOT NULL AND d.Debe IS NULL


Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'CXC' AND mfo.DID = mf.OID
JOIN CXC m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Haber IS NOT NULL AND d.Debe IS NULL




/****************************************************************************************************/
/*CXP MOVIMIENTOS QUE NOOO SON ENDOSO*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN CentroHist.dbo.CXP m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL



Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
JOIN CXP m ON mf.OID = m.ID
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL


/****************************************************************************************************/
/*CXP Los ENDOSOS DEL PROVEEDOR AL QUE SE LE CARGA LA DEUDA HABER IS NOT NULL */
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN CentroHist.dbo.CXP m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Haber IS NOT NULL AND d.Debe IS NULL


Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN CXP m ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Haber IS NOT NULL AND d.Debe IS NULL

/****************************************************************************************************/
/*CXP Los ENDOSOS DEL PROVEEDOR AL QUE SE LE QUITA LA DEUDA "DEBE IS NOT NULL", SE BUSCA EL ANTECEDENTE DEL ENDOSO POR ESO OTRO MOV FLUJO */
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
JOIN CentroHist.dbo.CXP m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Debe IS NOT NULL AND d.Haber IS NULL


Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
JOIN CXP m ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
--d.ContactoEspecifico IS NULL AND 
d.Debe IS NOT NULL AND d.Haber IS NULL


/****************************************************************************************************/
/*DINERO CON ORIGEN CXP*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXP'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CXP m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 


Update ContD SET ContactoEspecifico = m.Proveedor 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXP'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CentroHist.dbo.CXP m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 


/****************************************************************************************************/
/*DINERO CON ORIGEN CXC*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXC'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CXC m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 


Update ContD SET ContactoEspecifico = m.Cliente 
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'CXC'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CentroHist.dbo.CXC m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
--d.Ejercicio = 2009 AND 
d.ContactoEspecifico IS NULL 

/****************************************************************************************************/
/*DINERO CON ORIGEN GASTO*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Acreedor
--SELECT mfoc.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'GAS'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN Gasto m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 


Update ContD SET ContactoEspecifico = m.Acreedor
--SELECT mfoc.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'DIN'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN MovFlujo mfoc ON mfoc.Omodulo = 'GAS'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = mfo.OID
JOIN CentroHist.dbo.Gasto m ON mfoc.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 


/****************************************************************************************************/
/*DINERO CON ORIGEN VENTA SIN SOLICITUD INGRESOS*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente
--SELECT mfo.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'VTAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN Venta m ON mfo.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 


Update ContD SET ContactoEspecifico = m.Cliente
--SELECT mfoc.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'VTAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN CentroHist.dbo.Venta m ON mfo.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 


/****************************************************************************************************/
/*DINERO CON ORIGEN CXC SIN SOLICITUD INGRESOS*/
/****************************************************************************************************/
Update ContD SET ContactoEspecifico = m.Cliente
--SELECT mfo.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN CXC m ON mfo.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 


Update ContD SET ContactoEspecifico = m.Cliente
--SELECT mfoc.*, c.Estatus, d.ContactoEspecifico--, m.Acreedor,*
FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
JOIN CentroHist.dbo.CXC m ON mfo.OID = m.ID 
WHERE d.Cuenta = '115-102-000' AND
d.ContactoEspecifico IS NULL 



/****************************************************************************************************/
/*SI AUN HAY NULO PASAR DEL CONTACTO ENCABEZADO A DETALLE, SE DA EN POLIZAS DIRECTAS*/
/****************************************************************************************************/
UPDATE d SET d.ContactoEspecifico = c.Contacto
FROM  ContD d 
join Cont c ON d.ID = c.ID 
WHERE d.ContactoEspecifico IS NULL
AND d.Cuenta = '115-102-000' 
AND c.Estatus = 'CONCLUIDO'



/****************************************************************************************************/
/*SI AUN HAY NULO PASAR DEL CONTACTO DE CONTREG A CONTD */
/****************************************************************************************************/
UPDATE d SET d.ContactoEspecifico = c.Contacto
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
join Cont c ON d.ID = c.ID 
WHERE d.ContactoEspecifico IS NULL
AND cr.Cuenta = '115-102-000' 
--AND d.Id = 1246211
AND c.Estatus = 'CONCLUIDO'


/****************************************************************************************************/
/* YA TENIENDO EL CONTACTO COPIAR EL CONTACTO DE LA POLIZA ORIGEN A LA POLIZA DE LA CONTROLADORA (INTERCOMPAÑIA)*/
/****************************************************************************************************/
Update d SET ContactoEspecifico = do.ContactoEspecifico
--select *
FROM ContD d
JOIN cont c ON d.ID = c.ID AND c.OrigenTipo = 'CTRL/E'
--JOIN ContD do ON do.ID = TRY_CONVERT(int, c.OrigenID) AND d.Cuenta = do.Cuenta
JOIN ContD do ON ISNUMERIC(c.OrigenID) = 1 AND do.ID = CONVERT(int, c.OrigenID)
WHERE  d.Cuenta = '115-102-000'
AND d.ContactoEspecifico IS NULL


/****************************************************************************************************/
/* COPIAR EL CONTACTO DE CONTD (DETALLE) A CONTREG*/
/****************************************************************************************************/
Update cr SET ContactoEspecifico = d.ContactoEspecifico
--SELECT top 1000 * 
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
WHERE cr.ContactoEspecifico IS NULL
AND cr.Cuenta = '115-102-000' 

/****************************************************************************************************/
/* SI AUN HAY NULO EN CONTREG COPIAR EL CONTACTO DE CONT (ENCABEZADO) A CONTREG*/
/****************************************************************************************************/
UPDATE cr SET cr.ContactoEspecifico = c.Contacto
FROM  ContREg cr
JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
join Cont c ON d.ID = c.ID 
WHERE cr.ContactoEspecifico IS NULL
AND cr.Cuenta = '115-102-000' 
--AND d.Id = 1246211
AND c.Estatus = 'CONCLUIDO'


/****************************************************************************************************/
/*  REALIZAR ESTA CONSULTa PARA SABER CUALES ESTAN SIN CONTACTO Y VER SU ORIGEN*/
/****************************************************************************************************/


SELECT c.Empresa, OrigenTipo, Origen, OrigenId, c.ID, c.Contacto FROM ContD d
JOIN Cont c on c.ID = d.ID 
WHERE Cuenta = '115-102-000' AND ContactoEspecifico IS NULL
AND c.Empresa = '02' and c.Estatus  = 'CONCLUIDO'
--and c.ID  NOT IN (SELECT ID FROM ContREg)
Group By c.Empresa, OrigenTipo, Origen, OrigenId, c.ID,  c.Contacto

/****************************************************************************************************/
/*MISMO SELECT QUE EL ANTERIOR PERO SE VISUALIZAN CAMPOS 
Para Reportar al Area de Contabilidad de DICO LOS MOVS CON LOS ID's de Conts que no se pudo rastrear contacto*/
/****************************************************************************************************/
SELECT c.Empresa,c.Ejercicio, c.Periodo, c.ID, c.Mov, C.MovID, c.Contacto FROM ContD d
JOIN Cont c on c.ID = d.ID 
WHERE Cuenta = '115-102-000' AND ContactoEspecifico IS NULL
AND c.Empresa = '02' and c.Estatus  = 'CONCLUIDO'
Group By c.Empresa,c.Ejercicio, c.Periodo, c.ID, c.Mov, C.MovID, c.Contacto
ORder By c.ID

