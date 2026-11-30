-------obtencion de polizas faltantes de contreg---
--select distinct id from contd where id in (select ID from cont where empresa='07' and estatus='concluido') and cuenta in ('125-202-000',
--'125-203-000',
--'125-205-000',
--'125-206-000',
--'125-212-000',
--'125-216-000',
--'205-101-000',
--'210-100-000',
--'215-201-000',
--'215-202-000',
--'215-203-000',
--'215-204-000')
--and id not in
--(select distinct id from contreg where id in (select ID from cont where empresa='07' and estatus='concluido')and cuenta in ('125-202-000',
--'125-203-000',
--'125-205-000',
--'125-206-000',
--'125-212-000',
--'125-216-000',
--'205-101-000',
--'210-100-000',
--'215-201-000',
--'215-202-000',
--'215-203-000',
--'215-204-000'))
--go


----generacion de polizas faltantes contreg
exec spDicoRegenerarRegistroContable '07',	3188369	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3188372	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3432661	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3432664	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3432675	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3432678	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3433134	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3554560	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3562003	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3562004	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3693785	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3693788	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3694751	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3695361	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3696912	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3696913	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3696916	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3697280	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3697331	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3697332	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3697530	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3700424	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3700537	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3701960	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3705788	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3705801	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3705806	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3705809	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3705906	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706029	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706048	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706077	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706124	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706171	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706174	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706177	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706920	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706922	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706923	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706924	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706925	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706982	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3706985	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3709771	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3709774	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3713925	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3731468	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3746378	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3751512	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3751515	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3751518	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3751519	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3751560	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764396	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764403	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764404	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764409	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764410	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764415	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764416	,0,0
go
exec spDicoRegenerarRegistroContable '07',	3764417	,0,0
go



---comprobacion de diferencias

select sum (debe),sum(haber) from contd where id in (select ID from cont where empresa='07' and estatus='concluido') and cuenta in ('125-202-000',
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
go

select sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa='07' and estatus='concluido')and cuenta in ('125-202-000',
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
go
