
[Forma]
Clave=DICOMovCanceladosCx
Icono=0
Modulos=(Todos)
Nombre=Monitor de movimientos a cancelar
VentanaTipoMarco=Normal
VentanaPosicionInicial=Centrado
VentanaEscCerrar=S
VentanaEstadoInicial=Normal
BarraHerramientas=S
AccionesTamanoBoton=15x5
AccionesDerecha=S

ListaCarpetas=(Lista)
CarpetaPrincipal=FichaSinCancelar
PosicionInicialIzquierda=267
PosicionInicialArriba=120
PosicionInicialAlturaCliente=584
PosicionInicialAncho=1001
BarraAyuda=S
BarraAyudaBold=S
ListaAcciones=(Lista)
[FichaSinCancelar]
Estilo=Hoja
Pestana=S
PestanaOtroNombre=S
PestanaNombre=SIN PROCESAR
Clave=FichaSinCancelar
Filtros=S
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A1
Vista=DICOMovCanceladosCx
Fuente={Tahoma, 8, Negro, []}
HojaTitulos=S
HojaMostrarColumnas=S
HojaMostrarRenglones=S
HojaColoresPorEstatus=S
HojaPermiteInsertar=S
HojaPermiteEliminar=S
HojaVistaOmision=Automática
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

FiltroPredefinido=S
FiltroNullNombre=(sin clasificar)
FiltroEnOrden=S
FiltroTodoNombre=(Todo)
FiltroAncho=20
FiltroRespetar=S
FiltroTipo=General
CarpetaVisible=S

FiltroGeneral=DICOMovCanceladosCx.Cancelado=0<BR>AND DICOMovCanceladosCx.Empresa =<T>{Empresa}<T>
[FichaSinCancelar.DICOMovCanceladosCx.IDMov]
Carpeta=FichaSinCancelar
Clave=DICOMovCanceladosCx.IDMov
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[FichaSinCancelar.DICOMovCanceladosCx.Mov]
Carpeta=FichaSinCancelar
Clave=DICOMovCanceladosCx.Mov
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[FichaSinCancelar.DICOMovCanceladosCx.MovID]
Carpeta=FichaSinCancelar
Clave=DICOMovCanceladosCx.MovID
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[FichaSinCancelar.DICOMovCanceladosCx.Modulo]
Carpeta=FichaSinCancelar
Clave=DICOMovCanceladosCx.Modulo
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=5
ColorFondo=Blanco

[FichaSinCancelar.DICOMovCanceladosCx.LogDesc]
Carpeta=FichaSinCancelar
Clave=DICOMovCanceladosCx.LogDesc
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=255
ColorFondo=Blanco

[FichaProcesados]
Estilo=Hoja
Pestana=S
PestanaOtroNombre=S
PestanaNombre=PROCESADOS
Clave=FichaProcesados
Filtros=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A1
Vista=DICOMovCanceladosCx
Fuente={Tahoma, 8, Negro, []}
HojaTitulos=S
HojaMostrarColumnas=S
HojaMostrarRenglones=S
HojaColoresPorEstatus=S
HojaPermiteInsertar=S
HojaPermiteEliminar=S
HojaVistaOmision=Automática
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

FiltroPredefinido=S
FiltroNullNombre=(sin clasificar)
FiltroEnOrden=S
FiltroTodoNombre=(Todo)
FiltroAncho=20
FiltroRespetar=S
FiltroTipo=General
CarpetaVisible=S
BusquedaRapidaControles=S

FiltroGeneral=DICOMovCanceladosCx.Cancelado=1<BR>AND DICOMovCanceladosCx.Empresa=<T>{Empresa}<T>
FiltroFechas=S
FiltroModificarEstatus=S
FiltroCambiarPeriodo=S
FiltroBuscarEn=S
FiltroFechasCambiar=S
FiltroEmpresas=S
FiltroFechasDefault=Este Mes
FiltroFechasNormal=S
FiltroFechasCancelacion=DICOMovCanceladosCx.Cancelado
FiltroFechasNombre=&Fecha
[FichaProcesados.DICOMovCanceladosCx.IDMov]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.IDMov
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=255
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.Mov]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.Mov
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.MovID]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.MovID
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.Modulo]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.Modulo
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=5
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.FechaCancelacion]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.FechaCancelacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.FechaAfectacion]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.FechaAfectacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[FichaProcesados.DICOMovCanceladosCx.LogDesc]
Carpeta=FichaProcesados
Clave=DICOMovCanceladosCx.LogDesc
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=255
ColorFondo=Blanco


[FichaSinCancelar.Columnas]
IDMov=64
Mov=129
MovID=82
Modulo=38
LogDesc=604

[FichaProcesados.Columnas]
IDMov=64
Mov=155
MovID=77
Modulo=58
FechaCancelacion=123
FechaAfectacion=109
LogDesc=604




[FichaSinCancelar.ListaEnCaptura]
(Inicio)=DICOMovCanceladosCx.IDMov
DICOMovCanceladosCx.IDMov=DICOMovCanceladosCx.Mov
DICOMovCanceladosCx.Mov=DICOMovCanceladosCx.MovID
DICOMovCanceladosCx.MovID=DICOMovCanceladosCx.Modulo
DICOMovCanceladosCx.Modulo=DICOMovCanceladosCx.LogDesc
DICOMovCanceladosCx.LogDesc=(Fin)






[Acciones.Cerrar]
Nombre=Cerrar
Boton=23
NombreEnBoton=S
NombreDesplegar=&Cerrar
EnBarraHerramientas=S
TipoAccion=Ventana
Activo=S
Visible=S


ClaveAccion=Cerrar
[Acciones.Procesar]
Nombre=Procesar
Boton=7
NombreEnBoton=S
NombreDesplegar=&Procesar
EnBarraHerramientas=S
TipoAccion=Expresion
Activo=S
Visible=S







GuardarAntes=S




EspacioPrevio=S
Expresion=Si<BR>    Confirmacion(<T>¿Estas seguro en cancelar los movimientos capturados<T>,BotonSi,BotonNo)=BotonSi<BR>Entonces<BR>       EjecutarSQL(<T>EXEC xpDICOCancelaMovsCx :tEmpresa, :tUser,:nEstacio<T>,Empresa,Usuario,EstacionTrabajo)<BR>       ActualizarVista<BR>       ActualizarForma<BR>       Forma.IrCarpeta(<T>FichaProcesados<T>)<BR>Sino<BR>    AbortarOperacion<BR>Fin
[Acciones.Guardar]
Nombre=Guardar
Boton=3
NombreEnBoton=S
NombreDesplegar=&Guardar
EnBarraHerramientas=S
TipoAccion=Controles Captura
ClaveAccion=Guardar Cambios
Activo=S
Visible=S













[FichaProcesados.ListaEnCaptura]
(Inicio)=DICOMovCanceladosCx.IDMov
DICOMovCanceladosCx.IDMov=DICOMovCanceladosCx.Mov
DICOMovCanceladosCx.Mov=DICOMovCanceladosCx.MovID
DICOMovCanceladosCx.MovID=DICOMovCanceladosCx.Modulo
DICOMovCanceladosCx.Modulo=DICOMovCanceladosCx.FechaCancelacion
DICOMovCanceladosCx.FechaCancelacion=DICOMovCanceladosCx.FechaAfectacion
DICOMovCanceladosCx.FechaAfectacion=DICOMovCanceladosCx.LogDesc
DICOMovCanceladosCx.LogDesc=(Fin)
















[Acciones.Actualizar]
Nombre=Actualizar
Boton=82
NombreEnBoton=S
NombreDesplegar=&Actualizar
EnBarraHerramientas=S
EspacioPrevio=S
TipoAccion=Expresion
Expresion=ActualizarVista<BR>ActualizarForma<BR> Forma.IrCarpeta(<T>FichaProcesados<T>)
Activo=S
Visible=S



[Forma.ListaCarpetas]
(Inicio)=FichaSinCancelar
FichaSinCancelar=FichaProcesados
FichaProcesados=(Fin)

[Forma.ListaAcciones]
(Inicio)=Cerrar
Cerrar=Guardar
Guardar=Procesar
Procesar=Actualizar
Actualizar=(Fin)
