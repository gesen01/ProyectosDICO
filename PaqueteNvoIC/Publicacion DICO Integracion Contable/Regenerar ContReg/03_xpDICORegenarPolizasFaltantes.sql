-------obtencion de polizas faltantes de contreg---
--SELECT * FROM EMPRESA

SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
-- EXEC xpDICORegenarPolizasFaltantes '02',1
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='P' AND NAME='xpDICORegenarPolizasFaltantes')
DROP PROCEDURE xpDICORegenarPolizasFaltantes
GO
CREATE PROCEDURE xpDICORegenarPolizasFaltantes
@Empresa	VARCHAR(5),
@Estacion	INT,
@Tipo		VARCHAR(20),
@Debug		BIT=0
AS
BEGIN
	DECLARE @NumPolizas	INT,
		@Contador	INT=1,
		@ID			INT

DECLARE @PolizasFaltantes TABLE(
	ID		INT IDENTITY(1,1)	NOT NULL,
	PolizaID	INT
)

DECLARE @Comprobacion table(
	Tabla		VARCHAR(20),
	Debe		FLOAT,
	Haber		FLOAT
)

INSERT INTO @PolizasFaltantes
SELECT ID
FROM DICOTableroIC 
WHERE Estacion=@Estacion
AND Tipo=@Tipo

IF @Debug=1
	SELECT * FROM @PolizasFaltantes

SELECT @NumPolizas=COUNT(ID)
FROM @PolizasFaltantes

WHILE @Contador <= @NumPolizas
BEGIN

	SELECT @ID=PolizaID
	FROM @PolizasFaltantes
	WHERE ID=@Contador
	
	IF @Debug=0
	BEGIN
		exec spDicoRegenerarRegistroContable @Empresa,	@ID	,0,0

		INSERT INTO DICOContIC_log
		SELECT @ID,@Empresa,GETDATE()
	END
	SET @Contador=@Contador+1
END

INSERT INTO @Comprobacion
select 'Contabilidad', sum (debe),sum(haber) from contd where id in (select ID from cont where empresa=@Empresa and estatus='concluido') and cuenta = @Cuenta

INSERT INTO @Comprobacion
select 'ContReg',sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa=@Empresa and estatus='concluido')and cuenta = @Cuenta

SELECT Tabla,Debe,Haber, Debe-Haber AS 'Diferencia'
FROM @Comprobacion
RETURN
END

---comprobacion de diferencias


go


go
