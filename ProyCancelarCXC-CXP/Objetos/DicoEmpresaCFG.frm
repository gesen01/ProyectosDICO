[Forma]
Clave=DicoEmpresaCFG
Nombre=Configuración Dico
Icono=0
Modulos=(Todos)
MovModulo=(Todos)
VentanaTipoMarco=Diálogo
VentanaPosicionInicial=Centrado
VentanaExclusiva=S
BarraHerramientas=S
AccionesTamanoBoton=15x5
AccionesDerecha=S
ListaCarpetas=(Lista)
CarpetaPrincipal=Lista
ListaAcciones=(Lista)
PosicionInicialIzquierda=377
PosicionInicialArriba=109
PosicionInicialAlturaCliente=607
PosicionInicialAncho=782
PosicionCol1=136
PosicionSec1=264
CarpetasMultilinea=S
[Acciones.Aceptar]
Nombre=Aceptar
Boton=3
NombreEnBoton=S
NombreDesplegar=&Guardar y cerrar
GuardarAntes=S
EnBarraHerramientas=S
TipoAccion=Ventana
ClaveAccion=Aceptar
Activo=S
Visible=S




[Lista]
Estilo=Hoja
Clave=Lista
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A1
Vista=DicoEmpresaCFG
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
CarpetaVisible=S

ListaEnCaptura=DicoEmpresaCFG.Empresa
[Ficha]
Estilo=Ficha
PestanaNombre=Datos Generales
Clave=Ficha
Filtros=S
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Arriba
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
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

Pestana=S
PestanaOtroNombre=S
FiltroGeneral=DicoEmpresaCFG.Empresa = <T>{Info.Empresa}<T>
[Ficha.DicoEmpresaCFG.Empresa]
Carpeta=Ficha
Clave=DicoEmpresaCFG.Empresa
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=10
ColorFondo=Blanco

[Ficha.Empresa.Nombre]
Carpeta=Ficha
Clave=Empresa.Nombre
Editar=S
3D=S
Pegado=S
Tamano=40
ColorFondo=Plata
Efectos=[Negritas]

ValidaNombre=S


[Lista.DicoEmpresaCFG.Empresa]
Carpeta=Lista
Clave=DicoEmpresaCFG.Empresa
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=5
ColorFondo=Blanco




[Lista.Columnas]
Empresa=91


Nombre=229
0=91
1=267
FormaEnvio=201
Almacen=90
Grupo=100
Sucursal=46
DicoCiclo=94
PermitePedido=105
PedidoConExistencia=149
PedidoConDisponible=161
PermiteReservado=128
PermiteFacturaPiso=118
PermiteCotizacion=103
PermiteAvanzarAReservado=169
MovimientoCompraExclusivo=139
MovimientoCompra=124
[Ficha.DicoEmpresaCFG.VentaValidaTraspaso]
Carpeta=Ficha
Clave=DicoEmpresaCFG.VentaValidaTraspaso
Editar=S
LineaNueva=S
3D=S
Tamano=30
ColorFondo=Blanco

[Ficha.DicoEmpresaCFG.VentaValidaTraspasoNumero]
Carpeta=Ficha
Clave=DicoEmpresaCFG.VentaValidaTraspasoNumero
Editar=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco







[Acciones.Nuevo]
Nombre=Nuevo
Boton=1
NombreEnBoton=S
NombreDesplegar=&Nuevo
EnBarraHerramientas=S
EspacioPrevio=S
Carpeta=Ficha
TipoAccion=Controles Captura
ClaveAccion=Registro Insertar
Activo=S
Visible=S

















[Acciones.Eliminar]
Nombre=Eliminar
Boton=5
NombreEnBoton=S
NombreDesplegar=E&liminar
EnBarraHerramientas=S
ConfirmarAntes=S
Carpeta=(Carpeta principal)
TipoAccion=Controles Captura
ClaveAccion=Registro Eliminar
Activo=S
Visible=S
















[Ficha.DicoEmpresaCFG.CapacidadReal]
Carpeta=Ficha
Clave=DicoEmpresaCFG.CapacidadReal
Editar=S
LineaNueva=S
3D=S
Tamano=30
ColorFondo=Blanco
















[Ficha.DicoEmpresaCFG.CompraValidaRequisicionUEN]
Carpeta=Ficha
Clave=DicoEmpresaCFG.CompraValidaRequisicionUEN
Editar=S
LineaNueva=S
3D=S
Tamano=30
ColorFondo=Blanco








[Ficha.DicoEmpresaCFG.SucursalVtaAccesorios]
Carpeta=Ficha
Clave=DicoEmpresaCFG.SucursalVtaAccesorios
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
ColorFondo=Blanco

Tamano=15
[Ficha.DicoEmpresaCFG.AlmacenDevVtaAccesorios]
Carpeta=Ficha
Clave=DicoEmpresaCFG.AlmacenDevVtaAccesorios
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco

[Ficha.DicoEmpresaCFG.FormaEnvioDevVtaAccesorios]
Carpeta=Ficha
Clave=DicoEmpresaCFG.FormaEnvioDevVtaAccesorios
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
ColorFondo=Blanco
Tamano=25


[Ficha.DicoEmpresaCFG.CapacidadRealTipo]
Carpeta=Ficha
Clave=DicoEmpresaCFG.CapacidadRealTipo
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco









[Ficha.DicoEmpresaCFG.ArtEspecialDiasVencimiento]
Carpeta=Ficha
Clave=DicoEmpresaCFG.ArtEspecialDiasVencimiento
Editar=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco









LineaNueva=S
EspacioPrevio=S
[Ficha.DicoEmpresaCFG.ArtEspecialLetraBase]
Carpeta=Ficha
Clave=DicoEmpresaCFG.ArtEspecialLetraBase
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
Tamano=25
ColorFondo=Blanco











[Ficha.DicoEmpresaCFG.CompraDividir]
Carpeta=Ficha
Clave=DicoEmpresaCFG.CompraDividir
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

EspacioPrevio=S
[Ficha.DicoEmpresaCFG.CompraModificarPendiente]
Carpeta=Ficha
Clave=DicoEmpresaCFG.CompraModificarPendiente
Editar=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[Ficha.DicoEmpresaCFG.DicoModificarFechaSinCausa]
Carpeta=Ficha
Clave=DicoEmpresaCFG.DicoModificarFechaSinCausa
Editar=S
ValidaNombre=S
LineaNueva=S
3D=S
ColorFondo=Blanco







[Ficha.DicoEmpresaCFG.ACPermitirMovFechaAnterior]
Carpeta=Ficha
Clave=DicoEmpresaCFG.ACPermitirMovFechaAnterior
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
EspacioPrevio=N
ColorFondo=Blanco

[Ficha.DicoEmpresaCFG.ACGasto]
Carpeta=Ficha
Clave=DicoEmpresaCFG.ACGasto
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco
















EspacioPrevio=S






[Situaciones]
Estilo=Ficha
Pestana=S
PestanaOtroNombre=S
PestanaNombre=Situaciones
Clave=Situaciones
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Clasico
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

CarpetaVisible=S

PermiteEditar=S
[Situaciones.DicoEmpresaCFG.DiasCambioSituacion]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.DiasCambioSituacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

Tamano=30
[Situaciones.DicoEmpresaCFG.FechaCambioSituacionVta]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.FechaCambioSituacionVta
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
ColorFondo=Blanco

[Situaciones.DicoEmpresaCFG.SituacionEntradaCompra]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.SituacionEntradaCompra
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco

[Situaciones.DicoEmpresaCFG.SituacionVenta]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.SituacionVenta
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco






EspacioPrevio=S

[Situaciones.DicoEmpresaCFG.SituacionMovCxPPagos]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.SituacionMovCxPPagos
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco













EspacioPrevio=S








[Accesos]
Estilo=Ficha
Pestana=S
PestanaOtroNombre=S
PestanaNombre=Accesos
Clave=Accesos
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

CarpetaVisible=S

FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Clasico
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
[Accesos.DicoEmpresaCFG.RutaEndososXML]
Carpeta=Accesos
Clave=DicoEmpresaCFG.RutaEndososXML
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[Accesos.DicoEmpresaCFG.ServerImportadora]
Carpeta=Accesos
Clave=DicoEmpresaCFG.ServerImportadora
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco



[Accesos.Columnas]
RutaEndososXML=604
ServerImportadora=304





[Situaciones.DicoEmpresaCFG.SituacionDPT]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.SituacionDPT
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco

[Situaciones.DicoEmpresaCFG.SituacionNuevaDPT]
Carpeta=Situaciones
Clave=DicoEmpresaCFG.SituacionNuevaDPT
Editar=S
LineaNueva=N
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco



[Situaciones.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.SituacionDPT
DicoEmpresaCFG.SituacionDPT=DicoEmpresaCFG.SituacionNuevaDPT
DicoEmpresaCFG.SituacionNuevaDPT=DicoEmpresaCFG.DiasCambioSituacion
DicoEmpresaCFG.DiasCambioSituacion=DicoEmpresaCFG.SituacionVenta
DicoEmpresaCFG.SituacionVenta=DicoEmpresaCFG.FechaCambioSituacionVta
DicoEmpresaCFG.FechaCambioSituacionVta=DicoEmpresaCFG.SituacionMovCxPPagos
DicoEmpresaCFG.SituacionMovCxPPagos=DicoEmpresaCFG.SituacionEntradaCompra
DicoEmpresaCFG.SituacionEntradaCompra=(Fin)





[Accesos.DicoEmpresaCFG.BaseImportadora]
Carpeta=Accesos
Clave=DicoEmpresaCFG.BaseImportadora
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco



[Accesos.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.RutaEndososXML
DicoEmpresaCFG.RutaEndososXML=DicoEmpresaCFG.ServerImportadora
DicoEmpresaCFG.ServerImportadora=DicoEmpresaCFG.BaseImportadora
DicoEmpresaCFG.BaseImportadora=(Fin)














[Ficha.DicoEmpresaCFG.FormaPagoCheque1]
Carpeta=Ficha
Clave=DicoEmpresaCFG.FormaPagoCheque1
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco

[Ficha.DicoEmpresaCFG.FormaPagoCheque2]
Carpeta=Ficha
Clave=DicoEmpresaCFG.FormaPagoCheque2
Editar=S
ValidaNombre=S
3D=S
Tamano=30
ColorFondo=Blanco






[CatExt]
Estilo=Ficha
Pestana=S
Clave=CatExt
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Fuente={Tahoma, 8, Negro, []}
CampoColorLetras=Negro
CampoColorFondo=Blanco
CarpetaVisible=S

Vista=DicoEmpresaCFG
ListaEnCaptura=(Lista)
PestanaOtroNombre=S
PestanaNombre=Cat. Extendido
PermiteEditar=S
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Izquierda
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S

[CatExt.DicoEmpresaCFG.AlmacenDSVCatExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.AlmacenDSVCatExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco



EspacioPrevio=S
[CatExt.Columnas]
AlmacenDSVCatExtendido=113








[CatExt.DicoEmpresaCFG.FormaEnvioDSVCatExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.FormaEnvioDSVCatExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=35
ColorFondo=Blanco

[CatExt.DicoEmpresaCFG.AlmacenDSVDevCatExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.AlmacenDSVDevCatExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
Tamano=20
ColorFondo=Blanco





[CatExt.DicoEmpresaCFG.FormaEnvioDSVDevCatExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.FormaEnvioDSVDevCatExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=35
ColorFondo=Blanco







[CatExt.DicoEmpresaCFG.SepararPedidosCatExtDSV]
Carpeta=CatExt
Clave=DicoEmpresaCFG.SepararPedidosCatExtDSV
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco










[CatExt.DicoEmpresaCFG.DicoCicloCatExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.DicoCicloCatExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[CatExt.DicoEmpresaCFG.SepararPedidosCatExt]
Carpeta=CatExt
Clave=DicoEmpresaCFG.SepararPedidosCatExt
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco










[CatExt.DicoEmpresaCFG.SepararOCsCatExt]
Carpeta=CatExt
Clave=DicoEmpresaCFG.SepararOCsCatExt
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

EspacioPrevio=S
[CatExt.DicoEmpresaCFG.MovOCCatalgoExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.MovOCCatalgoExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[CatExt.DicoEmpresaCFG.SepararOCsCatExtDSV]
Carpeta=CatExt
Clave=DicoEmpresaCFG.SepararOCsCatExtDSV
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[CatExt.DicoEmpresaCFG.MovOCCatalgoExtendidoDSV]
Carpeta=CatExt
Clave=DicoEmpresaCFG.MovOCCatalgoExtendidoDSV
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco









[Ficha.DicoEmpresaCFG.AlmacenCEDI]
Carpeta=Ficha
Clave=DicoEmpresaCFG.AlmacenCEDI
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=10
ColorFondo=Blanco








[CatExt.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.DicoCicloCatExtendido
DicoEmpresaCFG.DicoCicloCatExtendido=DicoEmpresaCFG.SepararPedidosCatExt
DicoEmpresaCFG.SepararPedidosCatExt=DicoEmpresaCFG.SepararPedidosCatExtDSV
DicoEmpresaCFG.SepararPedidosCatExtDSV=DicoEmpresaCFG.AlmacenDSVCatExtendido
DicoEmpresaCFG.AlmacenDSVCatExtendido=DicoEmpresaCFG.FormaEnvioDSVCatExtendido
DicoEmpresaCFG.FormaEnvioDSVCatExtendido=DicoEmpresaCFG.AlmacenDSVDevCatExtendido
DicoEmpresaCFG.AlmacenDSVDevCatExtendido=DicoEmpresaCFG.FormaEnvioDSVDevCatExtendido
DicoEmpresaCFG.FormaEnvioDSVDevCatExtendido=DicoEmpresaCFG.SepararOCsCatExt
DicoEmpresaCFG.SepararOCsCatExt=DicoEmpresaCFG.MovOCCatalgoExtendido
DicoEmpresaCFG.MovOCCatalgoExtendido=DicoEmpresaCFG.SepararOCsCatExtDSV
DicoEmpresaCFG.SepararOCsCatExtDSV=DicoEmpresaCFG.MovOCCatalgoExtendidoDSV
DicoEmpresaCFG.MovOCCatalgoExtendidoDSV=DicoEmpresaCFG.RutaImagenesCatalogoExtendido
DicoEmpresaCFG.RutaImagenesCatalogoExtendido=(Fin)

[CatExt.DicoEmpresaCFG.RutaImagenesCatalogoExtendido]
Carpeta=CatExt
Clave=DicoEmpresaCFG.RutaImagenesCatalogoExtendido
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
Tamano=50
ColorFondo=Blanco













[Ficha.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.Empresa
DicoEmpresaCFG.Empresa=Empresa.Nombre
Empresa.Nombre=DicoEmpresaCFG.AlmacenCEDI
DicoEmpresaCFG.AlmacenCEDI=DicoEmpresaCFG.VentaValidaTraspaso
DicoEmpresaCFG.VentaValidaTraspaso=DicoEmpresaCFG.VentaValidaTraspasoNumero
DicoEmpresaCFG.VentaValidaTraspasoNumero=DicoEmpresaCFG.CapacidadReal
DicoEmpresaCFG.CapacidadReal=DicoEmpresaCFG.CapacidadRealTipo
DicoEmpresaCFG.CapacidadRealTipo=DicoEmpresaCFG.CompraValidaRequisicionUEN
DicoEmpresaCFG.CompraValidaRequisicionUEN=DicoEmpresaCFG.SucursalVtaAccesorios
DicoEmpresaCFG.SucursalVtaAccesorios=DicoEmpresaCFG.AlmacenDevVtaAccesorios
DicoEmpresaCFG.AlmacenDevVtaAccesorios=DicoEmpresaCFG.FormaEnvioDevVtaAccesorios
DicoEmpresaCFG.FormaEnvioDevVtaAccesorios=DicoEmpresaCFG.ArtEspecialDiasVencimiento
DicoEmpresaCFG.ArtEspecialDiasVencimiento=DicoEmpresaCFG.ArtEspecialLetraBase
DicoEmpresaCFG.ArtEspecialLetraBase=DicoEmpresaCFG.CompraDividir
DicoEmpresaCFG.CompraDividir=DicoEmpresaCFG.CompraModificarPendiente
DicoEmpresaCFG.CompraModificarPendiente=DicoEmpresaCFG.DicoModificarFechaSinCausa
DicoEmpresaCFG.DicoModificarFechaSinCausa=DicoEmpresaCFG.ACGasto
DicoEmpresaCFG.ACGasto=DicoEmpresaCFG.ACPermitirMovFechaAnterior
DicoEmpresaCFG.ACPermitirMovFechaAnterior=DicoEmpresaCFG.FormaPagoCheque1
DicoEmpresaCFG.FormaPagoCheque1=DicoEmpresaCFG.FormaPagoCheque2
DicoEmpresaCFG.FormaPagoCheque2=(Fin)




[OtrasConfiguraciones.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.HoraFinConfirmacionLinea24h
DicoEmpresaCFG.HoraFinConfirmacionLinea24h=DicoEmpresaCFG.HoraInicioConfirmacionLinea24h
DicoEmpresaCFG.HoraInicioConfirmacionLinea24h=DicoEmpresaCFG.HoraInicioPolizasBatch
DicoEmpresaCFG.HoraInicioPolizasBatch=DicoEmpresaCFG.HoraFinPolizasBatch
DicoEmpresaCFG.HoraFinPolizasBatch=(Fin)







[OtrasConfig]
Estilo=Ficha
Pestana=S
PestanaOtroNombre=S
PestanaNombre=Otras Config.
Clave=OtrasConfig
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Izquierda
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

CarpetaVisible=S

[OtrasConfig.DicoEmpresaCFG.HoraFinConfirmacionLinea24h]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.HoraFinConfirmacionLinea24h
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[OtrasConfig.DicoEmpresaCFG.HoraInicioConfirmacionLinea24h]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.HoraInicioConfirmacionLinea24h
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

EspacioPrevio=S
[OtrasConfig.DicoEmpresaCFG.HoraInicioPolizasBatch]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.HoraInicioPolizasBatch
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
ColorFondo=Blanco

[OtrasConfig.DicoEmpresaCFG.HoraFinPolizasBatch]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.HoraFinPolizasBatch
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco
















[Acciones.ConfigDicoCiclo]
Nombre=ConfigDicoCiclo
Boton=29
NombreDesplegar=&Config. Ciclo Cat. Extendido
EnBarraHerramientas=S
TipoAccion=Formas
Visible=S



NombreEnBoton=S
ClaveAccion=DICOCicloConfiguracion
Antes=S






ActivoCondicion=ConDatos(DicoEmpresaCFG:DicoEmpresaCFG.DicoCicloCatExtendido)
AntesExpresiones=Asigna(Info.DicoCiclo,DicoEmpresaCFG:DicoEmpresaCFG.DicoCicloCatExtendido)<BR>Asigna(Info.Empresa,DicoEmpresaCFG:DicoEmpresaCFG.Empresa)









[OtrasConfig.DicoEmpresaCFG.ToleranciaCancelacionDIN]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.ToleranciaCancelacionDIN
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
Tamano=10
ColorFondo=Blanco










[OtrasConfig.DicoEmpresaCFG.FechaOperacion]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.FechaOperacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

Tamano=15









[OtrasConfig.DicoEmpresaCFG.MovDevCXCInter]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.MovDevCXCInter
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco




[Acciones.CfgRegHist]
Nombre=CfgRegHist
Boton=53
NombreDesplegar=Reg. &Hist
GuardarAntes=S
EnBarraHerramientas=S
TipoAccion=Formas
ClaveAccion=CfgRegHist
Visible=S
EspacioPrevio=S
Activo=S



[ProcesosInterco]
Estilo=Ficha
Pestana=S
PestanaOtroNombre=S
PestanaNombre=Porcesos Intercompañía
Clave=ProcesosInterco
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Izquierda
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

CarpetaVisible=S

[ProcesosInterco.DicoEmpresaCFG.ProcesoInterco]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.ProcesoInterco
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.MovOrdenVentaInterco]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.MovOrdenVentaInterco
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.MovFacturaInterco]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.MovFacturaInterco
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.MovSolDevInterco]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.MovSolDevInterco
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.MovDevolInterco]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.MovDevolInterco
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=20
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.PolPrecioIntercoAplica]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.PolPrecioIntercoAplica
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
EspacioPrevio=S
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.PolPrecioListaCostos]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.PolPrecioListaCostos
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[ProcesosInterco.DicoEmpresaCFG.PolPrecioporIntercoMarca]
Carpeta=ProcesosInterco
Clave=DicoEmpresaCFG.PolPrecioporIntercoMarca
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco




[AsignacionCalculoFecha.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.TipoAsignacion
DicoEmpresaCFG.TipoAsignacion=DicoEmpresaCFG.ProcesoDesasignaBatch
DicoEmpresaCFG.ProcesoDesasignaBatch=DicoEmpresaCFG.AsignarParcialSueltas
DicoEmpresaCFG.AsignarParcialSueltas=DicoEmpresaCFG.Escenario6
DicoEmpresaCFG.Escenario6=DicoEmpresaCFG.AlmEscenario6
DicoEmpresaCFG.AlmEscenario6=DicoEmpresaCFG.DiasEscenario6D
DicoEmpresaCFG.DiasEscenario6D=DicoEmpresaCFG.DiasEscenario6A
DicoEmpresaCFG.DiasEscenario6A=(Fin)



[AsignCalculoFecha]
Estilo=Ficha
PestanaOtroNombre=S
PestanaNombre=Asignación y Cálculo de Fechas
Clave=AsignCalculoFecha
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Izquierda
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=(Lista)

CarpetaVisible=S
Pestana=S

[AsignCalculoFecha.DicoEmpresaCFG.TipoAsignacion]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.TipoAsignacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=50
ColorFondo=Blanco

[AsignCalculoFecha.DicoEmpresaCFG.ProcesoDesasignaBatch]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.ProcesoDesasignaBatch
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[AsignCalculoFecha.DicoEmpresaCFG.AsignarParcialSueltas]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.AsignarParcialSueltas
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[AsignCalculoFecha.DicoEmpresaCFG.Escenario6]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.Escenario6
Editar=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

LineaNueva=S
EspacioPrevio=S
[AsignCalculoFecha.DicoEmpresaCFG.AlmEscenario6]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.AlmEscenario6
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
Tamano=10
ColorFondo=Blanco

[AsignCalculoFecha.DicoEmpresaCFG.DiasEscenario6D]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.DiasEscenario6D
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco

[AsignCalculoFecha.DicoEmpresaCFG.DiasEscenario6A]
Carpeta=AsignCalculoFecha
Clave=DicoEmpresaCFG.DiasEscenario6A
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco




[DicoCartaMandato]
Estilo=Ficha
Pestana=S
PestanaOtroNombre=S
PestanaNombre=Carta Mandato
Clave=DicoCartaMandato
PermiteEditar=S
AlineacionAutomatica=S
AcomodarTexto=S
MostrarConteoRegistros=S
Zona=A2
Vista=DicoEmpresaCFG
Fuente={Tahoma, 8, Negro, []}
FichaEspacioEntreLineas=6
FichaEspacioNombres=100
FichaEspacioNombresAuto=S
FichaNombres=Izquierda
FichaAlineacion=Izquierda
FichaColorFondo=Plata
FichaAlineacionDerecha=S
CampoColorLetras=Negro
CampoColorFondo=Blanco
ListaEnCaptura=DicoEmpresaCFG.DicoCartaMandato
CarpetaVisible=S

[DicoCartaMandato.DicoEmpresaCFG.DicoCartaMandato]
Carpeta=DicoCartaMandato
Clave=DicoEmpresaCFG.DicoCartaMandato
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco




[ProcesosInterco.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.ProcesoInterco
DicoEmpresaCFG.ProcesoInterco=DicoEmpresaCFG.MovOrdenVentaInterco
DicoEmpresaCFG.MovOrdenVentaInterco=DicoEmpresaCFG.MovFacturaInterco
DicoEmpresaCFG.MovFacturaInterco=DicoEmpresaCFG.MovSolDevInterco
DicoEmpresaCFG.MovSolDevInterco=DicoEmpresaCFG.MovDevolInterco
DicoEmpresaCFG.MovDevolInterco=DicoEmpresaCFG.PolPrecioIntercoAplica
DicoEmpresaCFG.PolPrecioIntercoAplica=DicoEmpresaCFG.PolPrecioporIntercoMarca
DicoEmpresaCFG.PolPrecioporIntercoMarca=DicoEmpresaCFG.PolPrecioListaCostos
DicoEmpresaCFG.PolPrecioListaCostos=(Fin)












[AsignCalculoFecha.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.TipoAsignacion
DicoEmpresaCFG.TipoAsignacion=DicoEmpresaCFG.ProcesoDesasignaBatch
DicoEmpresaCFG.ProcesoDesasignaBatch=DicoEmpresaCFG.AsignarParcialSueltas
DicoEmpresaCFG.AsignarParcialSueltas=DicoEmpresaCFG.Escenario6
DicoEmpresaCFG.Escenario6=DicoEmpresaCFG.AlmEscenario6
DicoEmpresaCFG.AlmEscenario6=DicoEmpresaCFG.DiasEscenario6D
DicoEmpresaCFG.DiasEscenario6D=DicoEmpresaCFG.DiasEscenario6A
DicoEmpresaCFG.DiasEscenario6A=(Fin)

















[OtrasConfig.ListaEnCaptura]
(Inicio)=DicoEmpresaCFG.HoraInicioConfirmacionLinea24h
DicoEmpresaCFG.HoraInicioConfirmacionLinea24h=DicoEmpresaCFG.HoraFinConfirmacionLinea24h
DicoEmpresaCFG.HoraFinConfirmacionLinea24h=DicoEmpresaCFG.HoraInicioPolizasBatch
DicoEmpresaCFG.HoraInicioPolizasBatch=DicoEmpresaCFG.HoraFinPolizasBatch
DicoEmpresaCFG.HoraFinPolizasBatch=DicoEmpresaCFG.ToleranciaCancelacionDIN
DicoEmpresaCFG.ToleranciaCancelacionDIN=DicoEmpresaCFG.FechaOperacion
DicoEmpresaCFG.FechaOperacion=DicoEmpresaCFG.MovDevCXCInter
DicoEmpresaCFG.MovDevCXCInter=DicoEmpresaCFG.MonitorCancelacion
DicoEmpresaCFG.MonitorCancelacion=(Fin)

[OtrasConfig.DicoEmpresaCFG.MonitorCancelacion]
Carpeta=OtrasConfig
Clave=DicoEmpresaCFG.MonitorCancelacion
Editar=S
LineaNueva=S
ValidaNombre=S
3D=S
ColorFondo=Blanco







[Forma.ListaCarpetas]
(Inicio)=Lista
Lista=Ficha
Ficha=Situaciones
Situaciones=Accesos
Accesos=CatExt
CatExt=AsignCalculoFecha
AsignCalculoFecha=ProcesosInterco
ProcesosInterco=OtrasConfig
OtrasConfig=DicoCartaMandato
DicoCartaMandato=(Fin)

[Forma.ListaAcciones]
(Inicio)=Aceptar
Aceptar=Nuevo
Nuevo=Eliminar
Eliminar=ConfigDicoCiclo
ConfigDicoCiclo=CfgRegHist
CfgRegHist=(Fin)
