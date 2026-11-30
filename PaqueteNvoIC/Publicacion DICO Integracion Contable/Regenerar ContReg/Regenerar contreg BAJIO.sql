-------obtencion de polizas faltantes de contreg---
--SELECT * FROM EMPRESA

SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
-- EXEC xpDICORegenarPolizasFaltantes '02',0
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='P' AND NAME='xpDICORegenarPolizasFaltantes')
DROP PROCEDURE xpDICORegenarPolizasFaltantes
GO
CREATE PROCEDURE xpDICORegenarPolizasFaltantes
@Empresa	VARCHAR(5),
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
select distinct id from contd where id in (select ID from cont where empresa=@Empresa and estatus='concluido') and cuenta in ('125-202-000',
'125-203-000',
'125-205-000',
'125-206-000',
'125-212-000',
'125-216-000',
'205-101-000',
'210-100-000',
'215-201-000',
'215-202-000',
'215-203-000',
'215-204-000')
and id not in
(select distinct id from contreg where id in (select ID from cont where empresa=@Empresa and estatus='concluido')and cuenta in ('125-202-000',
'125-203-000',
'125-205-000',
'125-206-000',
'125-212-000',
'125-216-000',
'205-101-000',
'210-100-000',
'215-201-000',
'215-202-000',
'215-203-000',
'215-204-000'))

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
select 'Contabilidad', sum (debe),sum(haber) from contd where id in (select ID from cont where empresa=@Empresa and estatus='concluido') and cuenta in ('125-202-000',
'125-203-000',
'125-205-000',
'125-206-000',
'125-212-000',
'125-216-000',
'205-101-000',
'210-100-000',
'215-201-000',
'215-202-000',
'215-203-000',
'215-204-000')

INSERT INTO @Comprobacion
select 'ContReg',sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa=@Empresa and estatus='concluido')and cuenta in ('125-202-000',
'125-203-000',
'125-205-000',
'125-206-000',
'125-212-000',
'125-216-000',
'205-101-000',
'210-100-000',
'215-201-000',
'215-202-000',
'215-203-000',
'215-204-000')

SELECT Tabla,Debe,Haber, Debe-Haber AS 'Diferencia'
FROM @Comprobacion
RETURN
END

---comprobacion de diferencias


go


go
