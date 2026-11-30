IF NOT EXISTS(SELECT 1 FROM Sysobjects AS sb WHERE NAME='DICOMovCanceladosCx' AND TYPE='U')
	CREATE TABLE DICOMovCanceladosCx(
		ID					INT IDENTITY(1,1) NOT NULL,
		IDMov				INT				NULL,
		Mov					VARCHAR(50)		NULL,
		MovID				VARCHAR(50)		NULL,
		Modulo				VARCHAR(5)		NULL,
		Usuario				VARCHAR(10)		NULL,
		FechaCancelacion	DATETIME		NULL,
		Cancelado			BIT				DEFAULT 0,
		FechaAfectacion		DATETIME		NULL,
		Empresa				VARCHAR(10)		NULL,
		LogDesc				VARCHAR(255)	NULL
	
		CONSTRAINT PK_DICOMovCanceladosCx PRIMARY KEY(ID)
	)
	
	SELECT * FROM DICOMovCanceladosCx