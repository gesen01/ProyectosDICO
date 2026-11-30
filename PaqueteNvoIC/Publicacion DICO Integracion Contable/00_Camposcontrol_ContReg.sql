Alter table ContReg add Procesado bit NULL default 0 with values

Alter table ContReg add NumUpdate int NULL 


CREATE NONCLUSTERED INDEX idx_Procesado
ON ContReg (Empresa, Cuenta, ContactoEspecifico, Procesado);


CREATE NONCLUSTERED INDEX idx_Contacto
ON MovReg (Empresa, Modulo, ModuloId, Contacto);
