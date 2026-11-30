SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO

IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='xpDICOActModulosContReg')
DROP PROCEDURE xpDICOActModulosContReg
GO
CREATE PROCEDURE xpDICOActModulosContReg
@Empresa	VARCHAR(5),
@OK			INT OUTPUT,
@OKRef		VARCHAR(55) OUTPUT
AS
BEGIN
	
	DECLARE @ContModuloDiF TABLE(
		ID			INT			NULL,
		Modulo		VARCHAR(5)	NULL,
		ModuloID	INT			NULL,
		OrigenTipo	VARCHAR(5)	NULL,
		Origen		VARCHAR(30)	NULL,
		OrigenId	VARCHAR(10)	NULL,
		Contacto	VARCHAR(10)	NULL,
		ContactoEspecifico	VARCHAR(10)	NULL,
		ModuloOk	VARCHAR(5)	NULL,
		ModuloIdOk	INT
	)
	
	/*INSERTAR A UNA TABLA DE PASO LOS IDS QUE TIENEN DIFERENTE MODULO ENTRE CONT Y CONTREG*/
	INSERT @ContModuloDiF
	select C.ID, r.Modulo, r.ModuloID, c.OrigenTipo, c.Origen, c.OrigenId, c.Contacto, r.ContactoEspecifico, 'ModuloOk'= '', 'ModuloIdOk'= 0 
	--INTO #ContModuloDiF 
	from ContReg r
	join Cont c on c.ID = r.ID
	WHERE ISNULL(c.OrigenTipo, 'CONT') <> ISNULL(r.Modulo,'CONT')
	AND c.Empresa=@Empresa  


/*RASTREAR MODULO Y MODULOID DE LA TABLA MOV*/
	UPDATE @ContModuloDiF SET ModuloOk =  m.Modulo, ModuloIDOk = m.ID  FROM @ContModuloDiF d
	Join Mov m ON d.OrigenTipo = m.Modulo AND d.Origen = m.Mov and d.OrigenID = m.MovID


/*RASTREAR MODULO Y MODULOID DE LA TABLA MOVFLUJO*/
	UPDATE @ContModuloDiF SET ModuloOk =  m.OModulo, ModuloIDOk = m.OID FROM @ContModuloDiF d
	Join MovFlujo m ON 'CONT' = m.DModulo AND d.ID = m.DID 

	BEGIN TRAN
	
	BEGIN TRY
		/*ACTUALIZAR CONTACTO, MODULO Y MODULOID DE LOS DATOS ENCONTRADOS*/
		UPDATE ContReg SET Modulo = d.ModuloOK , ModuloID = d.ModuloIDOk, ContactoEspecifico = d.Contacto
		FROM ContReg r 
		JOIN @ContModuloDiF d ON r.ID = d.ID
		
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
		BEGIN
			SELECT @OK=1000010,
			   @OKRef=ERROR_MESSAGE()
			   
			ROLLBACK TRAN	
		END
	END CATCH
	
	IF @OK IS NULL AND @@TRANCOUNT > 0
		COMMIT TRAN
	ELSE
		SELECT CAST(@OK AS VARCHAR(10))+' - '+@OKRef
	 
RETURN
END