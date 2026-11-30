--Parametros

DECLARE @Cuenta	VARCHAR(20)='205-101-000'
		,@Estatus VARCHAR(10)
		,@Empresa VARCHAR(5)='06'

--Contabiliza la cantidad de polizas sin contacto por año
SELECT ejercicio,count(*) AS '#Polizas' FROM ContD 
WHERE Cuenta = @Cuenta 
AND ContactoEspecifico IS NULL
group by Ejercicio

--Valida que la cuenta ya no tenga contactos vacios
select DISTINCT 'Polizas sin contacto', ID,ContactoEspecifico 
from contreg 
where cuenta =@Cuenta 
and ContactoEspecifico is null
AND Empresa=@Empresa

--Valida poliza por contabilidad y contreg
--select * from cont where id=64227
--select ContactoEspecifico ,* from contd where id=64227
--select * from contreg where id=64227

SELECT 'CONT', SUM(ISNULL(d.Debe,0)) AS 'DEBE'
	  ,SUM(ISNULL(d.Haber,0)) AS 'HABER'
FROM Cont c
JOIN ContD d ON c.ID=d.ID
WHERE c.Estatus='CONCLUIDO'
AND d.Cuenta=@Cuenta
and C.Empresa=@Empresa


SELECT 'CONREG',SUM(ISNULL(r.Debe,0)) AS 'DEBE'
	  ,SUM(ISNULL(r.Haber,0)) AS 'HABER'
FROM ContReg r
JOIN Cont c ON r.ID=c.ID
WHERE c.Estatus='CONCLUIDO'
AND r.Cuenta=@Cuenta
AND c.Empresa=@Empresa

--Validacion de polizas modificadas
--SELECT d.ID,d.Renglon,d.ContactoEspecifico,r.ContactoEspecifico
--FROM ContD d
--JOIN ContDContactoRespaldo r ON d.ID=R.ID AND d.Renglon=r.Renglon
--WHERE d.Cuenta=@Cuenta


--SELECT c.ID, c.RID, c.Cuenta,c.ContactoEspecifico,r.ContactoEspecifico
--FROM ContReg c
--JOIN ContRegContactoRespaldo r ON c.RID=r.RID
--where c.Cuenta=@Cuenta

--Muestra el flujo de movimientos de contactos vacios
SELECT c.Empresa, OrigenTipo, Origen, OrigenId, c.ID, c.Contacto FROM ContD d
JOIN Cont c on c.ID = d.ID 
WHERE Cuenta = @Cuenta AND ContactoEspecifico IS NULL
AND c.Empresa = @Empresa and c.Estatus  = 'CONCLUIDO'
Group By c.Empresa, OrigenTipo, Origen, OrigenId, c.ID,  c.Contacto

--Muestra los movimientos sin contacto por año y periodo
SELECT c.Empresa,c.Ejercicio, c.Periodo, c.ID, c.Mov, C.MovID, c.Contacto FROM ContD d
JOIN Cont c on c.ID = d.ID 
WHERE Cuenta =@Cuenta AND ContactoEspecifico IS NULL
AND c.Empresa = @Empresa and c.Estatus  = 'CONCLUIDO'
Group By c.Empresa,c.Ejercicio, c.Periodo, c.ID, c.Mov, C.MovID, c.Contacto
ORder By c.ID
