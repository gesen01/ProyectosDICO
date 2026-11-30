-------obtencion de polizas faltantes de contreg---
select * from empresa

--select distinct id from contd where id in (select ID from cont where empresa='04' and estatus='concluido') and cuenta in ('125-202-000',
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
--(select distinct id from contreg where id in (select ID from cont where empresa='04' and estatus='concluido')and cuenta in ('125-202-000',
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
exec spDicoRegenerarRegistroContable '04',	1715631	,0,0
exec spDicoRegenerarRegistroContable '04',	1715680	,0,0
exec spDicoRegenerarRegistroContable '04',	1717237	,0,0
exec spDicoRegenerarRegistroContable '04',	1780829	,0,0
exec spDicoRegenerarRegistroContable '04',	1780832	,0,0
exec spDicoRegenerarRegistroContable '04',	1780895	,0,0
exec spDicoRegenerarRegistroContable '04',	1781166	,0,0
exec spDicoRegenerarRegistroContable '04',	1781259	,0,0
exec spDicoRegenerarRegistroContable '04',	1832376	,0,0
exec spDicoRegenerarRegistroContable '04',	1832379	,0,0
exec spDicoRegenerarRegistroContable '04',	1832380	,0,0
exec spDicoRegenerarRegistroContable '04',	1832394	,0,0
exec spDicoRegenerarRegistroContable '04',	1832483	,0,0
exec spDicoRegenerarRegistroContable '04',	1832504	,0,0
exec spDicoRegenerarRegistroContable '04',	1832505	,0,0
exec spDicoRegenerarRegistroContable '04',	1832506	,0,0
exec spDicoRegenerarRegistroContable '04',	1832507	,0,0
exec spDicoRegenerarRegistroContable '04',	1832508	,0,0
exec spDicoRegenerarRegistroContable '04',	1832509	,0,0
exec spDicoRegenerarRegistroContable '04',	1832510	,0,0
exec spDicoRegenerarRegistroContable '04',	1832511	,0,0
exec spDicoRegenerarRegistroContable '04',	1832518	,0,0
exec spDicoRegenerarRegistroContable '04',	1832519	,0,0
exec spDicoRegenerarRegistroContable '04',	1832520	,0,0
exec spDicoRegenerarRegistroContable '04',	1832521	,0,0
exec spDicoRegenerarRegistroContable '04',	1832923	,0,0
exec spDicoRegenerarRegistroContable '04',	1832926	,0,0
exec spDicoRegenerarRegistroContable '04',	1832934	,0,0
exec spDicoRegenerarRegistroContable '04',	1832968	,0,0
exec spDicoRegenerarRegistroContable '04',	1833639	,0,0
exec spDicoRegenerarRegistroContable '04',	1834758	,0,0
exec spDicoRegenerarRegistroContable '04',	1835252	,0,0
exec spDicoRegenerarRegistroContable '04',	1835498	,0,0
exec spDicoRegenerarRegistroContable '04',	1835790	,0,0
exec spDicoRegenerarRegistroContable '04',	1835989	,0,0
exec spDicoRegenerarRegistroContable '04',	1836686	,0,0
exec spDicoRegenerarRegistroContable '04',	1837723	,0,0
exec spDicoRegenerarRegistroContable '04',	1844014	,0,0
exec spDicoRegenerarRegistroContable '04',	1845701	,0,0
exec spDicoRegenerarRegistroContable '04',	1846067	,0,0

---comprobacion de diferencias

select sum (debe),sum(haber) from contd where id in (select ID from cont where empresa='04' and estatus='concluido') and cuenta in ('125-202-000',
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

select sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa='04' and estatus='concluido')and cuenta in ('125-202-000',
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
