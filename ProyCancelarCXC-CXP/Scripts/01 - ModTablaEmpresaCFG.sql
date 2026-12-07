EXEC spALTER_TABLE 'DicoEmpresaCFG','MonitorCancelacion','BIT DEFAULT 0'
GO
--Prendemos la opcion para la visualizacion de la herramienta
UPDATE DicoEmpresaCFG SET MonitorCancelacion=1