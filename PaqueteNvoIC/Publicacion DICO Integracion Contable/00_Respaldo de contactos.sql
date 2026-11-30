SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO

CREATE  TABLE dbo.ContDContactoRespaldo(
	ID int NOT NULL,
	Renglon float NOT NULL,
	RenglonSub int NOT NULL,
	ContactoEspecifico varchar(10) NULL,
	CONSTRAINT priContDContactoRespaldo PRIMARY KEY CLUSTERED (ID, Renglon, RenglonSub) 

)
GO

CREATE  TABLE dbo.ContRegContactoRespaldo(
	RID int  NOT NULL,
	ContactoEspecifico varchar(10) NULL,
	)

--Se obtiene y asigna a una variable la empresa para hacer el respaldo 
SELECT * FROM Empresa

DECLARE @Empresa VARCHAR(5)='06'

INSERT INTO ContDContactoRespaldo
SELECT d.ID,Renglon,RenglonSub,ContactoEspecifico
FROM ContD d
JOIN Cont c ON c.ID=d.ID
where c.Estatus='CONCLUIDO'
and c.Empresa=@Empresa
--ISNULL(d.ContactoEspecifico,'')=''
--AND

INSERT INTO ContRegContactoRespaldo
SELECT ID,ContactoEspecifico
FROM ContReg
WHERE Empresa=@Empresa
--ISNULL(ContactoEspecifico,'')=''
--AND 


--Se cream indices de tablas de contd y contreg
--CREATE INDEX idx_ContReg1 ON ContReg (Cuenta, ContactoEspecifico)

--CREATE INDEX idx_ContD1 ON ContD (Cuenta, ContactoEspecifico)