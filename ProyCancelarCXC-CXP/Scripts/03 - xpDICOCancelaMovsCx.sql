SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
/***********************************************************
* Descripcion: La siguiente herramienta permite realizar la cacelacion de aquellos movimientos que tuvieron una aplicacion incorrecta en el orden de cancelacion 
* en los modulos de CXC y CXP
* Fecha:   07/09/2026
* Autor: 
* EXEC xpDICOCancelaMovsCx 'BAJIO','SISTEMAS',999,1
* Log de cambios
* Fecha		Modificado			Comentarios
* 30/11/2026					Se realizan adecuaciones al script debido a que sera utilizado desde una herramienta que se ejecutara en Intelisis
************************************************************
*  Version Inicial
************************************************************/
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='xpDICOCancelaMovsCx')
DROP PROCEDURE xpDICOCancelaMovsCx
GO
CREATE PROCEDURE xpDICOCancelaMovsCx
@Empresa	VARCHAR(5),
@Usuario	VARCHAR(10),
@Estacion	INT,
@Debug			BIT=0
AS
BEGIN
DECLARE @OK			INT,
		@OKRef		VARCHAR(150),
		@NumMovs	INT=0,
		@Contador	INT=0,
		@ID			INT,
		@Modulo		VARCHAR(5),
		@Accion		VARCHAR(10)='CANCELAR',
		@GenerarMov	VARCHAR(20)=NULL,
		@Conexion	BIT=0,
		@Base       VARCHAR(10)= 'Todo'

	
DECLARE @IDCx TABLE(
		ID			INT IDENTITY(1,1) NOT NULL,
		IDModulo	INT			NULL,
		Modulo		VARCHAR(5)	NULL
)

INSERT INTO @IDCx
SELECT IDMov,Modulo
FROM DICOMovCanceladosCx
WHERE Cancelado=0

IF @Debug=1
	SELECT *
	FROM @IDCx AS mc 

SELECT @NumMovs=COUNT(ID)
FROM @IDCx

WHILE @Contador <= @NumMovs 
BEGIN
		
	SELECT @ID=mc.IDModulo
		  ,@Modulo=mc.Modulo
	FROM @IDCx AS mc
	WHERE ID=@Contador

	IF @ID IS NOT NULL
	BEGIN
		EXEC spAfectar @Modulo, @ID, @Accion, @Base, @GenerarMov, @Usuario, @Estacion, @Ok = @Ok OUTPUT, @OkRef = @OkRef OUTPUT, @Conexion = @Conexion
	
		IF @OK IS NOT NULL
			UPDATE DICOMovCanceladosCx SET LogDesc=CAST(@ok AS VARCHAR(15))+' - '+@OKRef
										   ,FechaAfectacion=GETDATE()
			WHERE Cancelado=0
			AND IDMov=@ID
		ELSE
			UPDATE DICOMovCanceladosCx SET Cancelado=1
										   ,FechaCancelacion=GETDATE()
										   ,FechaAfectacion=GETDATE()
										   ,LogDesc=CAST(@ok AS VARCHAR(15))+' - '+@OKRef
			WHERE Cancelado=0
			AND IDMov=@ID
	END
	SET @Contador=@Contador+1
END

IF @Debug=1
	SELECT *
	FROM DICOMovCanceladosCx
	WHERE Cancelado=1
	AND FechaAfectacion=GETDATE()

RETURN
END

