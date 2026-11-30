SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
--DECLARE @OK INT, @OKRef VARCHAR(255)
--EXEC xpDICOFixContactosCX '195-162-000','CXC','02',0,@OK OUTPUT,@OKREF OUTPUT
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='xpDICOFixContactosCX')
DROP PROCEDURE xpDICOFixContactosCX
GO
/*IGGR. Este script actualizara contactos mal asignados a ContReg buscandolos directamente desde su origen en dinero cuando esto haya sido aplicado con dos o mas 
* depositos, cheques o alguno otro movimiento que involucre dinero*/
CREATE PROCEDURE xpDICOFixContactosCX
@Cuenta			VARCHAR(25),
@Modulo			VARCHAR(5),
@Empresa		VARCHAR(5),
@Debug			BIT=0,
@ok				INT OUTPUT,
@OKRef			VARCHAR(255) OUTPUT
AS
BEGIN
--
	DECLARE @ContactoOK	TABLE (
		PolizaID		INT				NOT NULL,
		Contacto		VARCHAR(20)		NULL,
		Debe			FLOAT			NULL,
		Haber			FLOAT			NULL
	)
	

		IF @Modulo='CXC'
			INSERT INTO @ContactoOK
				SELECT d.ID,do.Contacto,D.Debe,d.Haber
				FROM ContD d (NOLOCK)
				JOIN cont c (NOLOCK) ON d.ID = c.ID 
				Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
				JOIN DineroD dd ON dd.ID=mf.OID
				JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa
				jOIN MovFlujo mfoc ON  mfoc.Omodulo = 'CXC'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = do.id
				JOIN CXC m (NOLOCK) ON mfoc.OID = m.ID AND m.Cliente=do.Contacto
				WHERE d.Cuenta=@Cuenta 
				--AND d.ID=@id
				AND C.Empresa=@Empresa
				AND d.ContactoEspecifico IS NULL
		
		IF @Modulo='CXP'
			INSERT INTO @ContactoOK
				SELECT d.ID,do.Contacto,d.Debe,d.Haber
				FROM ContD d (NOLOCK)
				JOIN cont c (NOLOCK) ON d.ID = c.ID 
				Join movFlujo mf ON mf.Omodulo = 'DIN'  AND mf.Dmodulo = 'CONT' AND mf.DID = c.ID 
				JOIN DineroD dd ON dd.ID=mf.OID
				JOIN Dinero do ON dd.Aplica=do.Mov AND dd.AplicaID=do.MovID AND c.Empresa=do.Empresa
				jOIN MovFlujo mfoc ON  mfoc.Omodulo = 'CXP'  AND mfoc.Dmodulo = 'DIN' AND mfoc.DID = do.id
				JOIN CXP m (NOLOCK) ON mfoc.OID = m.ID AND m.Proveedor=do.Contacto
				WHERE d.Cuenta =@Cuenta AND
				--d.Ejercicio = 2009 AND 
				--d.ID=@id AND
				C.Empresa=@Empresa AND
				d.ContactoEspecifico IS NULL


	IF @Debug=1
		SELECT '@ContactoOK', * FROM @ContactoOK
		
	BEGIN TRAN
	
	BEGIN TRY
		IF @Debug=0
		
			UPDATE cr SET ContactoEspecifico = ck.Contacto 
			--SELECT *
			FROM ContReg AS cr
			JOIN @ContactoOK ck ON cr.ID=ck.PolizaID AND cr.Cuenta=@Cuenta AND ISNULL(ck.Debe,0)=ISNULL(cr.Debe,0) AND ISNULL(ck.Haber,0)=ISNULL(cr.Haber,0)
			WHERE cr.Empresa=@Empresa
			AND cr.ContactoEspecifico IS NULL	
		ELSE
			SELECT cr.ID,cr.ContactoEspecifico,ck.Contacto
			FROM ContReg AS cr
			JOIN @ContactoOK ck ON cr.ID=ck.PolizaID AND cr.Cuenta=@Cuenta AND ISNULL(ck.Debe,0)=ISNULL(cr.Debe,0) AND ISNULL(ck.Haber,0)=ISNULL(cr.Haber,0)
			WHERE cr.Empresa=@Empresa
			AND cr.ContactoEspecifico IS NULL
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
		SELECT 'PROCESO CONCLUIDO'
	
		COMMIT TRAN
	END
	ELSE
	SELECT CAST(@OK AS VARCHAR(20))+' - '+@OKref 
	
RETURN
END


	