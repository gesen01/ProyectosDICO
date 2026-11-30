SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO

--DECLARE @OK INT, @OKRef VARCHAR(255)
--EXEC xpDICOActualizacionCtas '02','VTAS',1,0,@ok OUTPUT, @OKref OUTPUT
--NOTA: Esta version de la actualización solo actualiza las polizas de la tabla de contreg donde haga falta contacto y para evitar queque se toquen las polizas contables
--directamente aplicandoles el contacto
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='xpDICOActualizacionCtas')
DROP PROCEDURE xpDICOActualizacionCtas
GO
CREATE PROCEDURE xpDICOActualizacionCtas
@Empresa	VARCHAR(5),
@Modulo		VARCHAR(5),
@Cuenta		VARCHAR(15),
@TieneHist	BIT=0,
@TieneCtrl	BIT=0,
@Silencio	BIT=0,
@OK			INT	OUTPUT,
@OKref		VARCHAR(255) OUTPUT
AS
BEGIN
	
DECLARE @ContactosOK TABLE(
	PolizaID	INT				NOT NULL,
	Contacto	VARCHAR(255)	NULL,
	Cuenta		VARCHAR(30)		NULL
)

DECLARE @ContactosOKEndoso TABLE(
	PolizaID	INT				NOT NULL,
	Contacto	VARCHAR(255)	NULL,
	Cuenta		VARCHAR(30)		NULL,
	Debe		FLOAT			NULL,
	Haber		FLOAT			NULL,
	Modulo		VARCHAR(5)		NULL
)
		
BEGIN TRAN

BEGIN TRY

/****************************************************************************************************/
/*VENTAS*/
/****************************************************************************************************/
IF @Modulo='VTAS'
	IF EXISTS (SELECT 1 FROM ContD d
	JOIN cont c ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'VTAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN Venta m ON mf.OID = m.ID
	WHERE d.Cuenta=@Cuenta) 
	BEGIN

		IF @TieneHist=1
		BEGIN
			INSERT INTO @ContactosOK
			SELECT d.ID,m.cliente,d.Cuenta
			FROM ContD d (NOLOCK)
			JOIN cont c (NOLOCK) ON d.ID = c.ID 
			Join movFlujo mf ON mf.Omodulo = 'VTAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
			JOIN CentroHist.dbo.Venta m (NOLOCK) ON mf.OID = m.ID
			WHERE d.Cuenta =@Cuenta AND
			--d.Ejercicio = 2009 AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
			AND ISNULL(d.Logico2,0)=0
			AND c.Empresa=@Empresa
		END

		INSERT INTO @ContactosOK
		SELECT d.ID,m.cliente,d.Cuenta
		FROM ContD d (NOLOCK) 
		JOIN cont c  (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'VTAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN Venta m (NOLOCK) ON mf.OID = m.ID
		WHERE d.Cuenta =@Cuenta AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa
	END
/****************************************************************************************************/
/*COMPRAS*/
/****************************************************************************************************/
IF @Modulo='COMS'
	IF EXISTS (SELECT 1 FROM ContD d
	JOIN cont c ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	JOIN Compra m ON mf.OID = m.ID
	WHERE d.Cuenta =@Cuenta)
	BEGIN
		IF @TieneHist=1
		BEGIN
			INSERT INTO @ContactosOK
			SELECT d.ID,m.Proveedor,d.Cuenta
			FROM ContD d (NOLOCK)
			JOIN cont c (NOLOCK) ON d.ID = c.ID 
			Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
			JOIN CentroHist.dbo.Compra m (NOLOCK) ON mf.OID = m.ID
			WHERE d.Cuenta=@Cuenta AND
			--d.Ejercicio = 2009 AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
			AND ISNULL(d.Logico2,0)=0
			AND c.Empresa=@Empresa
		END
		INSERT INTO @ContactosOK
		SELECT d.ID,m.Proveedor,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN Compra m (NOLOCK) ON mf.OID = m.ID
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa
	END
/****************************************************************************************************/
/*COMPRAS QUE POR ALGUNA RAZON NO EXISTE EN TABLA COMPRA(NI EN HISTORICO) BUSCAR EN SU POSTERIOR FLUJO DE CXP QUE SI EXISTE*/
/****************************************************************************************************/
IF @Modulo='COMS'
	IF EXISTS (SELECT 1 FROM ContD d
	JOIN cont c ON d.ID = c.ID  Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	Join movFlujo mfC ON mf.Omodulo = 'COMS'  AND mfc.Dmodulo = 'CXP' AND mf.OID = mfc.DID WHERE d.Cuenta=@Cuenta)
	BEGIN
		IF @TieneHist=1
		BEGIN
			INSERT INTO @ContactosOK
			SELECT d.ID,m2.Proveedor,d.Cuenta
			FROM ContD d (NOLOCK)
			JOIN cont c (NOLOCK) ON d.ID = c.ID 
			Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
			LEFT JOIN CentroHist.dbo.Compra m (NOLOCK) ON mf.OID = m.ID
			Join movFlujo mfC ON mf.Omodulo = 'COMS'  AND mfc.Dmodulo = 'CXP' AND mf.OID = mfc.DID 
			JOIN CentroHist.dbo.CXP m2 (NOLOCK) ON mfc.dID = m2.ID
			WHERE d.Cuenta=@Cuenta AND
			m.ID IS NULL AND
			--d.Ejercicio = 2009 AND 
			ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
			AND ISNULL(d.Logico2,0)=0
			AND c.Empresa=@Empresa

		END
	
		INSERT INTO @ContactosOK
		SELECT d.ID,m2.Proveedor,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'COMS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		LEFT JOIN Compra m (NOLOCK) ON mf.OID = m.ID
		Join movFlujo mfC ON mf.Omodulo = 'COMS'  AND mfc.Dmodulo = 'CXP' AND mf.OID = mfc.DID 
		JOIN CXP m2 (NOLOCK) ON mfc.dID = m2.ID
		WHERE d.Cuenta=@Cuenta AND
		m.ID IS NULL AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa
	END
/****************************************************************************************************/
/*GASTOS*/
/****************************************************************************************************/
IF @Modulo='GAS'
	IF EXISTS (SELECT 1 FROM ContD d
	JOIN cont c ON d.ID = c.ID Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
	WHERE d.Cuenta=@Cuenta)
	BEGIN
		INSERT INTO @ContactosOK
		SELECT d.ID,m.Acreedor ,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
		JOIN Gasto m (NOLOCK) ON mf.OID = m.ID
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

		IF @TieneHist=1
		BEGIN
			INSERT INTO @ContactosOK
			SELECT d.ID,m.Acreedor ,d.Cuenta
			FROM ContD d (NOLOCK)
			JOIN cont c (NOLOCK) ON d.ID = c.ID 
			Join movFlujo mf ON mf.Omodulo = 'GAS'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
			JOIN CentroHist.dbo.Gasto m (NOLOCK) ON mf.OID = m.ID
			WHERE d.Cuenta=@Cuenta --AND D.Ejercicio= 2012
			AND ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
			AND ISNULL(d.Logico2,0)=0
			AND c.Empresa=@Empresa
		END
	END
/****************************************************************************************************/
/*CXC MOVIMIENTOS QUE NOOO SON ENDOSO*/
/****************************************************************************************************/
IF @Modulo='CXC'
BEGIN
IF EXISTS (SELECT 1 FROM  ContD d
JOIN cont c ON d.ID = c.ID  Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso' 
WHERE d.Cuenta=@Cuenta ) 
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOK
		SELECT d.ID,m.Cliente,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
		JOIN CentroHist.dbo.CXC m (NOLOCK) ON mf.OID = m.ID
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END
	INSERT INTO @ContactosOK
	SELECT d.ID,m.Cliente,d.Cuenta
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
	JOIN CXC m (NOLOCK) ON mf.OID = m.ID
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END
/****************************************************************************************************/
/*CXC Los ENDOSOS DEL CLIENTE AL QUE SE LE CARGA LA DEUDA DEBE IS NOT NULL */
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso' 
WHERE d.Cuenta=@Cuenta) 
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKEndoso 
		SELECT d.ID,m.Cliente,d.Cuenta,d.Debe,d.Haber,'CXC'
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
		JOIN CentroHist.dbo.CXC m  (NOLOCK) ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		--d.ContactoEspecifico IS NULL AND 
		d.Debe IS NOT NULL AND d.Haber IS NULL
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END
	INSERT INTO @ContactosOKEndoso 
	SELECT d.ID,m.Cliente,d.Cuenta,d.Debe,d.Haber,'CXC'
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
	JOIN CXC m (NOLOCK) ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	--d.ContactoEspecifico IS NULL AND 
	d.Debe IS NOT NULL AND d.Haber IS NULL
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END
/****************************************************************************************************/
/*CXC Los ENDOSOS DEL CLIENTE AL QUE SE LE QUITA LA DEUDA "HABER IS NOT NULL", SE BUSCA EL ANTECEDENTE DEL ENDOSO POR ESO OTRO MOV FLUJO */
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM  ContD d
JOIN cont c ON d.ID = c.ID Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'CXC' AND mfo.DID = mf.OID WHERE d.Cuenta=@Cuenta) 
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKEndoso
		SELECT d.ID,m.Cliente,d.Cuenta,d.Debe,d.Haber,'CXC'
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
		JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'CXC' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.CXC m (NOLOCK) ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		--d.ContactoEspecifico IS NULL AND 
		d.Haber IS NOT NULL AND d.Debe IS NULL
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa
	END

	INSERT INTO @ContactosOKEndoso
	SELECT d.ID,m.Cliente,d.Cuenta,d.Debe,d.Haber,'CXC'
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXC'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
	JOIN MovFlujo mfo ON mfo.Omodulo = 'CXC'  AND mfo.Dmodulo = 'CXC' AND mfo.DID = mf.OID
	JOIN CXC m (NOLOCK) ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	--d.ContactoEspecifico IS NULL AND 
	d.Haber IS NOT NULL AND d.Debe IS NULL
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END
END
/****************************************************************************************************/
/*CXP MOVIMIENTOS QUE NOOO SON ENDOSO*/
/****************************************************************************************************/
IF @Modulo='CXP'
BEGIN
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID  Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso' 
WHERE d.Cuenta=@Cuenta)
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOK
		SELECT d.ID,m.Proveedor,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
		JOIN CentroHist.dbo.CXP m (NOLOCK) ON mf.OID = m.ID
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END
	INSERT INTO @ContactosOK
	SELECT d.ID,m.Proveedor,d.Cuenta
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov <> 'Endoso'
	JOIN CXP m (NOLOCK) ON mf.OID = m.ID
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END
/****************************************************************************************************/
/*CXP Los ENDOSOS DEL PROVEEDOR AL QUE SE LE CARGA LA DEUDA HABER IS NOT NULL */
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso' 
WHERE d.Cuenta=@Cuenta)
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKEndoso
		SELECT d.ID,m.Proveedor,d.Cuenta,d.Debe,d.Haber,'CXP'
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
		JOIN CentroHist.dbo.CXP m  (NOLOCK) ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		--d.ContactoEspecifico IS NULL AND 
		d.Haber IS NOT NULL AND d.Debe IS NULL
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END
	INSERT INTO @ContactosOKEndoso
	SELECT d.ID,m.Proveedor,d.Cuenta,d.Debe,d.Haber,'CXP'
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
	JOIN CXP m (NOLOCK) ON mf.OID = m.ID AND m.Estatus = 'CONCLUIDO'
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	--d.ContactoEspecifico IS NULL AND 
	d.Haber IS NOT NULL AND d.Debe IS NULL
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END
/****************************************************************************************************/
/*CXP Los ENDOSOS DEL PROVEEDOR AL QUE SE LE QUITA LA DEUDA "DEBE IS NOT NULL", SE BUSCA EL ANTECEDENTE DEL ENDOSO POR ESO OTRO MOV FLUJO */
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID  
WHERE d.Cuenta=@Cuenta ) 
BEGIN
	IF @TieneHist=1
	BEGIN
		INSERT INTO @ContactosOKEndoso
		SELECT d.ID,m.Proveedor,d.Cuenta,d.Debe,d.Haber,'CXP'
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID 
		Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
		JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
		JOIN CentroHist.dbo.CXP m (NOLOCK) ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
		WHERE d.Cuenta=@Cuenta AND
		--d.Ejercicio = 2009 AND 
		--d.ContactoEspecifico IS NULL AND 
		d.Debe IS NOT NULL AND d.Haber IS NULL
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END

	INSERT INTO @ContactosOKEndoso
	SELECT d.ID,m.Proveedor,d.Cuenta,d.Debe,d.Haber,'CXP'
	FROM ContD d (NOLOCK)
	JOIN cont c (NOLOCK) ON d.ID = c.ID 
	Join movFlujo mf ON mf.Omodulo = 'CXP'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID AND mf.Omov = 'Endoso'
	JOIN MovFlujo mfo ON mfo.Omodulo = 'CXP'  AND mfo.Dmodulo = 'CXP' AND mfo.DID = mf.OID
	JOIN CXP m (NOLOCK) ON mfo.OID = m.ID AND m.Estatus = 'CONCLUIDO'
	WHERE d.Cuenta=@Cuenta AND
	--d.Ejercicio = 2009 AND 
	--d.ContactoEspecifico IS NULL AND 
	d.Debe IS NOT NULL AND d.Haber IS NULL
	AND ISNULL(d.Logico2,0)=0
	AND c.Empresa=@Empresa
END 
END

/****************************************************************************************************/
/*SI AUN HAY NULO PASAR DEL CONTACTO ENCABEZADO A DETALLE, SE DA EN POLIZAS DIRECTAS*/
/****************************************************************************************************/
--UPDATE d SET d.ContactoEspecifico = c.Contacto
--FROM  ContD d (NOLOCK)
--join Cont c (NOLOCK) ON d.ID = c.ID 
--WHERE d.ContactoEspecifico IS NULL
--AND d.Cuenta IN (SELECT Cuenta FROM DICOCtasActualizar WHERE Procesado=0) 
--AND c.Estatus = 'CONCLUIDO'


/****************************************************************************************************/
/*SI AUN HAY NULO PASAR DEL CONTACTO DE CONTREG A CONTD */
/****************************************************************************************************/
--UPDATE d SET d.ContactoEspecifico = c.Contacto
--FROM  ContREg cr (NOLOCK)
--JOIN ContD d (NOLOCK) ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
--join Cont c (NOLOCK) ON d.ID = c.ID 
--WHERE d.ContactoEspecifico IS NULL
--AND cr.Cuenta IN (SELECT Cuenta FROM DICOCtasActualizar WHERE Procesado=0) 
----AND d.Id = 1246211
--AND c.Estatus = 'CONCLUIDO'


/****************************************************************************************************/
/*SI AUN HAY NULO PASAR DEL CONTACTO DE CONT A CONTREG */
/****************************************************************************************************/
UPDATE cr SET cr.ContactoEspecifico = c.Contacto
FROM  ContREg cr
--JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta AND isnull(d.Haber,0) = ISNULL(cr.Haber,0.0) AND ISNULL(d.Debe,0) = ISNULL(cr.Debe,0.0)
join Cont c ON cr.ID = c.ID 
WHERE NULLIF(LTRIM(cr.ContactoEspecifico),'') IS NULL
AND cr.Cuenta=@Cuenta 
--AND d.Id = 1246211
AND c.Estatus = 'CONCLUIDO'

/****************************************************************************************************/
/* YA TENIENDO EL CONTACTO COPIAR EL CONTACTO DE LA POLIZA ORIGEN A LA POLIZA DE LA CONTROLADORA (INTERCOMPAÑIA)*/
/****************************************************************************************************/
IF EXISTS (SELECT 1 FROM ContD d
JOIN cont c ON d.ID = c.ID AND c.OrigenTipo = 'CTRL/E' JOIN ContD do ON ISNUMERIC(c.OrigenID) = 1 AND do.ID = CONVERT(int, c.OrigenID) 
WHERE  d.Cuenta=@Cuenta)
BEGIN
	IF @TieneCtrl=1
	BEGIN
		INSERT INTO @ContactosOK
		SELECT d.ID,do.ContactoEspecifico,d.Cuenta
		FROM ContD d (NOLOCK)
		JOIN cont c (NOLOCK) ON d.ID = c.ID AND c.OrigenTipo = 'CTRL/E'
		--JOIN ContD do ON do.ID = TRY_CONVERT(int, c.OrigenID) AND d.Cuenta = do.Cuenta
		JOIN ContD do (NOLOCK) ON ISNUMERIC(c.OrigenID) = 1 AND do.ID = CONVERT(int, c.OrigenID)
		WHERE  d.Cuenta=@Cuenta
		AND ISNULL(LTRIM(RTRIM(d.ContactoEspecifico)),'')=''
		AND ISNULL(d.Logico2,0)=0
		AND c.Empresa=@Empresa

	END
END

/****************************************************************************************************/
/* COPIAR EL CONTACTO DE CONTD (DETALLE) A CONTREG*/
/****************************************************************************************************/
--Update cr SET ContactoEspecifico = d.ContactoEspecifico
----SELECT top 1000 * 
--FROM  ContREg cr
--JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta --AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
--WHERE cr.ContactoEspecifico IS NULL
--AND cr.Cuenta IN (SELECT Cuenta FROM DICOCtasActualizar WHERE Procesado=0)

/****************************************************************************************************/
/* SI AUN HAY NULO EN CONTREG COPIAR EL CONTACTO DE CONT (ENCABEZADO) A CONTREG*/
/****************************************************************************************************/
--UPDATE cr SET cr.ContactoEspecifico = c.Contacto
--FROM  ContREg cr
--JOIN ContD d ON d.ID = cr.ID AND d.Cuenta = cr.Cuenta --AND (d.Haber = cr.Haber OR d.Debe = cr.HAber)
--join Cont c ON d.ID = c.ID 
--WHERE cr.ContactoEspecifico IS NULL
--AND cr.Cuenta IN (SELECT Cuenta FROM DICOCtasActualizar WHERE Procesado=0)
----AND d.Id = 1246211
--AND c.Estatus = 'CONCLUIDO'

/****************************************************************************************************/
/* SE ACTUALIZA CONTREG USANDO LOS DATOS RECOPILADOS EN LA TABLA @ContactosOK*/
/****************************************************************************************************/
UPDATE cr SET ContactoEspecifico = co.Contacto
--SELECT *
FROM ContReg AS cr
JOIN @ContactosOK AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta
WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''

UPDATE cd SET Logico2=1
--SELECT *
FROM ContD AS cd 
JOIN Cont AS c ON cd.ID = c.ID
JOIN @ContactosOK AS co ON co.PolizaID=c.ID AND cd.Cuenta=co.Cuenta

IF @Modulo='CXC'
BEGIN
	--Act
	UPDATE cr SET ContactoEspecifico = co.Contacto
	--SELECT *
	FROM ContReg AS cr
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta AND ISNULL(cr.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0)=ISNULL(co.Haber,0)
	WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''
	AND co.Haber IS NOT NULL AND co.Debe IS NULL
	AND CO.Modulo='CXC'

	UPDATE cr SET ContactoEspecifico = co.Contacto
	--SELECT *
	FROM ContReg AS cr
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta AND ISNULL(cr.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0)=ISNULL(co.Haber,0)
	WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''
	AND co.Haber IS NULL AND co.Debe IS NOT NULL
	AND co.Modulo='CXC'
	
	UPDATE cd SET Logico2 = 1 
	--SELECT *
	FROM ContD AS cd
	JOIN Cont AS c ON cd.ID = c.ID
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta AND ISNULL(cd.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0)=ISNULL(co.Haber,0)
	WHERE co.Haber IS NOT NULL AND co.Debe IS NULL
	AND CO.Modulo='CXC'
	
END
IF @Modulo='CXP'
BEGIN
	UPDATE cr SET ContactoEspecifico = co.Contacto
	--SELECT *
	FROM ContReg AS cr
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta AND ISNULL(cr.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0)=ISNULL(co.Haber,0)
	WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''
	AND co.Haber IS NOT NULL AND co.Debe IS NULL
	AND co.Modulo='CXP'

	UPDATE cr SET ContactoEspecifico = co.Contacto
	--SELECT *
	FROM ContReg AS cr
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=cr.ID AND co.Cuenta=cr.Cuenta AND ISNULL(cr.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cr.Haber,0)=ISNULL(co.Haber,0)
	WHERE ISNULL(LTRIM(RTRIM(cr.ContactoEspecifico)),'')=''
	AND co.Haber IS NULL AND co.Debe IS NOT NULL
	AND co.Modulo='CXP'
	
	UPDATE cd SET Logico2 = 1 
	--SELECT *
	FROM ContD AS cd
	JOIN Cont AS c ON cd.ID = c.ID
	JOIN @ContactosOKEndoso AS co ON co.PolizaID=c.ID AND co.Cuenta=cd.Cuenta AND ISNULL(cd.Debe,0)=ISNULL(co.Debe,0) AND ISNULL(cd.Haber,0)=ISNULL(co.Haber,0)
	WHERE co.Haber IS NULL AND co.Debe IS NOT NULL
	AND co.Modulo='CXP'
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
	
RETURN
END