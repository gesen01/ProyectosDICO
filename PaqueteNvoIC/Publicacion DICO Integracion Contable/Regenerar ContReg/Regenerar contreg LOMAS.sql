-------obtencion de polizas faltantes de contreg---
select * from empresa

--select distinct id from contd where id in (select ID from cont where empresa='09' and estatus='concluido') and cuenta in ('125-202-000',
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
--(select distinct id from contreg where id in (select ID from cont where empresa='09' and estatus='concluido')and cuenta in ('125-202-000',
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

exec spDicoRegenerarRegistroContable '09',	5234109	,0,0
exec spDicoRegenerarRegistroContable '09',	5234112	,0,0
exec spDicoRegenerarRegistroContable '09',	5234119	,0,0
exec spDicoRegenerarRegistroContable '09',	5234148	,0,0
exec spDicoRegenerarRegistroContable '09',	5234153	,0,0
exec spDicoRegenerarRegistroContable '09',	5234154	,0,0
exec spDicoRegenerarRegistroContable '09',	5234163	,0,0
exec spDicoRegenerarRegistroContable '09',	5256706	,0,0
exec spDicoRegenerarRegistroContable '09',	5258507	,0,0
exec spDicoRegenerarRegistroContable '09',	5259218	,0,0
exec spDicoRegenerarRegistroContable '09',	5259239	,0,0
exec spDicoRegenerarRegistroContable '09',	5259240	,0,0
exec spDicoRegenerarRegistroContable '09',	5261362	,0,0
exec spDicoRegenerarRegistroContable '09',	5262036	,0,0
exec spDicoRegenerarRegistroContable '09',	5262037	,0,0
exec spDicoRegenerarRegistroContable '09',	5262933	,0,0
exec spDicoRegenerarRegistroContable '09',	5270394	,0,0
exec spDicoRegenerarRegistroContable '09',	5270403	,0,0
exec spDicoRegenerarRegistroContable '09',	5291239	,0,0
exec spDicoRegenerarRegistroContable '09',	5331406	,0,0
exec spDicoRegenerarRegistroContable '09',	5390476	,0,0
exec spDicoRegenerarRegistroContable '09',	5390477	,0,0
exec spDicoRegenerarRegistroContable '09',	5390478	,0,0
exec spDicoRegenerarRegistroContable '09',	5390481	,0,0
exec spDicoRegenerarRegistroContable '09',	5390482	,0,0
exec spDicoRegenerarRegistroContable '09',	5390489	,0,0
exec spDicoRegenerarRegistroContable '09',	5390490	,0,0
exec spDicoRegenerarRegistroContable '09',	5390491	,0,0
exec spDicoRegenerarRegistroContable '09',	5450467	,0,0
exec spDicoRegenerarRegistroContable '09',	5479620	,0,0
exec spDicoRegenerarRegistroContable '09',	5479624	,0,0
exec spDicoRegenerarRegistroContable '09',	5479632	,0,0
exec spDicoRegenerarRegistroContable '09',	5479636	,0,0
exec spDicoRegenerarRegistroContable '09',	5479640	,0,0
exec spDicoRegenerarRegistroContable '09',	5479648	,0,0
exec spDicoRegenerarRegistroContable '09',	5479654	,0,0
exec spDicoRegenerarRegistroContable '09',	5479658	,0,0
exec spDicoRegenerarRegistroContable '09',	5479660	,0,0
exec spDicoRegenerarRegistroContable '09',	5479662	,0,0
exec spDicoRegenerarRegistroContable '09',	5490808	,0,0
exec spDicoRegenerarRegistroContable '09',	5491419	,0,0
exec spDicoRegenerarRegistroContable '09',	5491421	,0,0
exec spDicoRegenerarRegistroContable '09',	5582241	,0,0
exec spDicoRegenerarRegistroContable '09',	5582242	,0,0
exec spDicoRegenerarRegistroContable '09',	5583408	,0,0
exec spDicoRegenerarRegistroContable '09',	5589444	,0,0
exec spDicoRegenerarRegistroContable '09',	5589465	,0,0
exec spDicoRegenerarRegistroContable '09',	5589564	,0,0
exec spDicoRegenerarRegistroContable '09',	5636516	,0,0
exec spDicoRegenerarRegistroContable '09',	5668831	,0,0
exec spDicoRegenerarRegistroContable '09',	5668832	,0,0
exec spDicoRegenerarRegistroContable '09',	5668833	,0,0
exec spDicoRegenerarRegistroContable '09',	5668834	,0,0
exec spDicoRegenerarRegistroContable '09',	5668836	,0,0
exec spDicoRegenerarRegistroContable '09',	5668837	,0,0
exec spDicoRegenerarRegistroContable '09',	5668838	,0,0
exec spDicoRegenerarRegistroContable '09',	5668839	,0,0
exec spDicoRegenerarRegistroContable '09',	5668840	,0,0
exec spDicoRegenerarRegistroContable '09',	5668841	,0,0
exec spDicoRegenerarRegistroContable '09',	5668842	,0,0
exec spDicoRegenerarRegistroContable '09',	5668843	,0,0
exec spDicoRegenerarRegistroContable '09',	5668844	,0,0
exec spDicoRegenerarRegistroContable '09',	5668845	,0,0
exec spDicoRegenerarRegistroContable '09',	5668847	,0,0
exec spDicoRegenerarRegistroContable '09',	5668848	,0,0
exec spDicoRegenerarRegistroContable '09',	5668849	,0,0
exec spDicoRegenerarRegistroContable '09',	5668850	,0,0
exec spDicoRegenerarRegistroContable '09',	5668851	,0,0
exec spDicoRegenerarRegistroContable '09',	5668852	,0,0
exec spDicoRegenerarRegistroContable '09',	5668853	,0,0
exec spDicoRegenerarRegistroContable '09',	5668854	,0,0
exec spDicoRegenerarRegistroContable '09',	5668856	,0,0
exec spDicoRegenerarRegistroContable '09',	5668857	,0,0
exec spDicoRegenerarRegistroContable '09',	5668858	,0,0
exec spDicoRegenerarRegistroContable '09',	5668860	,0,0
exec spDicoRegenerarRegistroContable '09',	5668861	,0,0
exec spDicoRegenerarRegistroContable '09',	5668864	,0,0
exec spDicoRegenerarRegistroContable '09',	5668865	,0,0
exec spDicoRegenerarRegistroContable '09',	5668866	,0,0
exec spDicoRegenerarRegistroContable '09',	5668867	,0,0
exec spDicoRegenerarRegistroContable '09',	5668868	,0,0
exec spDicoRegenerarRegistroContable '09',	5668869	,0,0
exec spDicoRegenerarRegistroContable '09',	5668870	,0,0
exec spDicoRegenerarRegistroContable '09',	5668871	,0,0
exec spDicoRegenerarRegistroContable '09',	5711060	,0,0
exec spDicoRegenerarRegistroContable '09',	5711066	,0,0
exec spDicoRegenerarRegistroContable '09',	5727813	,0,0


---comprobacion de diferencias

select sum (debe),sum(haber) from contd where id in (select ID from cont where empresa='09' and estatus='concluido') and cuenta in ('125-202-000',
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

select sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa='09' and estatus='concluido')and cuenta in ('125-202-000',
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
