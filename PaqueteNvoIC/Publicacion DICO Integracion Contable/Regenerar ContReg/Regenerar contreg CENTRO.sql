-------obtencion de polizas faltantes de contreg---
select * from empresa

select distinct id from contd where id in (select ID from cont where empresa='02' and estatus='concluido') and cuenta in ('125-202-000',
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
(select distinct id from contreg where id in (select ID from cont where empresa='02' and estatus='concluido')and cuenta in ('125-202-000',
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
go


----generacion de polizas faltantes contreg

exec spDicoRegenerarRegistroContable '02',	6215307	,0,0
exec spDicoRegenerarRegistroContable '02',	7651152	,0,0
exec spDicoRegenerarRegistroContable '02',	8494402	,0,0
exec spDicoRegenerarRegistroContable '02',	20422990	,0,0
exec spDicoRegenerarRegistroContable '02',	28497030	,0,0
exec spDicoRegenerarRegistroContable '02',	28560000	,0,0
exec spDicoRegenerarRegistroContable '02',	28600179	,0,0
exec spDicoRegenerarRegistroContable '02',	29101856	,0,0
exec spDicoRegenerarRegistroContable '02',	29159976	,0,0
exec spDicoRegenerarRegistroContable '02',	29175053	,0,0
exec spDicoRegenerarRegistroContable '02',	29183923	,0,0
exec spDicoRegenerarRegistroContable '02',	29183928	,0,0
exec spDicoRegenerarRegistroContable '02',	29224133	,0,0
exec spDicoRegenerarRegistroContable '02',	29251725	,0,0
exec spDicoRegenerarRegistroContable '02',	29280373	,0,0
exec spDicoRegenerarRegistroContable '02',	29310081	,0,0
exec spDicoRegenerarRegistroContable '02',	29315440	,0,0
exec spDicoRegenerarRegistroContable '02',	29315445	,0,0
exec spDicoRegenerarRegistroContable '02',	29315545	,0,0
exec spDicoRegenerarRegistroContable '02',	29315547	,0,0
exec spDicoRegenerarRegistroContable '02',	29315893	,0,0
exec spDicoRegenerarRegistroContable '02',	29370501	,0,0
exec spDicoRegenerarRegistroContable '02',	29370502	,0,0
exec spDicoRegenerarRegistroContable '02',	29370505	,0,0
exec spDicoRegenerarRegistroContable '02',	29370506	,0,0
exec spDicoRegenerarRegistroContable '02',	29370507	,0,0
exec spDicoRegenerarRegistroContable '02',	29370508	,0,0
exec spDicoRegenerarRegistroContable '02',	29370509	,0,0
exec spDicoRegenerarRegistroContable '02',	29370514	,0,0
exec spDicoRegenerarRegistroContable '02',	29370525	,0,0
exec spDicoRegenerarRegistroContable '02',	29370530	,0,0
exec spDicoRegenerarRegistroContable '02',	29370533	,0,0
exec spDicoRegenerarRegistroContable '02',	29370534	,0,0
exec spDicoRegenerarRegistroContable '02',	29370539	,0,0
exec spDicoRegenerarRegistroContable '02',	29370550	,0,0
exec spDicoRegenerarRegistroContable '02',	29370551	,0,0
exec spDicoRegenerarRegistroContable '02',	29370554	,0,0
exec spDicoRegenerarRegistroContable '02',	29370555	,0,0
exec spDicoRegenerarRegistroContable '02',	29380456	,0,0
exec spDicoRegenerarRegistroContable '02',	29384210	,0,0
exec spDicoRegenerarRegistroContable '02',	29414440	,0,0
exec spDicoRegenerarRegistroContable '02',	29416468	,0,0
exec spDicoRegenerarRegistroContable '02',	29482827	,0,0
exec spDicoRegenerarRegistroContable '02',	29584368	,0,0
exec spDicoRegenerarRegistroContable '02',	29800642	,0,0
exec spDicoRegenerarRegistroContable '02',	29800645	,0,0
exec spDicoRegenerarRegistroContable '02',	29891654	,0,0
exec spDicoRegenerarRegistroContable '02',	29994520	,0,0
exec spDicoRegenerarRegistroContable '02',	29994521	,0,0
exec spDicoRegenerarRegistroContable '02',	29994632	,0,0
exec spDicoRegenerarRegistroContable '02',	29994790	,0,0
exec spDicoRegenerarRegistroContable '02',	30036112	,0,0
exec spDicoRegenerarRegistroContable '02',	30036129	,0,0
exec spDicoRegenerarRegistroContable '02',	30118243	,0,0
exec spDicoRegenerarRegistroContable '02',	30135736	,0,0
exec spDicoRegenerarRegistroContable '02',	30135739	,0,0
exec spDicoRegenerarRegistroContable '02',	30135740	,0,0
exec spDicoRegenerarRegistroContable '02',	30224759	,0,0
exec spDicoRegenerarRegistroContable '02',	30362453	,0,0
exec spDicoRegenerarRegistroContable '02',	30372494	,0,0
exec spDicoRegenerarRegistroContable '02',	30372497	,0,0
exec spDicoRegenerarRegistroContable '02',	30436202	,0,0
exec spDicoRegenerarRegistroContable '02',	30461096	,0,0
exec spDicoRegenerarRegistroContable '02',	30465477	,0,0
exec spDicoRegenerarRegistroContable '02',	30490565	,0,0
exec spDicoRegenerarRegistroContable '02',	30492982	,0,0
exec spDicoRegenerarRegistroContable '02',	30520393	,0,0
exec spDicoRegenerarRegistroContable '02',	30524081	,0,0
exec spDicoRegenerarRegistroContable '02',	30545472	,0,0
exec spDicoRegenerarRegistroContable '02',	30545509	,0,0
exec spDicoRegenerarRegistroContable '02',	30598557	,0,0
exec spDicoRegenerarRegistroContable '02',	30606527	,0,0
exec spDicoRegenerarRegistroContable '02',	30642388	,0,0
exec spDicoRegenerarRegistroContable '02',	30645410	,0,0
exec spDicoRegenerarRegistroContable '02',	30748935	,0,0
exec spDicoRegenerarRegistroContable '02',	30872292	,0,0
exec spDicoRegenerarRegistroContable '02',	30892111	,0,0
exec spDicoRegenerarRegistroContable '02',	30898805	,0,0
exec spDicoRegenerarRegistroContable '02',	30915091	,0,0
exec spDicoRegenerarRegistroContable '02',	30922490	,0,0
exec spDicoRegenerarRegistroContable '02',	30962452	,0,0
exec spDicoRegenerarRegistroContable '02',	31013033	,0,0
exec spDicoRegenerarRegistroContable '02',	31016374	,0,0
exec spDicoRegenerarRegistroContable '02',	31069136	,0,0
exec spDicoRegenerarRegistroContable '02',	31086803	,0,0
exec spDicoRegenerarRegistroContable '02',	31086932	,0,0
exec spDicoRegenerarRegistroContable '02',	31091841	,0,0
exec spDicoRegenerarRegistroContable '02',	31131018	,0,0
exec spDicoRegenerarRegistroContable '02',	31131021	,0,0
exec spDicoRegenerarRegistroContable '02',	31146204	,0,0
exec spDicoRegenerarRegistroContable '02',	31151651	,0,0
exec spDicoRegenerarRegistroContable '02',	31167793	,0,0
exec spDicoRegenerarRegistroContable '02',	31181543	,0,0
exec spDicoRegenerarRegistroContable '02',	31184069	,0,0
exec spDicoRegenerarRegistroContable '02',	31184074	,0,0
exec spDicoRegenerarRegistroContable '02',	31191984	,0,0
exec spDicoRegenerarRegistroContable '02',	31203847	,0,0
exec spDicoRegenerarRegistroContable '02',	31203848	,0,0
exec spDicoRegenerarRegistroContable '02',	31203849	,0,0
exec spDicoRegenerarRegistroContable '02',	31207664	,0,0
exec spDicoRegenerarRegistroContable '02',	31237330	,0,0
exec spDicoRegenerarRegistroContable '02',	31250654	,0,0
exec spDicoRegenerarRegistroContable '02',	31250697	,0,0
exec spDicoRegenerarRegistroContable '02',	31250730	,0,0
exec spDicoRegenerarRegistroContable '02',	31250731	,0,0
exec spDicoRegenerarRegistroContable '02',	31250732	,0,0
exec spDicoRegenerarRegistroContable '02',	31259833	,0,0
exec spDicoRegenerarRegistroContable '02',	31269929	,0,0
exec spDicoRegenerarRegistroContable '02',	31276715	,0,0
exec spDicoRegenerarRegistroContable '02',	31292985	,0,0
exec spDicoRegenerarRegistroContable '02',	31306114	,0,0
exec spDicoRegenerarRegistroContable '02',	31306115	,0,0
exec spDicoRegenerarRegistroContable '02',	31334814	,0,0
exec spDicoRegenerarRegistroContable '02',	31337573	,0,0
exec spDicoRegenerarRegistroContable '02',	31360348	,0,0
exec spDicoRegenerarRegistroContable '02',	31361199	,0,0
exec spDicoRegenerarRegistroContable '02',	31399492	,0,0
exec spDicoRegenerarRegistroContable '02',	31411961	,0,0
exec spDicoRegenerarRegistroContable '02',	31412029	,0,0
exec spDicoRegenerarRegistroContable '02',	31426417	,0,0
exec spDicoRegenerarRegistroContable '02',	31442189	,0,0
exec spDicoRegenerarRegistroContable '02',	31447255	,0,0
exec spDicoRegenerarRegistroContable '02',	31466331	,0,0
exec spDicoRegenerarRegistroContable '02',	31466703	,0,0
exec spDicoRegenerarRegistroContable '02',	31484065	,0,0
exec spDicoRegenerarRegistroContable '02',	31484086	,0,0
exec spDicoRegenerarRegistroContable '02',	31519288	,0,0
exec spDicoRegenerarRegistroContable '02',	31521833	,0,0
exec spDicoRegenerarRegistroContable '02',	31535923	,0,0
exec spDicoRegenerarRegistroContable '02',	31535936	,0,0
exec spDicoRegenerarRegistroContable '02',	31539019	,0,0
exec spDicoRegenerarRegistroContable '02',	31539020	,0,0
exec spDicoRegenerarRegistroContable '02',	31540978	,0,0
exec spDicoRegenerarRegistroContable '02',	31560913	,0,0
exec spDicoRegenerarRegistroContable '02',	31577308	,0,0

---comprobacion de diferencias

select sum (debe),sum(haber) from contd where id in (select ID from cont where empresa='02' and estatus='concluido') and cuenta in ('125-202-000',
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

select sum (debe),sum(haber) from contreg where id in (select ID from cont where empresa='02' and estatus='concluido')and cuenta in ('125-202-000',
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
