--DECLARE @OK INT, @OKRef VARCHAR(255)
--EXEC xpDICOFixContactosCX '195-162-000','CXC','02',0,@OK OUTPUT,@OKREF OUTPUT
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='xpDICOFixContactosCXDinero')
DROP PROCEDURE xpDICOFixContactosCXDinero
GO
/*IGGR. Este script actualizara contactos mal asignados a ContReg buscandolos directamente desde su origen en dinero cuando esto haya sido aplicado con dos o mas 
* depositos, cheques o alguno otro movimiento que involucre dinero*/
CREATE PROCEDURE xpDICOFixContactosCXDinero
@Empresa	VARCHAR(5),
@Modulo		VARCHAR(5),
@Cuenta		VARCHAR(15),
@TieneHist	BIT=0,
@Silencio	BIT=0,
@OK			INT	OUTPUT,
@OKref		VARCHAR(255) OUTPUT
AS
BEGIN
	DECLARE @ContactosOKDinero	TABLE (
		PolizaID		INT				NOT NULL,
		Contacto		VARCHAR(20)		NULL,
		Cuenta          varchar(20)    NULL,
		Debe			FLOAT			NULL,
		Haber			FLOAT			NULL,
		Concepto        varchar(255)     NULL
	)
	
BEGIN TRAN

BEGIN TRY

/****************************************************************************************************/
/*DINERO CON ORIGEN DINERO y traerse el Contacto de las Solicitudes de Cheque */
/*AQUI TAMBIEN ENTRAN LAS DE DINERO CON ORIGEN CXC Y CXP U OTRO MODULO PERO CON SOLICITD DE CHEQUE O DEPOSITO*/
/****************************************************************************************************/
IF @Modulo='DIN'
BEGIN


IF EXISTS(SELECT 1 FROM ContD d JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		WHERE d.Cuenta=@Cuenta)
BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''

	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN CentroHist.dbo.DineroD dd ON dd.ID=mf.OID
		JOIN CentroHist.dbo.Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
   END

UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END


/****************************************************************************************************/
/*DINERO CON ORIGEN DINERO QUE NOOOOO traen Contacto de las Solicitudes de Cheque */
/* DINERO CON ORIGEN CXC CON SOLICITD DE CHEQUE O DEPOSITO*/
/****************************************************************************************************/
IF EXISTS(SELECT 1 FROM ContD d JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		WHERE d.Cuenta=@Cuenta)
BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID, cxc.Cliente,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		JOIN MovFlujo mf2 ON mf2.Dmodulo = 'DIN' AND mf2.DID = do.ID
		JOIN Cxc ON mf2.OModulo = 'CXC' AND mf2.OID = cxc.ID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''

	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID, cxc.Cliente,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN CentroHist.dbo.DineroD dd ON dd.ID=mf.OID
		JOIN CentroHist.dbo.Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		JOIN MovFlujo mf2 ON mf2.Dmodulo = 'DIN' AND mf2.DID = do.ID
		JOIN CentroHist.dbo.Cxc ON mf2.OModulo = 'CXC' AND mf2.OID = cxc.ID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
   END
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero
END

/****************************************************************************************************/
/*DINERO CON ORIGEN DINERO QUE NOOOOO traen Contacto de las Solicitudes de Cheque */
/* DINERO CON ORIGEN CXP CON SOLICITD DE CHEQUE O DEPOSITO*/
/****************************************************************************************************/
IF EXISTS(SELECT 1 FROM ContD d JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		WHERE d.Cuenta=@Cuenta)
BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID, CXP.Proveedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN DineroD dd ON dd.ID=mf.OID
		JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		JOIN MovFlujo mf2 ON mf2.Dmodulo = 'DIN' AND mf2.DID = do.ID
		JOIN CXP ON mf2.OModulo = 'CXP' AND mf2.OID = CXP.ID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''

	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID, CXP.Proveedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN CentroHist.dbo.DineroD dd ON dd.ID=mf.OID
		JOIN CentroHist.dbo.Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa AND do.Ejercicio = c.Ejercicio
		JOIN MovFlujo mf2 ON mf2.Dmodulo = 'DIN' AND mf2.DID = do.ID
		JOIN CentroHist.dbo.CXP ON mf2.OModulo = 'CXP' AND mf2.OID = CXP.ID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
   END

UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero
END
/****************************************************************************************************/
/*DINERO CON ORIGEN DINERO pero SIN DETALLE creo que esta de mas... */
/****************************************************************************************************/

IF EXISTS(SELECT 1 FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		Join movFlujo mf2 ON mf2.Omodulo = 'DIN'  AND mf.Dmodulo = 'DIN' AND mf2.DID = mf.OID 
		JOIN Dinero do ON do.ID = mf2.OID
		WHERE d.Cuenta=@Cuenta)
BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		Join movFlujo mf2 ON mf2.Omodulo = 'DIN'  AND mf.Omodulo = mf2.DModulo AND mf2.DID = mf.OID 
		JOIN Dinero do ON do.ID = mf2.OID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''

	IF @TieneHist=1
	BEGIN
			INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		Join movFlujo mf2 ON mf2.Omodulo = 'DIN'  AND mf.Omodulo = mf2.DModulo AND mf2.DID = mf.OID 
		JOIN CentroHist.dbo.Dinero do ON do.ID = mf2.OID
		--Left outer join ContReg r on r.ID = c.ID and r.Cuenta = d.Cuenta and ISNULL(r.Concepto,'') = ISNULL(d.Concepto,'') AND ISNULL(r.Debe,0) = ISNULL(d.Debe,0) AND ISNULL(r.Haber,0) = ISNULL(d.Haber,0)
		WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
	END

UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END

/****************************************************************************************************/
/*DINERO CON ORIGEN VENTA SIN SOLICITUD DE DINERO*/
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'VTAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID 
WHERE d.Cuenta=@Cuenta )
BEGIN
	INSERT INTO @ContactosOKDinero
	SELECT d.ID,m.Cliente,d.Cuenta, d.Debe, d.Haber, d.Concepto
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN MovFlujo mfo ON mfo.Omodulo = 'VTAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
	JOIN Venta m (NOLOCK) ON mfo.OID = m.ID 
	WHERE d.Cuenta=@Cuenta AND
	ISNULL(d.Logico2,0)=0 AND
	c.Empresa=@Empresa AND
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''


	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,m.Cliente, d.Cuenta, d.Debe, d.Haber, d.Concepto
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN MovFlujo mfo ON mfo.Omodulo = 'VTAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.Venta m (NOLOCK) ON mfo.OID = m.ID 
		WHERE d.Cuenta=@Cuenta AND
		ISNULL(d.Logico2,0)=0 AND
		c.Empresa=@Empresa AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	END
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END

/****************************************************************************************************/
/*DINERO CON ORIGEN GASTOS SIN SOLICITUD DE DINERO*/
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'GAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID 
WHERE d.Cuenta =@Cuenta )
BEGIN
	INSERT INTO @ContactosOKDinero
	SELECT d.ID,m.Acreedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN MovFlujo mfo ON mfo.Omodulo = 'GAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
	JOIN Gasto m (NOLOCK) ON mfo.OID = m.ID 
	WHERE d.Cuenta=@Cuenta AND
	ISNULL(d.Logico2,0)=0 AND
	c.Empresa=@Empresa AND 
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''


	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,m.Acreedor, d.Cuenta, d.Debe, d.Haber, d.Concepto
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN MovFlujo mfo ON mfo.Omodulo = 'GAS'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.Gasto m (NOLOCK) ON mfo.OID = m.ID 
		WHERE d.Cuenta=@Cuenta AND
		ISNULL(d.Logico2,0)=0 AND
		c.Empresa=@Empresa AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	END
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END
/****************************************************************************************************/
/*DINERO CON ORIGEN CXC SIN SOLICITUD DE DINERO*/
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID 
WHERE d.Cuenta=@Cuenta )
BEGIN
	INSERT INTO @ContactosOKDinero
	SELECT d.ID,m.Cliente,d.Cuenta, d.Debe, d.Haber, d.Concepto
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
	JOIN CXC m (NOLOCK) ON mfo.OID = m.ID 
	WHERE d.Cuenta=@Cuenta AND
	ISNULL(d.Logico2,0)=0 AND
	c.Empresa=@Empresa AND 
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,m.Cliente, d.Cuenta, d.Debe, d.Haber, d.Concepto
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.CXC m (NOLOCK) ON mfo.OID = m.ID 
		WHERE d.Cuenta=@Cuenta AND
		ISNULL(d.Logico2,0)=0 AND
		c.Empresa=@Empresa AND
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	END
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END

/****************************************************************************************************/
/*DINERO CON ORIGEN CXP SIN SOLICITUD DE DINERO*/
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID 
Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID 
WHERE d.Cuenta=@Cuenta)
BEGIN
	INSERT INTO @ContactosOKDinero
	SELECT d.ID,m.Proveedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
	JOIN CXP m (NOLOCK) ON mfo.OID = m.ID 
	WHERE d.Cuenta=@Cuenta AND
	ISNULL(d.Logico2,0)=0 AND
	c.Empresa=@Empresa AND 
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,m.Proveedor, d.Cuenta, d.Debe, d.Haber, d.Concepto
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.CXP m (NOLOCK) ON mfo.OID = m.ID 
		WHERE d.Cuenta=@Cuenta AND
		ISNULL(d.Logico2,0)=0 AND
		c.Empresa=@Empresa AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 

	END
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero
END

/****************************************************************************************************/
/*DINERO SIN ORIGEN */
/****************************************************************************************************/

IF EXISTS(SELECT 1 FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	    LEFT OUTER JOIN MovFlujo mfo ON mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		WHERE mfo.OID IS NULL AND d.Cuenta=@Cuenta)
BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN Dinero do ON do.ID = mf.OID
	    LEFT OUTER JOIN MovFlujo mfo ON mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		WHERE mfo.OID IS NULL AND d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''

    IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
		SELECT d.ID,do.Contacto,d.Cuenta, d.Debe, d.Haber, d.Concepto
		--SELECT d.ID,do.Contacto, r.ContactoEspecifico, do.ContactoTipo, d.Cuenta, d.Debe, d.Haber, d.Concepto, do.ConcePto, r.Concepto, d.Debe, r.Debe, d.Haber, r.Haber
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN CentroHist.dbo.Dinero do ON do.ID = mf.OID
	    LEFT OUTER JOIN MovFlujo mfo ON mfo.Dmodulo = 'DIN' AND mfo.DID = mf.OID
		WHERE mfo.OID IS NULL AND d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
    END

UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero

END
/****************************************************************************************************/
/*DINERO ORIGEN EN UN GASTO DE CXP */
/****************************************************************************************************/
IF EXISTS(SELECT 1 FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		Join movFlujo mfd ON mfd.Omodulo = 'DIN'  AND mfd.Dmodulo = 'DIN' AND mfd.DID = mf.OID 
		Join movFlujo mfd2 ON mfd2.Omodulo = 'CXP'  AND mfd2.Dmodulo = 'DIN'  AND mfd2.DID = mfd.OID 
		Join movFlujo mfd3 ON mfd3.Omodulo = 'CXP'  AND mfd3.Dmodulo = 'CXP'  AND mfd3.DID = mfd2.OID 
		JOIN CentroHist.dbo.CXP m (NOLOCK) ON mfD3.OID = m.ID 
		WHERE d.Cuenta=@Cuenta )
BEGIN
	INSERT INTO @ContactosOKDinero
		SELECT d.ID,m.Proveedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		Join movFlujo mfd ON mfd.Omodulo = 'DIN'  AND mfd.Dmodulo = 'DIN' AND mfd.DID = mf.OID 
		Join movFlujo mfd2 ON mfd2.Omodulo = 'CXP'  AND mfd2.Dmodulo = 'DIN'  AND mfd2.DID = mfd.OID 
		Join movFlujo mfd3 ON mfd3.Omodulo = 'CXP'  AND mfd3.Dmodulo = 'CXP'  AND mfd3.DID = mfd2.OID 
		JOIN CXP m (NOLOCK) ON mfD3.OID = m.ID 
		WHERE d.Cuenta=@Cuenta AND
		ISNULL(d.Logico2,0)=0 AND
		c.Empresa=@Empresa  AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 
		
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKDinero
			SELECT d.ID,m.Proveedor,d.Cuenta, d.Debe, d.Haber, d.Concepto
			FROM ContD d (NOLOCK)
			JOIN cont c (NOLOCK) ON d.ID = c.ID 
			Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
			Join movFlujo mfd ON mfd.Omodulo = 'DIN'  AND mfd.Dmodulo = 'DIN' AND mfd.DID = mf.OID 
			Join movFlujo mfd2 ON mfd2.Omodulo = 'CXP'  AND mfd2.Dmodulo = 'DIN'  AND mfd2.DID = mfd.OID 
			Join movFlujo mfd3 ON mfd3.Omodulo = 'CXP'  AND mfd3.Dmodulo = 'CXP'  AND mfd3.DID = mfd2.OID 
			JOIN CentroHist.dbo.CXP m (NOLOCK) ON mfD3.OID = m.ID 
			WHERE d.Cuenta=@Cuenta AND
			ISNULL(d.Logico2,0)=0 AND
			c.Empresa=@Empresa  AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')='' 
	END
	
	UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOKDinero AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta and ISNULL(cr.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cr.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0) = ISNULL(co.Haber,0)
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOKDinero AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta and ISNULL(cd.Concepto,'') = ISNULL(co.Concepto,'') AND ISNULL(cd.Debe,0) = ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0) = ISNULL(co.Haber,0)


DELETE @ContactosOKDinero
END

END
	
END TRY
BEGIN CATCH
	IF @@TRANCOUNT > 0
	BEGIN
		SELECT @OK=1000010,
			   @OKRef=ERROR_MESSAGE()
			   

		ROLLBACK TRAN	
	END
END CATCH

IF @OK IS NULL AND  @@TRANCOUNT > 0
BEGIN
	
	IF @Silencio=1
		SELECT 'PROCESO CONCLUIDO'
	
	
	COMMIT TRAN
END
ELSE
	SELECT CAST(@OK AS VARCHAR(20))+' - '+@OKref 

END
GO