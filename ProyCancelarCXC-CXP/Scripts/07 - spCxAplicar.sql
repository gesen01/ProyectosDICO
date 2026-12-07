SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
/***********************************************************
* Descripcion: La siguiente herramienta permite realizar la cacelacion de aquellos movimientos que tuvieron una aplicacion incorrecta en el orden de cancelacion 
* en los modulos de CXC y CXP
--IGGR. Verifica que exita en la tabla de movimientos cancelar y de estar dentro de estos, las variables las asigne aun cuando el origen donde se aplica esta cancelado  17/11/2026
* Fecha:   07/09/2026
* Autor: 
* EXEC xpDICOCancelaMovsCx '83','SISTEMAS','01/02/2026',1
* Log de cambios
* Fecha		Modificado			Comentarios
************************************************************
*  Version Inicial
************************************************************/
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='spCxAplicar')
DROP PROCEDURE spCxAplicar
GO
CREATE PROCEDURE spCxAplicar
@ID		  		int,
@Accion			char(20),
@Empresa			char(5),
@Usuario			char(10),
@Modulo			char(5),
@Mov			char(20),
@MovID			varchar(20),
@MovTipo   			char(20),
@MovMoneda			char(10),
@MovTipoCambio		float,
@Referencia			varchar(50),
@Concepto			varchar(50),
@Proyecto			varchar(50),
@Condicion			varchar(50) OUTPUT,
@Vencimiento		datetime    OUTPUT,
@FechaEmision		datetime,
@FechaAfectacion		datetime,
@FechaRegistro		datetime,
@Ejercicio			int,
@Periodo			int,
@Contacto			char(10),
@ContactoEnviarA		int,
@ContactoMoneda		char(10),
@ContactoFactor		float,
@ContactoTipoCambio		float,
@Agente			char(10),
@Importe			money,
@Impuestos			money,
@Retencion			money,
@Retencion2			money,
@Retencion3			money,
@ImporteTotal		money,
@Conexion			bit,
@SincroFinal		bit,
@Sucursal			int,
@SucursalDestino		int,
@SucursalOrigen		int,
@OrigenTipo			char(10),
@OrigenMovTipo		char(20),
@MovAplica			char(20),
@MovAplicaID		varchar(20),
@MovAplicaMovTipo		char(20),
@CfgContX			bit,
@CfgContXGenerar		char(20),
@CfgEmbarcar		bit,
@AutoAjuste			money,
@AutoAjusteMov		money,
@CfgDescuentoRecargos	bit,
@CfgRefinanciamientoTasa 	float,
@CfgComisionCreditos	bit,
@CfgMovCargoDiverso		char(20),
@CfgMovCreditoDiverso	char(20),
@CfgVentaComisionesCobradas	bit,
@CfgComisionBase		char(20),
@CfgRetencionAlPago		bit,
@CfgRetencionMov		char(20),
@CfgRetencionAcreedor	char(10),
@CfgRetencionConcepto	varchar(50),
@CfgRetencion2Acreedor	char(10),
@CfgRetencion2Concepto	varchar(50),
@CfgRetencion3Acreedor	char(10),
@CfgRetencion3Concepto	varchar(50),
@CfgAC			bit,
@VerificarAplica		bit,
@TieneDescuentoRecargos	bit		OUTPUT,
@AplicaPosfechado		bit		OUTPUT,
@ImporteAplicado		money		OUTPUT,
@RedondeoMonetarios		int,
@Ok 			int		OUTPUT,
@OkRef 			varchar(255)	OUTPUT
WITH ENCRYPTION
AS BEGIN
DECLARE
@DiversoID			int,
@DiversoMov			char(20),
@DiversoMovID		varchar(20),
@DiversoImporte		money,
@DiversoSaldo		money,
@IDGenerar			int,
@EsCargo			bit,
@RamaAfectar		char(5),
@RamaEfectivo		char(5),
@RamaRedondeo		char(5),
@Abono			bit,
@IDAplica			int,
@IDOrigen			int,
@IDMovAplica		int,
@AplicaMov			char(20),
@AplicaMovID		varchar(20),
@ImporteAplicarFactor	int,
@ImporteAplicar		money,
@OrdinariosAplicar		money,
@OrdinariosNetos		money,
@OtrosCargos		money,
@MoratoriosAplicar		money,
@MoratoriosNetos		money,
@ImporteNeto		money,
@SumaImporteNeto		money,
@Saldo			money,
@SaldoCto			money,
@AutoAjusteD		money,
@Ligado			bit,
@LigadoDR			bit,
@Estatus			char(20),
@ContactoImporte	 	money,
@ContactoOrdinarios	 	money,
@ContactoMoratorios 	money,
@ImporteDetalle		money,
@Renglon			float,
@RenglonSub			float,
@AplicaEstatus		char(15),
@AplicaEstatusNuevo		char(15),
@AplicaMovTipo		char(20),
@AplicaMoneda		char(10),
@AplicaTipoCambio		float,
@AplicaContacto		char(10),
@AplicaSaldo		money,
@AplicaSaldoN		money,
@AplicaSaldoOrdinarios	money,
@AplicaSaldoOrdinariosN	money,
@AplicaSaldoMoratorios	money,
@AplicaSaldoMoratoriosN	money,
@AplicaImporte		money,
@AplicaImporteTotal		money,
@AplicaImporteNeto		money,
@AplicaComisionTotal	money,
@AplicaComisionPendiente	money,
@AplicaComisionPendienteN	money,
@AplicaVencimiento		datetime,
@AplicaFechaEmision		datetime,
@AplicaFecha		datetime,
@AplicaFechaAnterior	datetime,
@AplicaAgente		char(10),
@AplicaLineaCredito		varchar(20),
@ImpuestoAdicional		float,
@NuevoVencimiento		datetime,
@AfectarComision		bit,
@DescuentoRecargos		money,
@ImporteComision		money,
@CxModulo			char(5),
@CxMov			char(20),
@CxMovID			varchar(20),
@AplicaSucursal		int,
@AplicaDifID		int,
@AplicaDifMov		char(20),
@AplicaDifMovID		varchar(20),
@AplicaDifMovTipo		char(20),
@AplicaDifEnviarA		int,
@AplicaDifConcepto		varchar(50),
@AplicaDifReferencia	varchar(50),
@AplicaDifImporte		money,
@AplicaDifImporteCto	money,
@AplicaDifImpuestos		money,
@AplicaDifImpuestosCto	money,
@AplicaDifImporteDetalle	money,
@AplicaDifImporteDetalleCto	money,
@AplicaDifEnRojo		bit,
@AplicaSaldoFactor		float,
@AplicaRetencionAlPago	bit,
@AplicaRetencion		money,
@AplicaRetencion2		money,
@AplicaRetencion3		money,
@AplicaConcepto		varchar(50),
@AplicaOrigenTipo 		varchar(10),
@AplicaOrigen 		varchar(20),
@AplicaOrigenID		varchar(20),
@AplicaFactor		float,
@RetencionConcepto		varchar(50),
@Retencion2Concepto		varchar(50),
@Retencion3Concepto		varchar(50),
@IVA			float,
@DRID			int,
@DRRenglon			float,
@DRMov			char(20),
@DRMovID			varchar(20),
@DRAplica			char(20),
@DRAplicaID			varchar(20),
@DRConcepto			varchar(50),
@DRImporte			money,
@DRImpuestos		money,
@DRImporteTotal		money,
@DREsCredito		bit,
@MovDescuento		char(20),
@MovRecargos		char(20),
@ConceptoDescuento		varchar(50),
@ConceptoRecargos		varchar(50),
@UltimoVencimiento		datetime,
@FechaConclusion		datetime,
@EsReferencia			bit,
@Peru				bit,
@PPTO				bit,
@CfgPeruRetenciones			bit,
@CfgPeruRetencionesTopeExcento	money,
@ContactoAfectar			char(10)
SELECT @PPTO = PPTO FROM EmpresaGral WHERE Empresa = @Empresa
SELECT @Peru = Peru FROM Version
/*IF @Peru = 1
SELECT @CfgPeruRetenciones            = ISNULL(PeruRetenciones, 0),
@CfgPeruRetencionesTopeExcento = ISNULL(PeruRetencionesTopeExcento, 0)
FROM EmpresaCfg2
WHERE Empresa = @Empresa*/
IF @VerificarAplica = 0
BEGIN
CREATE TABLE #CxAplicaMovImpuesto (
Renglon		float		NOT NULL,
RenglonSub	int		NOT NULL,
Impuesto1	float		NULL,
Impuesto2	float		NULL,
Impuesto3	float		NULL,
Importe1	money		NULL,
Importe2	money		NULL,
Importe3	money		NULL,
SubTotal	money		NULL,
LoteFijo	varchar(20)	COLLATE Database_Default NULL)
IF @PPTO = 1
CREATE TABLE #CxAplicaMovPresupuesto (
Renglon		float		NOT NULL,
RenglonSub		int		NOT NULL,
Importe		money		NULL,
CuentaPresupuesto	varchar(20)	COLLATE Database_Default NULL)
END
SELECT @ContactoAfectar = @Contacto
SELECT @SumaImporteNeto = 0.0, @ImporteAplicado = 0.0, @TieneDescuentoRecargos = 0, @AplicaPosfechado = 0, @AfectarComision = 0, @UltimoVencimiento = NULL, @IDMovAplica = NULL
IF @Modulo = 'CXC' SELECT @RamaEfectivo = 'CEFE', @RamaRedondeo = 'CRND' ELSE
IF @Modulo = 'CXP' SELECT @RamaEfectivo = 'PEFE', @RamaRedondeo = 'PRND'
IF @MovAplica IS NOT NULL AND @MovAplicaID IS NOT NULL AND @MovAplicaMovTipo IS NOT NULL
BEGIN
IF @Modulo = 'CXC' SELECT @IDMovAplica = ID FROM Cxc WHERE Empresa = @Empresa AND Mov = @MovAplica AND MovID = @MovAplicaID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO') ELSE
IF @Modulo = 'CXP' SELECT @IDMovAplica = ID FROM Cxp WHERE Empresa = @Empresa AND Mov = @MovAplica AND MovID = @MovAplicaID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO')
END
IF @MovTipo NOT IN ('CXC.A', 'CXC.AR', 'CXC.AA', 'CXC.AF', 'CXP.A', 'CXP.AA', 'CXP.AF') OR @Accion = 'CANCELAR'
BEGIN
IF @Modulo = 'CXC'
DECLARE crCxDetalle CURSOR LOCAL
FOR SELECT Renglon, RenglonSub, NULLIF(RTRIM(Aplica), ''), AplicaID, ISNULL(Importe, 0.0),
ISNULL(InteresesOrdinarios, 0.0), ISNULL(InteresesOrdinarios*(1-(ISNULL(InteresesOrdinariosQuita, 0.0)/100)), 0.0),
ISNULL(InteresesMoratorios, 0.0), ISNULL(InteresesMoratorios*(1-(ISNULL(InteresesMoratoriosQuita, 0.0)/100)), 0.0),
ISNULL(ImpuestoAdicional, 0.0), ISNULL(OtrosCargos, 0.0),
Fecha, FechaAnterior, ISNULL(DescuentoRecargos, 0.0), Ligado, LigadoDR, ISNULL(EsReferencia, 0) FROM CxcD WHERE ID = @ID
ELSE
IF @Modulo = 'CXP'
DECLARE crCxDetalle CURSOR LOCAL
FOR SELECT Renglon, RenglonSub, NULLIF(RTRIM(Aplica), ''), AplicaID, ISNULL(Importe, 0.0),
ISNULL(InteresesOrdinarios, 0.0), ISNULL(InteresesOrdinarios*(1-(ISNULL(InteresesOrdinariosQuita, 0.0)/100)), 0.0),
ISNULL(InteresesMoratorios, 0.0), ISNULL(InteresesMoratorios*(1-(ISNULL(InteresesMoratoriosQuita, 0.0)/100)), 0.0),
0.0, 0.0,
Fecha, FechaAnterior, ISNULL(DescuentoRecargos, 0.0), Ligado, LigadoDR, 0 FROM CxpD WHERE ID = @ID
ELSE
IF @Modulo = 'AGENT'
DECLARE crCxDetalle CURSOR LOCAL
FOR SELECT Renglon, RenglonSub, NULLIF(RTRIM(Aplica), ''), AplicaID, ISNULL(Importe, 0.0),
0.0, 0.0,
0.0, 0.0,
0.0, 0.0,
GETDATE(), GETDATE(), 0.0, 0, 0, 0 FROM AgentD WHERE ID = @ID
OPEN crCxDetalle
FETCH NEXT FROM crCxDetalle INTO @Renglon, @RenglonSub, @AplicaMov, @AplicaMovID, @ImporteAplicar, @OrdinariosAplicar, @OrdinariosNetos, @MoratoriosAplicar, @MoratoriosNetos, @ImpuestoAdicional, @OtrosCargos, @AplicaFecha, @AplicaFechaAnterior, @DescuentoRecargos, @Ligado, @LigadoDR, @EsReferencia
IF @@ERROR <> 0 SELECT @Ok = 1
WHILE @@FETCH_STATUS <> -1 AND @Ok IS NULL
BEGIN
IF @AplicaMov = @MovAplica AND @AplicaMovID = @MovAplicaID SELECT @Ok = 20180
SELECT @AplicaMovTipo = Clave FROM MovTipo WHERE Modulo = @Modulo AND Mov = @AplicaMov
IF @@FETCH_STATUS <> -2 AND (@ImporteAplicar <> 0.0 OR @OrdinariosAplicar <> 0.0 OR @MoratoriosAplicar <> 0.0 OR @OtrosCargos <> 0.0 OR @Modulo = 'AGENT') AND @Ok IS NULL
BEGIN
SELECT @ImporteNeto = @ImporteAplicar + @DescuentoRecargos
IF @DescuentoRecargos < 0.0 SELECT @ImporteAplicar = @ImporteAplicar + @DescuentoRecargos
IF @AplicaMovTipo IN ('CXC.DP','CXP.DP') SELECT @AplicaPosfechado = 1
IF @MovTipo = 'AGENT.P'
BEGIN
IF @AplicaMovTipo IN ('AGENT.D', 'AGENT.A')
BEGIN
IF @ImporteAplicar > 0.0 SELECT @Ok = 30350
END ELSE
IF @ImporteAplicar < 0.0 SELECT @Ok = 30351
END ELSE
IF @MovTipo = 'AGENT.CO'
BEGIN
IF @AplicaMovTipo IN ('AGENT.D', 'AGENT.A')
BEGIN
IF @ImporteAplicar < 0.0 SELECT @Ok = 30351
END ELSE
IF @ImporteAplicar > 0.0 SELECT @Ok = 30350
END
IF @VerificarAplica = 1
BEGIN
IF @Modulo = 'CXC'   SELECT @AplicaMoneda = ClienteMoneda, 	@AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaSaldoOrdinarios = ISNULL(InteresesOrdinarios, 0.0), @AplicaSaldoMoratorios = ISNULL(InteresesMoratorios, 0.0), @AplicaContacto = Cliente,   @AplicaVencimiento = Vencimiento FROM Cxc WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @Modulo = 'CXP'   SELECT @AplicaMoneda = ProveedorMoneda, 	@AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaSaldoOrdinarios = ISNULL(InteresesOrdinarios, 0.0), @AplicaSaldoMoratorios = ISNULL(InteresesMoratorios, 0.0), @AplicaContacto = Proveedor, @AplicaVencimiento = Vencimiento FROM Cxp WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @Modulo = 'AGENT' SELECT @AplicaMoneda = Moneda, 		@AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaContacto = Agente FROM Agent WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus IN ('PENDIENTE', 'CONCLUIDO')
IF (@AplicaContacto <> @Contacto) OR (@AplicaMoneda <> @ContactoMoneda) SELECT @Ok = 30210
IF @UltimoVencimiento IS NULL OR @AplicaVencimiento > @UltimoVencimiento SELECT @UltimoVencimiento = @AplicaVencimiento
IF @MovTipo = 'CXC.RM'
BEGIN
IF ROUND(@ImporteAplicar, @RedondeoMonetarios) <> ROUND(Convert(Money, @AplicaSaldo*DATEDIFF(day, @AplicaVencimiento, @AplicaFecha)*(@CfgRefinanciamientoTasa/100.0)), @RedondeoMonetarios)
SELECT @Ok = 30240
END
IF @Modulo = 'CXC' AND @MovTipo = 'CXC.DC' AND @AplicaMovTipo NOT IN ('CXC.NC', 'CXC.NCD', 'CXC.DAC', 'CXC.NCF', 'CXC.DV', 'CXC.A', 'CXC.AR', 'CXC.DA') SELECT @Ok = 20180 ELSE
IF @Modulo = 'CXP' AND @MovTipo = 'CXP.DC' AND @AplicaMovTipo NOT IN ('CXP.NC', 'CXP.NCD', 'CXP.DAC', 'CXP.NCF', 'CXP.A', 'CXP.DA') SELECT @Ok = 20180
END
IF @DescuentoRecargos <> 0.0
BEGIN
IF @MovTipo IN ('CXC.C', 'CXC.D', 'CXC.DM', 'CXC.ANC', 'CXP.P', 'CXP.D', 'CXP.DM', 'CXP.PAG', 'CXP.ANC') AND @CfgDescuentoRecargos = 1
BEGIN
SELECT @TieneDescuentoRecargos = 1
END ELSE SELECT @Ok = 30325
END
SELECT @ContactoImporte    = @ImporteAplicar / @ContactoFactor,
@ContactoOrdinarios = @OrdinariosAplicar / @ContactoFactor,
@ContactoMoratorios = @MoratoriosAplicar / @ContactoFactor
IF UPPER(@AplicaMov) IN ('EFECTIVO A FAVOR', 'SALDO A FAVOR', 'REDONDEO', 'ANTICIPOS ACUMULADOS')
BEGIN
IF @MovTipo IN ('CXC.IM', 'CXC.RM') SELECT @Ok = 20180
IF @VerificarAplica = 0
BEGIN
IF @MovTipo IN ('CXC.DA', 'CXC.DC', 'CXC.ACA', 'CXP.ACA', 'CXP.DA', 'CXP.DC') SELECT @EsCargo = 1 ELSE SELECT @EsCargo = 0
IF @Accion = 'CANCELAR' SELECT @EsCargo = ~@EsCargo
IF UPPER(@AplicaMov) = 'REDONDEO' SELECT @RamaAfectar = @RamaRedondeo ELSE SELECT @RamaAfectar = @RamaEfectivo
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @RamaAfectar, @ContactoMoneda, @ContactoTipoCambio, @ContactoAfectar, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, @EsCargo, @ContactoImporte, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, @AplicaMov, NULL, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
END
END ELSE
BEGIN
SELECT @AplicaSaldo = 0.0, @AplicaSaldoOrdinarios = 0.0, @AplicaSaldoMoratorios = 0.0, @AutoAjusteD = 0.0, @IDAplica = NULL, @AplicaImporteTotal = 0.0,
@AplicaComisionTotal = 0.0, @AplicaComisionPendiente = 0.0,
@AplicaRetencionAlPago = 0, @AplicaRetencion = 0.0, @AplicaRetencion2 = 0.0, @AplicaRetencion3 = 0.0, @AplicaOrigenTipo = NULL, @AplicaOrigen = NULL, @AplicaOrigenID = NULL
IF @Modulo = 'CXC'   SELECT @IDAplica = ID, @AplicaEstatus = Estatus, @AplicaConcepto = Concepto, @AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaSaldoOrdinarios = ISNULL(InteresesOrdinarios, 0.0), @AplicaSaldoMoratorios = ISNULL(InteresesMoratorios, 0.0), @AplicaImporte = ISNULL(Importe, 0.0), @AplicaImporteTotal = ISNULL(Importe, 0.0) + ISNULL(Impuestos, 0.0), @AutoAjusteD = ISNULL(AutoAjuste, 0.0), @AplicaMoneda = Moneda, @AplicaTipoCambio = TipoCambio, @AplicaFechaEmision = FechaEmision, @AplicaVencimiento = Vencimiento, @Estatus = Estatus, @AplicaOrigenTipo = OrigenTipo, @AplicaOrigen = Origen, @AplicaOrigenID = OrigenID, @AplicaLineaCredito = LineaCredito, @AplicaComisionTotal = ISNULL(ComisionTotal, 0.0), @AplicaComisionPendiente = ISNULL(ComisionPendiente, 0.0), @AplicaAgente = NULLIF(RTRIM(Agente), '') FROM Cxc WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO') ELSE
IF @Modulo = 'CXP'   SELECT @IDAplica = ID, @AplicaEstatus = Estatus, @AplicaConcepto = Concepto, @AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaSaldoOrdinarios = ISNULL(InteresesOrdinarios, 0.0), @AplicaSaldoMoratorios = ISNULL(InteresesMoratorios, 0.0), @AplicaImporte = ISNULL(Importe, 0.0), @AplicaImporteTotal = ISNULL(Importe, 0.0) + ISNULL(Impuestos, 0.0), @AutoAjusteD = ISNULL(AutoAjuste, 0.0), @AplicaMoneda = Moneda, @AplicaTipoCambio = TipoCambio, @AplicaFechaEmision = FechaEmision, @AplicaVencimiento = Vencimiento, @Estatus = Estatus, @AplicaOrigenTipo = OrigenTipo, @AplicaOrigen = Origen, @AplicaOrigenID = OrigenID, @AplicaLineaCredito = LineaCredito, @AplicaRetencionAlPago = ISNULL(RetencionAlPago, 0), @AplicaRetencion = ISNULL(Retencion, 0.0), @AplicaRetencion2 = ISNULL(Retencion2, 0.0), @AplicaRetencion3 = ISNULL(Retencion3, 0.0) FROM Cxp WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO')
IF @Modulo = 'AGENT' SELECT @IDAplica = ID, @AplicaEstatus = Estatus, @AplicaConcepto = Concepto, @AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaImporte = ISNULL(Importe, 0.0), @AplicaImporteTotal = ISNULL(Importe, 0.0), @AutoAjusteD = ISNULL(AutoAjuste, 0.0), @AplicaMoneda = Moneda, @AplicaTipoCambio = TipoCambio, @AplicaFechaEmision = FechaEmision, @Estatus = Estatus FROM Agent WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus NOT IN ('SINAFECTAR', 'BORRADOR', 'CANCELADO')

--IGGR. Verifica que exita en la tabla de movimientos cancelar y de estar dentro de estos, las variables las asigne aun cuando el origen donde se aplica esta cancelado  17/11/2026
IF EXISTS(SELECT 1 FROM DICOMovCanceladosCx WHERE Modulo=@Modulo AND IDMov=@ID)
BEGIN
	IF @Modulo = 'CXP'   SELECT @IDAplica = ID, @AplicaEstatus = Estatus, @AplicaConcepto = Concepto, @AplicaSaldo = ISNULL(Saldo, 0.0), @AplicaSaldoOrdinarios = ISNULL(InteresesOrdinarios, 0.0), @AplicaSaldoMoratorios = ISNULL(InteresesMoratorios, 0.0), @AplicaImporte = ISNULL(Importe, 0.0), @AplicaImporteTotal = ISNULL(Importe, 0.0) + ISNULL(Impuestos, 0.0), @AutoAjusteD = ISNULL(AutoAjuste, 0.0), @AplicaMoneda = Moneda, @AplicaTipoCambio = TipoCambio, @AplicaFechaEmision = FechaEmision, @AplicaVencimiento = Vencimiento, @Estatus = Estatus, @AplicaOrigenTipo = OrigenTipo, @AplicaOrigen = Origen, @AplicaOrigenID = OrigenID, @AplicaLineaCredito = LineaCredito, @AplicaRetencionAlPago = ISNULL(RetencionAlPago, 0), @AplicaRetencion = ISNULL(Retencion, 0.0), @AplicaRetencion2 = ISNULL(Retencion2, 0.0), @AplicaRetencion3 = ISNULL(Retencion3, 0.0) FROM Cxp WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus IN ('CANCELADO')
END

IF @@ERROR <> 0 SELECT @Ok = 1
SELECT @AplicaImporteNeto = @AplicaImporteTotal - @AplicaRetencion - @AplicaRetencion2 - @AplicaRetencion3
SELECT @AplicaFactor = (@ImporteAplicar * @MovTipoCambio) / NULLIF(CONVERT(float, @AplicaImporteNeto * @AplicaTipoCambio), 0)
IF @MovMoneda <> @AplicaMoneda
SELECT @AplicaFactor = @AplicaFactor / @MovTipoCambio * @AplicaTipoCambio
IF @VerificarAplica = 1
BEGIN
EXEC spAplicaOk @Empresa, @Usuario, @Modulo, @IDAplica, @Ok OUTPUT, @OkRef OUTPUT, @AplicaSucursal OUTPUT
IF @MovTipo = 'CXC.AR'
BEGIN
IF @AplicaSucursal = @SucursalDestino SELECT @Ok = NULL, @OkRef = NULL ELSE SELECT @Ok = 60300
END
IF @IDMovAplica IS NOT NULL AND @Ok IS NULL
EXEC spAplicaOk @Empresa, @Usuario, @Modulo, @IDMovAplica, @Ok OUTPUT, @OkRef OUTPUT, @AplicaSucursal OUTPUT
END
IF @IDAplica IS NULL AND @EsReferencia = 0 SELECT @Ok = 30120
IF @Accion NOT IN ('CANCELAR', 'GENERAR')
BEGIN
IF @MovTipo IN ('CXC.AJA', 'CXP.AJA')
BEGIN
IF @Estatus NOT IN ('PENDIENTE', 'CONCLUIDO') SELECT @Ok = 30060
END ELSE
BEGIN
IF @Estatus <> 'PENDIENTE' SELECT @Ok = 30060
IF (ABS(@AplicaSaldo) - ABS(@ContactoImporte) <= -@AutoAjuste) AND @Ligado = 0 AND @MovTipo NOT IN ('CXC.IM','CXC.RM') SELECT @Ok = 30070
IF @CfgAC = 1
BEGIN
IF (@AplicaSaldoOrdinarios - @ContactoOrdinarios <= -@AutoAjuste) AND @Ligado = 0 AND (SELECT UPPER(CobroIntereses) FROM LC WHERE LineaCredito = @AplicaLineaCredito) = 'DEVENGADOS' SELECT @Ok = 30071
IF (@AplicaSaldoMoratorios - @ContactoMoratorios <= -@AutoAjuste) AND @Ligado = 0 SELECT @Ok = 30072
END
END
END
IF @Ok IS NULL
BEGIN
IF @VerificarAplica = 0 AND @EsReferencia = 0
BEGIN
IF @MovTipo IN ('CXC.IM', 'CXC.RM')
BEGIN
IF @MovTipo = 'CXC.IM' SELECT @NuevoVencimiento = @FechaAfectacion ELSE
IF @MovTipo = 'CXC.RM' SELECT @NuevoVencimiento = @AplicaFecha
IF @Accion = 'CANCELAR'
SELECT @NuevoVencimiento = @AplicaFechaAnterior
ELSE
UPDATE CxcD SET FechaAnterior = @AplicaVencimiento WHERE CURRENT OF crCxDetalle
UPDATE Cxc SET Condicion = '(Fecha)', Vencimiento = @NuevoVencimiento WHERE ID = @IDAplica
END ELSE
BEGIN
IF @Accion <> 'CANCELAR' SELECT @EsCargo = 0, @ImporteDetalle = - @ContactoImporte ELSE SELECT @EsCargo = 1, @ImporteDetalle = @ContactoImporte
IF @MovTipo IN ('CXC.ACA', 'CXP.ACA') OR ((@AplicaMovTipo IN ('CXC.DA','CXC.NC','CXC.NCD','CXC.NCF','CXC.DV','CXC.NCP','CXC.DC', 'CXP.A','CXP.NC','CXP.NCD','CXP.NCP','CXP.NCF','CXP.DC')) OR (@Modulo = 'AGENT' AND @ImporteAplicar < 0.0))
IF @EsCargo = 0 SELECT @EsCargo = 1 ELSE SELECT @EsCargo = 0
IF @MovTipo IN ('CXC.ACA', 'CXP.ACA') OR ((@AplicaMovTipo IN ('CXC.A', 'CXC.AR', 'CXC.DA','CXC.NC', 'CXC.NCD','CXC.NCF','CXC.DV','CXC.NCP', 'CXP.A','CXP.DA','CXP.NC','CXP.NCD','CXP.NCF','CXP.NCP') AND @MovTipo NOT IN ('CXC.DA', 'CXC.DC', 'CXP.DA', 'CXP.DC')) OR (@Modulo = 'AGENT' AND @ImporteAplicar < 0.0))
SELECT @ImporteDetalle = -@ImporteDetalle
IF @Modulo IN ('CXC', 'CXP') AND (@AplicaOrigenTipo IN (NULL, 'VTAS', 'COMS', 'CXC', 'CXP') OR (@PPTO = 1 AND @AplicaOrigenTipo = 'GAS'))
BEGIN
SELECT @IDOrigen = NULL
IF @AplicaOrigenTipo = 'VTAS' SELECT @IDOrigen = ID FROM Venta  WHERE Mov = @AplicaOrigen AND MovID = @AplicaOrigenID AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @AplicaOrigenTipo = 'COMS' SELECT @IDOrigen = ID FROM Compra WHERE Mov = @AplicaOrigen AND MovID = @AplicaOrigenID AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @AplicaOrigenTipo = 'GAS'  SELECT @IDOrigen = ID FROM Gasto  WHERE Mov = @AplicaOrigen AND MovID = @AplicaOrigenID AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @AplicaOrigenTipo = 'CXC' OR (@AplicaOrigenTipo IS NULL AND @Modulo = 'CXC') SELECT @IDOrigen = ID FROM Cxc    WHERE Mov = @AplicaMov    AND MovID = @AplicaMovID    AND Estatus IN ('PENDIENTE', 'CONCLUIDO') ELSE
IF @AplicaOrigenTipo = 'CXP' OR (@AplicaOrigenTipo IS NULL AND @Modulo = 'CXP') SELECT @IDOrigen = ID FROM Cxp    WHERE Mov = @AplicaMov    AND MovID = @AplicaMovID    AND Estatus IN ('PENDIENTE', 'CONCLUIDO')
IF @IDOrigen IS NOT NULL
BEGIN
INSERT #CxAplicaMovImpuesto
(Renglon,  RenglonSub,  LoteFijo, Impuesto1, Impuesto2, Impuesto3, Importe1,               Importe2,               Importe3,               SubTotal)
SELECT @Renglon, @RenglonSub, LoteFijo, Impuesto1, Impuesto2, Impuesto3, Importe1*@AplicaFactor, Importe2*@AplicaFactor, Importe3*@AplicaFactor, SubTotal*@AplicaFactor
FROM MovImpuesto
WHERE Modulo = ISNULL(@AplicaOrigenTipo, @Modulo)
AND ModuloID = @IDOrigen
IF @PPTO = 1
INSERT #CxAplicaMovPresupuesto
(Renglon,  RenglonSub,  CuentaPresupuesto, Importe)
SELECT @Renglon, @RenglonSub, CuentaPresupuesto, Importe*@AplicaFactor
FROM MovPresupuesto
WHERE Modulo = ISNULL(@AplicaOrigenTipo, @Modulo)
AND ModuloID = @IDOrigen
END
END
IF @Ligado = 0 AND @EsReferencia = 0
BEGIN
IF @Accion = 'CANCELAR'
SELECT @AplicaSaldoOrdinariosN = @AplicaSaldoOrdinarios + @OrdinariosAplicar,
@AplicaSaldoMoratoriosN = @AplicaSaldoMoratorios + @MoratoriosAplicar
ELSE
SELECT @AplicaSaldoOrdinariosN = @AplicaSaldoOrdinarios - @OrdinariosAplicar,
@AplicaSaldoMoratoriosN = @AplicaSaldoMoratorios - @MoratoriosAplicar
IF @ImporteAplicar < 0.0 SELECT @ImporteAplicarFactor = -1 ELSE SELECT @ImporteAplicarFactor = 1
IF @Accion <> 'CANCELAR' AND ABS(@AplicaSaldo + @ImporteDetalle) <= (@AutoAjuste/@ContactoFactor)
BEGIN
SELECT @ImporteAplicar = @AplicaSaldo * @ContactoFactor
SELECT @ContactoImporte    = @ImporteAplicar / @ContactoFactor
SELECT @AutoAjusteD = NULLIF(@AplicaSaldo + @ImporteDetalle, 0.0)
SELECT @AplicaSaldoN = NULL, @AplicaEstatusNuevo = 'CONCLUIDO'
SELECT @ImporteAplicar = @ImporteAplicar * @ImporteAplicarFactor,
@ContactoImporte = @ContactoImporte * @ImporteAplicarFactor
IF @MovTipo IN ('CXC.DP', 'CXP.DP') SELECT @FechaConclusion = @Vencimiento ELSE SELECT @FechaConclusion = @FechaEmision
EXEC spValidarTareas @Empresa, @Modulo, @IDAplica, @AplicaEstatusNuevo, @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC'   UPDATE Cxc   SET Saldo = @AplicaSaldoN, InteresesOrdinarios = @AplicaSaldoOrdinariosN, InteresesMoratorios = @AplicaSaldoMoratoriosN, AutoAjuste = @AutoAjusteD, Estatus = @AplicaEstatusNuevo, FechaConclusion = @FechaConclusion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'CXP'   UPDATE Cxp   SET Saldo = @AplicaSaldoN, InteresesOrdinarios = @AplicaSaldoOrdinariosN, InteresesMoratorios = @AplicaSaldoMoratoriosN, AutoAjuste = @AutoAjusteD, Estatus = @AplicaEstatusNuevo, FechaConclusion = @FechaConclusion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'AGENT' UPDATE Agent SET Saldo = @AplicaSaldoN, AutoAjuste = @AutoAjusteD, Estatus = @AplicaEstatusNuevo, FechaConclusion = @FechaConclusion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica
IF @AplicaPosfechado = 1 AND ISNULL(@AplicaSaldoN, 0) <> 0 AND @Accion <> 'CANCELAR' SELECT @Ok = 30395
END ELSE
BEGIN
SELECT @AplicaSaldoN = NULLIF(@AplicaSaldo + @AutoAjusteD + @ImporteDetalle, 0.0)
IF @AplicaSaldoN IS NULL OR @AplicaSaldoOrdinariosN IS NULL OR @AplicaSaldoMoratoriosN IS NULL SELECT @AplicaEstatusNuevo = 'CONCLUIDO' ELSE SELECT @AplicaEstatusNuevo = 'PENDIENTE'
EXEC spValidarTareas @Empresa, @Modulo, @IDAplica, @AplicaEstatusNuevo, @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC'   UPDATE Cxc   SET Saldo = @AplicaSaldoN, InteresesOrdinarios = @AplicaSaldoOrdinariosN, InteresesMoratorios = @AplicaSaldoMoratoriosN, AutoAjuste = NULL, Estatus = @AplicaEstatusNuevo, FechaConclusion = NULL, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'CXP'   UPDATE Cxp   SET Saldo = @AplicaSaldoN, InteresesOrdinarios = @AplicaSaldoOrdinariosN, InteresesMoratorios = @AplicaSaldoMoratoriosN, AutoAjuste = NULL, Estatus = @AplicaEstatusNuevo, FechaConclusion = NULL, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'AGENT' UPDATE Agent SET Saldo = @AplicaSaldoN, AutoAjuste = NULL, Estatus = @AplicaEstatusNuevo, FechaConclusion = NULL, UltimoCambio = @FechaEmision WHERE ID = @IDAplica
SELECT @ContactoImporte = @ContactoImporte + @AutoAjusteD
IF @AplicaPosfechado = 1 AND ISNULL(@AplicaSaldoN, 0) <> 0 AND @Accion <> 'CANCELAR' SELECT @Ok = 30395
END
SELECT @AplicaSaldoFactor = ISNULL(((ISNULL(@AplicaSaldo, 0)-ISNULL(@AplicaSaldoN, 0)) / NULLIF(@AplicaImporteNeto, 0)), 0)
/*IF @Peru = 1
BEGIN
IF @CfgPeruRetenciones = 1 AND @AplicaRetencionAlPago = 1
IF ISNULL(@Importe, 0.0) + ISNULL(@Impuestos, 0.0) <= @CfgPeruRetencionesTopeExcento
SELECT @AplicaRetencionAlPago = 0
END*/
IF (@AplicaRetencionAlPago = 1 OR @CfgRetencionAlPago = 1) AND @Modulo = 'CXP' AND @MovTipo NOT IN ('CXP.AJM', 'CXP.AJA', 'CXP.AJR', 'CXP.AJE')
BEGIN
EXEC spGastoConcepto @CfgRetencionConcepto,  @AplicaConcepto, @RetencionConcepto OUTPUT
EXEC spGastoConcepto @CfgRetencion2Concepto, @AplicaConcepto, @Retencion2Concepto OUTPUT
EXEC spGastoConcepto @CfgRetencion3Concepto, @AplicaConcepto, @Retencion3Concepto OUTPUT
SELECT @AplicaRetencion  = ROUND(@AplicaRetencion  * @AplicaSaldoFactor, @RedondeoMonetarios),
@AplicaRetencion2 = ROUND(@AplicaRetencion2 * @AplicaSaldoFactor, @RedondeoMonetarios),
@AplicaRetencion3 = ROUND(@AplicaRetencion3 * @AplicaSaldoFactor, @RedondeoMonetarios)
IF @AplicaRetencion <> 0.0
BEGIN
IF @CfgRetencionAcreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @RetencionConcepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencionAcreedor, NULL, NULL, NULL, NULL, NULL,
@AplicaRetencion, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
IF @AplicaRetencion2 <> 0.0
BEGIN
IF @CfgRetencion2Acreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @Retencion2Concepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencion2Acreedor, NULL, NULL, NULL, NULL, NULL,
@AplicaRetencion2, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
IF @AplicaRetencion3 <> 0.0
BEGIN
IF @CfgRetencion3Acreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @Retencion3Concepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencion3Acreedor, NULL, NULL, NULL, NULL, NULL,
@AplicaRetencion3, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
END
IF @Ok IS NULL OR @Ok BETWEEN 80030 AND 81000
EXEC spMovFinal @Empresa, @Sucursal, @Modulo, @IDAplica, @AplicaEstatus, @AplicaEstatusNuevo, @Usuario, @FechaEmision, @FechaRegistro, @AplicaMov, @AplicaMovID, @AplicaMovTipo, @IDGenerar, @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC' AND @AplicaMovTipo IN ('CXC.F', 'CXC.CA', 'CXC.CAD', 'CXC.NC', 'CXC.NCD') AND @CfgVentaComisionesCobradas = 1 AND (ISNULL(@AplicaSaldo, 0.0) > 0.0 OR @Accion = 'CANCELAR') AND @Ok IS NULL
BEGIN
/*SELECT @AfectarComision = 0
IF @MovTipo <> 'CXC.NC' AND @MovAplicaMovTipo <> 'CXC.NC'
SELECT @AfectarComision = 1
IF @AfectarComision = 1
IF @MovTipo = 'CXC.NCD' OR @MovAplicaMovTipo = 'CXC.NCD'
SELECT @AfectarComision = 0
IF @AfectarComision = 1
BEGIN*/
SELECT @ImporteComision = 0.0
IF @Accion = 'CANCELAR'
SELECT @ImporteComision = ISNULL(Comision, 0.0) FROM CxcD WHERE ID = @ID AND Renglon = @Renglon AND RenglonSub = @RenglonSub
ELSE
BEGIN
SELECT @AplicaComisionPendienteN = (ISNULL(@AplicaSaldoN, 0.0) * @AplicaComisionPendiente) / @AplicaSaldo
SELECT @ImporteComision = @AplicaComisionPendiente - @AplicaComisionPendienteN
EXEC xpComisionCobro @ID, @Accion, @Empresa, @Usuario, @Modulo, @Mov, @MovID, @MovTipo,
@MovMoneda, @MovTipoCambio, @FechaEmision, @FechaRegistro, @FechaAfectacion, @AplicaAgente, @Conexion, @SincroFinal, @Sucursal,
@IDAplica, @AplicaMov, @AplicaMovID, @AplicaMovTipo, @AplicaFechaEmision, @AplicaVencimiento,
@AplicaImporteTotal, @AplicaSaldo, @AplicaComisionTotal, @AplicaComisionPendiente, @ImporteAplicar,
@ImporteComision OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
END
IF ISNULL(@ImporteComision, 0.0) <> 0.0 AND @Ok IS NULL
BEGIN
IF @Accion = 'CANCELAR'
SELECT @AplicaComisionPendienteN = @AplicaComisionPendiente + @ImporteComision
ELSE BEGIN
UPDATE CxcD SET Comision = @ImporteComision WHERE CURRENT OF crCxDetalle
SELECT @AplicaComisionPendienteN = @AplicaComisionPendiente - @ImporteComision
IF @AplicaComisionPendienteN <= 0.0 SELECT @AplicaComisionPendiente = NULL
END
UPDATE Cxc SET ComisionPendiente = NULLIF(@AplicaComisionPendienteN, 0.0) WHERE ID = @IDAplica
IF @CfgComisionBase = 'VENTA' AND (@MovTipo NOT IN ('CXC.ANC', 'CXC.NC', 'CXC.NCD') OR @CfgComisionCreditos = 1 OR @MovAplicaMovTipo IN ('CXC.A', 'CXC.AR'))
BEGIN
IF @Accion = 'CANCELAR'
UPDATE Cxc SET ComisionGenerada = ISNULL(ComisionGenerada, 0.0) - @ImporteComision WHERE ID = @IDAplica
ELSE
UPDATE Cxc SET ComisionGenerada = ISNULL(ComisionGenerada, 0.0) + @ImporteComision WHERE ID = @IDAplica
EXEC spCxGenerarComision @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, @Empresa, @Modulo, @IDAplica, @AplicaMov, @AplicaMovID, @AplicaMovTipo, @AplicaMoneda, @AplicaTipoCambio,
@FechaAfectacion, @Proyecto, @Usuario,
@FechaRegistro, @Ejercicio, @Periodo,
@ContactoAfectar, @AplicaAgente,
@AplicaImporte, @ImporteComision,
@CxModulo, @CxMov, @CxMovID, @RedondeoMonetarios, @Ok OUTPUT, @OkRef  OUTPUT
END
END
/*END ELSE
BEGIN
IF @MovTipo IN ('CXC.NC', 'CXC.NCD') OR @MovAplicaMovTipo IN ('CXC.NC', 'CXC.NCD')
BEGIN
SELECT @ImporteComision = 0.0
IF @Accion = 'CANCELAR'
BEGIN
SELECT @ImporteComision = ISNULL(Comision, 0.0) FROM CxcD WHERE ID = @ID
SELECT @AplicaComisionPendienteN = @AplicaComisionPendiente + @ImporteComision
END ELSE
BEGIN
SELECT @AplicaComisionPendienteN = (ISNULL(@AplicaSaldoN, 0.0) * @AplicaComisionPendiente) / @AplicaSaldo
SELECT @ImporteComision = @AplicaComisionPendiente - @AplicaComisionPendienteN
UPDATE CxcD SET Comision = @ImporteComision WHERE CURRENT OF crCxDetalle
SELECT @AplicaComisionPendienteN = @AplicaComisionPendiente - @ImporteComision
IF @AplicaComisionPendienteN <= 0.0 SELECT @AplicaComisionPendiente = NULL
END
UPDATE Cxc SET ComisionPendiente = NULLIF(@AplicaComisionPendienteN, 0.0) WHERE ID = @IDAplica
END
END*/
END
END ELSE
BEGIN
IF @Accion = 'CANCELAR' AND @LigadoDR = 0
BEGIN
IF ROUND(@AplicaSaldo, 2) = ROUND(@AplicaImporteTotal, 2)
BEGIN
EXEC spValidarTareas @Empresa, @Modulo, @IDAplica, 'CANCELADO', @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC'   UPDATE Cxc   SET Saldo = NULL, Estatus = 'CANCELADO', FechaCancelacion = @FechaAfectacion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'CXP'   UPDATE Cxp   SET Saldo = NULL, Estatus = 'CANCELADO', FechaCancelacion = @FechaAfectacion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica ELSE
IF @Modulo = 'AGENT' UPDATE Agent SET Saldo = NULL, Estatus = 'CANCELADO', FechaCancelacion = @FechaAfectacion, UltimoCambio = @FechaEmision WHERE ID = @IDAplica
END ELSE SELECT @Ok = 60060, @OkRef = RTRIM(@AplicaMov)+' '+LTRIM(Convert(char, @AplicaMovID))
END
END
IF (@Ligado = 0 OR @Accion = 'CANCELAR') AND (@LigadoDR = 0 OR @AplicaMovTipo IN ('CXC.CA', 'CXC.CAD', 'CXP.CA', 'CXP.CAD')) AND @EsReferencia = 0
BEGIN
IF @Accion <> 'CANCELAR' SELECT @EsCargo = 0 ELSE SELECT @EsCargo = 1
IF @MovTipo IN ('CXC.DC', 'CXC.DA', 'CXC.ACA', 'CXP.ACA', 'CXP.DC', 'CXP.DA', 'AGENT.CO') SELECT @EsCargo = ~@EsCargo
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @Modulo, @ContactoMoneda, @ContactoTipoCambio, @ContactoAfectar, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, @EsCargo, @ContactoImporte, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, @AplicaMov, @AplicaMovID, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
END
END
EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @IDAplica, @AplicaMov, @AplicaMovID, @Modulo, @ID, @Mov, @MovID, @Ok OUTPUT
END
END
IF @Accion <> 'CANCELAR' AND @EsReferencia = 0
BEGIN
IF (@VerificarAplica = 1) AND @AplicaMovTipo IN ('CXC.A', 'CXC.AR', 'CXC.DA', 'CXC.NC', 'CXC.NCD','CXC.NCF','CXC.DV','CXC.NCP', 'CXP.A','CXP.DA','CXP.NC','CXP.NCD','CXP.NCF','CXP.NCP') AND @MovTipo NOT IN ('CXC.DA', 'CXC.DC', 'CXP.DA', 'CXP.DC', 'CXC.RE', 'CXP.RE')
BEGIN
IF @ImporteAplicar > 0.0 SELECT @Ok = 30100
END ELSE
BEGIN
IF @ImporteAplicar < 0.0 AND @Ligado = 0 AND @AplicaMovTipo NOT IN ('CXC.A','CXC.AR','CXC.DA','CXC.NC', 'CXC.NCD','CXC.NCF','CXC.DV','CXC.NCP', 'CXP.A','CXP.DA','CXP.NC','CXP.NCD','CXP.NCF','CXP.NCP', 'CXC.RE', 'CXP.RE') AND @MovTipo NOT IN ('AGENT.P', 'AGENT.CO', 'CXC.AJA', 'CXP.AJA') SELECT @Ok = 30100
END
END
IF @Ok IS NOT NULL AND @OkRef IS NULL
SELECT @OkRef = RTRIM(@AplicaMov)+' '+LTRIM(Convert(char, @AplicaMovID))
END
SELECT @ImporteAplicado = @ImporteAplicado + (@ImporteAplicar + @OrdinariosNetos + @MoratoriosNetos + @OtrosCargos) * (1+(@ImpuestoAdicional/100.0))
IF @DescuentoRecargos > 0.0 SELECT @ImporteAplicado = @ImporteAplicado + @DescuentoRecargos
SELECT @SumaImporteNeto = @SumaImporteNeto + @ImporteNeto
END
IF @Accion = 'CANCELAR' AND @LigadoDR = 1
BEGIN
IF @Modulo = 'CXC' SELECT @DRID = ID FROM Cxc WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO') ELSE
IF @Modulo = 'CXP' SELECT @DRID = ID FROM Cxp WHERE Empresa = @Empresa AND Mov = @AplicaMov AND MovID = @AplicaMovID AND Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'BORRADOR', 'CANCELADO')
EXEC spCx @DRID, @Modulo, @Accion, 'TODO', @FechaEmision, NULL, @Usuario, 1, 0, @DRMov OUTPUT, @DRMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
END
FETCH NEXT FROM crCxDetalle INTO @Renglon, @RenglonSub, @AplicaMov, @AplicaMovID, @ImporteAplicar, @OrdinariosAplicar, @OrdinariosNetos, @MoratoriosAplicar, @MoratoriosNetos, @ImpuestoAdicional, @OtrosCargos, @AplicaFecha, @AplicaFechaAnterior, @DescuentoRecargos, @Ligado, @LigadoDR, @EsReferencia
IF @@ERROR <> 0 SELECT @Ok = 1
END
CLOSE crCxDetalle
DEALLOCATE crCxDetalle
END
IF @VerificarAplica = 0 AND @Peru = 1 AND @MovTipo IN ('CXP.P', 'CXP.ANC', 'CXP.NET') AND (ISNULL(@Retencion, 0.0) + ISNULL(@Retencion2, 0.0) + ISNULL(@Retencion3, 0.0)) <> 0.0 AND @Ok IS NULL
BEGIN
EXEC spGastoConcepto @CfgRetencionConcepto,  @Concepto, @RetencionConcepto OUTPUT
EXEC spGastoConcepto @CfgRetencion2Concepto, @Concepto, @Retencion2Concepto OUTPUT
EXEC spGastoConcepto @CfgRetencion3Concepto, @Concepto, @Retencion3Concepto OUTPUT
IF ISNULL(@Retencion, 0.0) <> 0.0
BEGIN
IF @CfgRetencionAcreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @RetencionConcepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencionAcreedor, NULL, NULL, NULL, NULL, NULL,
@Retencion, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
IF ISNULL(@Retencion2, 0.0) <> 0.0
BEGIN
IF @CfgRetencion2Acreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @Retencion2Concepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencion2Acreedor, NULL, NULL, NULL, NULL, NULL,
@Retencion2, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
IF ISNULL(@Retencion3, 0.0) <> 0.0
BEGIN
IF @CfgRetencion3Acreedor IS NULL
SELECT @Ok = 70100
ELSE
EXEC spGenerarCx @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, NULL, @Empresa, @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio,
@FechaEmision, @Retencion3Concepto, @Proyecto, @Usuario, NULL, NULL, NULL, NULL,
@FechaRegistro, @Ejercicio, @Periodo,
NULL, NULL, @CfgRetencion3Acreedor, NULL, NULL, NULL, NULL, NULL,
@Retencion3, NULL, NULL, NULL,
NULL, NULL, NULL, NULL, NULL, @CfgRetencionMov,
@CxModulo OUTPUT, @CxMov OUTPUT, @CxMovID OUTPUT,
@Ok OUTPUT, @OkRef OUTPUT, @INSTRUCCIONES_ESP = 'RETENCION'
END
END
IF @Modulo IN ('CXC', 'CXP') AND @Accion <> 'CANCELAR' AND @Ok IS NULL
BEGIN
IF @Modulo = 'CXC' SELECT @Renglon = ISNULL(MAX(Renglon), 0.0) + 2048 FROM CxcD WHERE ID = @ID ELSE
IF @Modulo = 'CXP' SELECT @Renglon = ISNULL(MAX(Renglon), 0.0) + 2048 FROM CxpD WHERE ID = @ID
/*    IF @MovTipo IN ('CXC.C', 'CXC.D', 'CXC.DM', 'CXP.P', 'CXP.D', 'CXP.DM', 'CXP.PAG') AND ABS(@ImporteTotal - @SumaImporteNeto) > @AutoAjuste AND @CfgAplicaDif = 0
SELECT @Ok = 30230, @OkRef = 'Diferencia: '+LTRIM(CONVERT(char, @ImporteTotal - @SumaImporteNeto))*/
IF @MovTipo IN ('CXC.IM', 'CXC.RM', 'CXC.DA', 'CXC.DC', 'CXP.DA', 'CXP.DC')
BEGIN
IF dbo.fnImporteSimilar(@ImporteAplicado, @ImporteTotal) = 0
SELECT @Ok = 30230
END ELSE
BEGIN
SELECT @Saldo = ISNULL(@ImporteTotal - @ImporteAplicado, 0.0)
IF @MovTipo IN ('CXC.AJA', 'CXP.AJA') AND @Saldo <> 0.0
SELECT @Ok = 35340, @OkRef = CONVERT(varchar, @Saldo)
IF @Peru = 1 AND @MovTipo IN ('CXP.P', 'CXP.ANC', 'CXP.NET')
SELECT @Saldo = @Saldo + ISNULL(@Retencion, 0.0) + ISNULL(@Retencion2, 0.0) + ISNULL(@Retencion3, 0.0)
IF @Saldo <> 0.0 OR @TieneDescuentoRecargos = 1 AND @Ok IS NULL
BEGIN
IF @VerificarAplica = 0
BEGIN
SELECT @ContactoImporte = @Saldo / @ContactoFactor
IF @TieneDescuentoRecargos = 1
BEGIN
SELECT @MovDescuento =
CASE @Modulo
WHEN 'CXC' THEN CxcNCreditoProntoPago
WHEN 'CXP' THEN CxpProntoPago
END,
@MovRecargos =
CASE @Modulo
WHEN 'CXC' THEN CxcNCargoRecargos
WHEN 'CXP' THEN CxpRecargos
END
FROM EmpresaCfgMov
WHERE Empresa = @Empresa
SELECT @ConceptoDescuento =
CASE @Modulo
WHEN 'CXC' THEN CxcProntoPagoConcepto
WHEN 'CXP' THEN CxpProntoPagoConcepto
END,
@ConceptoRecargos =
CASE @Modulo
WHEN 'CXC' THEN CxcRecargosConcepto
WHEN 'CXP' THEN CxpRecargosConcepto
END
FROM EmpresaCfg
WHERE Empresa = @Empresa
SELECT @IVA = DefImpuesto
FROM EmpresaGral
WHERE Empresa = @Empresa
SELECT @DREsCredito = 1, @DRMov = @MovDescuento, @DRConcepto = @ConceptoDescuento,
@DRID = NULL, @DRRenglon = 0.0, @DRImporte = 0.0, @DRImpuestos = 0.0, @DRImporteTotal = 0.0
IF @Modulo = 'CXC' DECLARE crDescuentoRecargos CURSOR LOCAL FOR SELECT Aplica, AplicaID, ISNULL(-DescuentoRecargos, 0.0)/@ContactoFactor FROM CxcD WHERE ID = @ID AND ISNULL(DescuentoRecargos, 0.0) < 0.0 ELSE
IF @Modulo = 'CXP' DECLARE crDescuentoRecargos CURSOR LOCAL FOR SELECT Aplica, AplicaID, ISNULL(-DescuentoRecargos, 0.0)/@ContactoFactor FROM CxpD WHERE ID = @ID AND ISNULL(DescuentoRecargos, 0.0) < 0.0
OPEN crDescuentoRecargos
FETCH NEXT FROM crDescuentoRecargos INTO @DRAplica, @DRAplicaID, @DescuentoRecargos
WHILE @@FETCH_STATUS <> -1 AND @Ok IS NULL
BEGIN
IF @@FETCH_STATUS <> -2
BEGIN
IF @DRID IS NULL
BEGIN
IF @Modulo = 'CXC'
INSERT Cxc (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Cliente, ClienteEnviarA, ClienteMoneda, ClienteTipoCambio, AplicaManual, OrigenTipo, Origen, OrigenID)
VALUES (@Sucursal, @Empresa, @DRMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR', @DRConcepto,
@Contacto, @ContactoEnviarA, @ContactoMoneda, @ContactoTipoCambio, @DREsCredito, 'PP/RECARGO', @Mov, @MovID)
IF @Modulo = 'CXP'
INSERT Cxp (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Proveedor, ProveedorMoneda, ProveedorTipoCambio, AplicaManual, OrigenTipo, Origen, OrigenID)
VALUES (@Sucursal, @Empresa, @DRMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR', @DRConcepto,
@Contacto, @ContactoMoneda, @ContactoTipoCambio, @DREsCredito, 'PP/RECARGO', @Mov, @MovID)
SELECT @DRID = @@IDENTITY
END
SELECT @DRRenglon = @DRRenglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @DRID, @DRRenglon, 0, @DRAplica, @DRAplicaID, @DescuentoRecargos)
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @DRID, @DRRenglon, 0, @DRAplica, @DRAplicaID, @DescuentoRecargos)
SELECT @DRImporteTotal = @DRImporteTotal + @DescuentoRecargos
END
FETCH NEXT FROM crDescuentoRecargos INTO @DRAplica, @DRAplicaID, @DescuentoRecargos
END
CLOSE crDescuentoRecargos
DEALLOCATE crDescuentoRecargos
IF @DRID IS NOT NULL
BEGIN
SELECT @DRImpuestos = @DRImpuestos + ((@DRImporteTotal/(1+(@IVA/100.0)))*(@IVA/100.0))
SELECT @DRImporte = @DRImporteTotal - @DRImpuestos
IF @Modulo = 'CXC' UPDATE Cxc SET Importe = @DRImporte, Impuestos = @DRImpuestos WHERE ID = @DRID ELSE
IF @Modulo = 'CXP' UPDATE Cxp SET Importe = @DRImporte, Impuestos = @DRImpuestos WHERE ID = @DRID
EXEC spMovCopiarAnexos @Sucursal, @Modulo, @ID, @Modulo, @DRID
EXEC spCx @DRID, @Modulo, 'AFECTAR', 'TODO', @FechaEmision, NULL, @Usuario, 1, 0, @DRMov OUTPUT, @DRMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
SELECT @Renglon = @Renglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado, LigadoDR) VALUES (@Sucursal, @ID, @Renglon, 0, @DRMov, @DRMovID, -@DRImporteTotal*@ContactoFactor, @DREsCredito, 1)
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado, LigadoDR) VALUES (@Sucursal, @ID, @Renglon, 0, @DRMov, @DRMovID, -@DRImporteTotal*@ContactoFactor, @DREsCredito, 1)
EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @DRID, @DRMov, @DRMovID, @Modulo, @ID, @Mov, @MovID, @Ok OUTPUT
END
SELECT @DREsCredito = 0, @DRMov = @MovRecargos, @DRConcepto = @ConceptoRecargos,
@DRID = NULL, @DRRenglon = 0.0, @DRImporte = 0.0, @DRImpuestos = 0.0, @DRImporteTotal = 0.0
IF @Modulo = 'CXC' DECLARE crDescuentoRecargos CURSOR LOCAL FOR SELECT Aplica, AplicaID, ISNULL(DescuentoRecargos, 0.0)/@ContactoFactor FROM CxcD WHERE ID = @ID AND ISNULL(DescuentoRecargos, 0.0) > 0.0 ELSE
IF @Modulo = 'CXP' DECLARE crDescuentoRecargos CURSOR LOCAL FOR SELECT Aplica, AplicaID, ISNULL(DescuentoRecargos, 0.0)/@ContactoFactor FROM CxpD WHERE ID = @ID AND ISNULL(DescuentoRecargos, 0.0) > 0.0
OPEN crDescuentoRecargos
FETCH NEXT FROM crDescuentoRecargos INTO @DRAplica, @DRAplicaID, @DescuentoRecargos
WHILE @@FETCH_STATUS <> -1 AND @Ok IS NULL
BEGIN
IF @@FETCH_STATUS <> -2
BEGIN
IF @DRID IS NULL
BEGIN
IF @Modulo = 'CXC'
INSERT Cxc (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Cliente, ClienteEnviarA, ClienteMoneda, ClienteTipoCambio, AplicaManual, OrigenTipo, Origen, OrigenID)
VALUES (@Sucursal, @Empresa, @DRMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR', @DRConcepto,
@Contacto, @ContactoEnviarA, @ContactoMoneda, @ContactoTipoCambio, @DREsCredito, 'PP/RECARGO', @Mov, @MovID)
IF @Modulo = 'CXP'
INSERT Cxp (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Proveedor, ProveedorMoneda, ProveedorTipoCambio, AplicaManual, OrigenTipo, Origen, OrigenID)
VALUES (@Sucursal, @Empresa, @DRMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR', @DRConcepto,
@Contacto, @ContactoMoneda, @ContactoTipoCambio, @DREsCredito, 'PP/RECARGO', @Mov, @MovID)
SELECT @DRID = @@IDENTITY
END
SELECT @DRRenglon = @DRRenglon + 2048.0
SELECT @DRImporteTotal = @DRImporteTotal + @DescuentoRecargos
SELECT @DRImpuestos = @DRImpuestos + ((@DRImporteTotal/(1+(@IVA/100.0)))*(@IVA/100.0))
END
FETCH NEXT FROM crDescuentoRecargos INTO @DRAplica, @DRAplicaID, @DescuentoRecargos
END
CLOSE crDescuentoRecargos
DEALLOCATE crDescuentoRecargos
IF @DRID IS NOT NULL
BEGIN
SELECT @DRImporte = @DRImporteTotal - @DRImpuestos
IF @Modulo = 'CXC' UPDATE Cxc SET Importe = @DRImporte, Impuestos = @DRImpuestos WHERE ID = @DRID ELSE
IF @Modulo = 'CXP' UPDATE Cxp SET Importe = @DRImporte, Impuestos = @DRImpuestos WHERE ID = @DRID
EXEC spMovCopiarAnexos @Sucursal, @Modulo, @ID, @Modulo, @DRID
EXEC spCx @DRID, @Modulo, 'AFECTAR', 'TODO', @FechaEmision, NULL, @Usuario, 1, 0, @DRMov OUTPUT, @DRMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
EXEC spValidarTareas @Empresa, @Modulo, @DRID, 'CONCLUIDO', @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC' UPDATE Cxc SET Estatus = 'CONCLUIDO', FechaConclusion = @FechaEmision, Saldo = NULL, UltimoCambio = @FechaEmision WHERE ID = @DRID ELSE
IF @Modulo = 'CXP' UPDATE Cxp SET Estatus = 'CONCLUIDO', FechaConclusion = @FechaEmision, Saldo = NULL, UltimoCambio = @FechaEmision WHERE ID = @DRID
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @Modulo, @ContactoMoneda, @ContactoTipoCambio, @Contacto, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, @EsCargo, @DRImporteTotal, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, @DRMov, @DRMovID, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
SELECT @Renglon = @Renglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado, LigadoDR) VALUES (@Sucursal, @ID, @Renglon, 0, @DRMov, @DRMovID, @DRImporteTotal*@ContactoFactor, @DREsCredito, 1)
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado, LigadoDR) VALUES (@Sucursal, @ID, @Renglon, 0, @DRMov, @DRMovID, @DRImporteTotal*@ContactoFactor, @DREsCredito, 1)
EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @DRID, @DRMov, @DRMovID, @Modulo, @ID, @Mov, @MovID, @Ok OUTPUT
END
END
IF /*@CfgAplicaDif = 1 AND */ABS(@Saldo) > @AutoAjusteMov AND @Ok IS NULL
BEGIN
IF @Saldo < 0.0 SELECT @AplicaDifEnRojo = 1 ELSE SELECT @AplicaDifEnRojo = 0
IF @Modulo = 'CXC' DECLARE crAplicaDif CURSOR LOCAL FOR SELECT NULLIF(RTRIM(Mov), ''), Concepto, ISNULL(Importe, 0.0), ISNULL(Impuestos, 0.0), Referencia, ClienteEnviarA     FROM CxcAplicaDif WHERE ID = @ID ELSE
IF @Modulo = 'CXP' DECLARE crAplicaDif CURSOR LOCAL FOR SELECT NULLIF(RTRIM(Mov), ''), Concepto, ISNULL(Importe, 0.0), ISNULL(Impuestos, 0.0), Referencia, CONVERT(int, NULL) FROM CxpAplicaDif WHERE ID = @ID
OPEN crAplicaDif
FETCH NEXT FROM crAplicaDif INTO @AplicaDifMov, @AplicaDifConcepto, @AplicaDifImporte, @AplicaDifImpuestos, @AplicaDifReferencia, @AplicaDifEnviarA
WHILE @@FETCH_STATUS <> -1 AND @Ok IS NULL
BEGIN
IF @@FETCH_STATUS <> -2
BEGIN
SELECT @AplicaDifMovTipo = Clave FROM MovTipo WHERE Modulo = @Modulo AND Mov = @AplicaDifMov
IF @AplicaDifMov IS NULL OR
(@AplicaDifEnRojo = 0 AND NOT (UPPER(@AplicaDifMov) = 'SALDO A FAVOR' OR @AplicaDifMovTipo IN ('CXC.NC','CXC.NCD','CXC.NCF','CXP.NC','CXP.NCD','CXP.NCF'))) OR
(@AplicaDifEnRojo = 1 AND NOT (@AplicaDifMovTipo IN ('CXC.CA', 'CXC.CAD','CXP.CA','CXP.CAD')))
SELECT @Ok = 20180
SELECT @AplicaDifImporteDetalle = @AplicaDifImporte +  @AplicaDifImpuestos
IF @AplicaDifImporteDetalle <= 0.0 SELECT @Ok = 30100
IF @AplicaDifEnRojo = 1
SELECT @AplicaDifImporteDetalle = -@AplicaDifImporteDetalle
SELECT @AplicaDifImporteCto        = @AplicaDifImporte / @ContactoFactor,
@AplicaDifImpuestosCto      = @AplicaDifImpuestos / @ContactoFactor,
@AplicaDifImporteDetalleCto = @AplicaDifImporteDetalle / @ContactoFactor
IF UPPER(@AplicaDifMov) = 'SALDO A FAVOR'
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @RamaEfectivo, @ContactoMoneda, @ContactoTipoCambio, @Contacto, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, 0, @AplicaDifImporteDetalleCto, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, @AplicaDifMov, NULL, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
ELSE
BEGIN
IF @Modulo = 'CXC'
INSERT Cxc (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Cliente, ClienteEnviarA, ClienteMoneda, ClienteTipoCambio, Condicion, Vencimiento, Importe, Impuestos, AplicaManual, OrigenTipo, Origen, OrigenID, Indirecto)
VALUES (@Sucursal, @Empresa, @AplicaDifMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @AplicaDifReferencia, 'SINAFECTAR', @AplicaDifConcepto,
@Contacto, @AplicaDifEnviarA, @ContactoMoneda, @ContactoTipoCambio, @Condicion, @Vencimiento, @AplicaDifImporteCto, @AplicaDifImpuestosCto, 0, @Modulo, @Mov, @MovID, 1)
IF @Modulo = 'CXP'
INSERT Cxp (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus, Concepto,
Proveedor, ProveedorMoneda, ProveedorTipoCambio, Condicion, Vencimiento, Importe, Impuestos, AplicaManual, OrigenTipo, Origen, OrigenID, Indirecto)
VALUES (@Sucursal, @Empresa, @AplicaDifMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @AplicaDifReferencia, 'SINAFECTAR', @AplicaDifConcepto,
@Contacto, @ContactoMoneda, @ContactoTipoCambio, @Condicion, @Vencimiento, @AplicaDifImporteCto, @AplicaDifImpuestosCto, 0, @Modulo, @Mov, @MovID, 1)
SELECT @AplicaDifID = @@IDENTITY
EXEC spMovCopiarAnexos @Sucursal, @Modulo, @ID, @Modulo, @AplicaDifID
EXEC spCx @AplicaDifID, @Modulo, 'AFECTAR', 'TODO', @FechaEmision, NULL, @Usuario, 1, 0, @AplicaDifMov OUTPUT, @AplicaDifMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
END
SELECT @Renglon = @Renglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado) VALUES (@Sucursal, @ID, @Renglon, 0, @AplicaDifMov, @AplicaDifMovID, @AplicaDifImporteDetalle, 1)
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado) VALUES (@Sucursal, @ID, @Renglon, 0, @AplicaDifMov, @AplicaDifMovID, @AplicaDifImporteDetalle, 1)
EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @AplicaDifID, @AplicaDifMov, @AplicaDifMovID, @Modulo, @ID, @Mov, @MovID, @Ok OUTPUT
SELECT @Renglon = @Renglon + 2048.0, @Saldo = ROUND(@Saldo - @AplicaDifImporteDetalle, @RedondeoMonetarios)
END
FETCH NEXT FROM crAplicaDif INTO @AplicaDifMov, @AplicaDifConcepto, @AplicaDifImporte, @AplicaDifImpuestos, @AplicaDifReferencia, @AplicaDifEnviarA
END
CLOSE crAplicaDif
DEALLOCATE crAplicaDif
END
IF @Saldo <> 0.0 AND @Ok IS NULL
BEGIN
SELECT @SaldoCto = @Saldo/@ContactoFactor
/*IF @CfgControlEfectivo = 1 AND ABS(@Saldo) >= @TopeEfectivoAuto
BEGIN
IF @Saldo < 0.0
SELECT @DiversoMov = @CfgMovCargoDiverso
ELSE
SELECT @DiversoMov = @CfgMovCreditoDiverso
SELECT @DiversoImporte = ABS(@ContactoImporte), @DiversoSaldo = @Saldo
IF @Modulo = 'CXC'
INSERT Cxc (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus,
Cliente, ClienteMoneda, ClienteTipoCambio, Condicion, Vencimiento, Importe, AplicaManual, OrigenTipo, Origen, OrigenID, Indirecto)
VALUES (@Sucursal, @Empresa, @DiversoMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR',
@Contacto, @ContactoMoneda, @ContactoTipoCambio, @Condicion, @Vencimiento, @DiversoImporte ,0, @Modulo, @Mov, @MovID, 1)
IF @Modulo = 'CXP'
INSERT Cxp (Sucursal, Empresa, Mov, FechaEmision, Proyecto, Moneda, TipoCambio, Usuario, Referencia, Estatus,
Proveedor, ProveedorMoneda, ProveedorTipoCambio, Condicion, Vencimiento, Importe, AplicaManual, OrigenTipo, Origen, OrigenID, Indirecto)
VALUES (@Sucursal, @Empresa, @DiversoMov, @FechaEmision, @Proyecto, @ContactoMoneda, @ContactoTipoCambio, @Usuario, @Referencia, 'SINAFECTAR',
@Contacto, @ContactoMoneda, @ContactoTipoCambio, @Condicion, @Vencimiento, @DiversoImporte ,0, @Modulo, @Mov, @MovID, 1)
SELECT @DiversoID = @@IDENTITY
EXEC spMovCopiarAnexos @Sucursal, @Modulo, @ID, @Modulo, @DiversoID
EXEC spCx @DiversoID, @Modulo, 'AFECTAR', 'TODO', @FechaEmision, NULL, @Usuario, 1, 0, @DiversoMov OUTPUT, @DiversoMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado) VALUES (@Sucursal, @ID, @Renglon, 0, @DiversoMov, @DiversoMovID, @DiversoSaldo, 1)
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe, Ligado) VALUES (@Sucursal, @ID, @Renglon, 0, @DiversoMov, @DiversoMovID, @DiversoSaldo, 1)
EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @DiversoID, @DiversoMov, @DiversoMovID, @Modulo, @ID, @Mov, @MovID, @Ok OUTPUT
END ELSE*/
IF @MovTipo IN ('CXC.AA', 'CXC.AF', 'CXP.AA', 'CXP.AF')
BEGIN
SELECT @Renglon = @Renglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @ID, @Renglon, 0, 'Saldo a Favor', NULL, @Saldo) ELSE
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @ID, @Renglon, 0, 'Saldo a Favor', NULL, @Saldo)
IF @@ERROR <> 0 SELECT @Ok = 1
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @RamaEfectivo, @ContactoMoneda, @ContactoTipoCambio, @Contacto, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, 0, @SaldoCto, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, 'Saldo a Favor', NULL, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
END ELSE
IF ABS(@Saldo) <= @AutoAjusteMov
BEGIN
SELECT @Renglon = @Renglon + 2048.0
IF @Modulo = 'CXC' INSERT INTO CxcD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @ID, @Renglon, 0, 'Redondeo', NULL, @Saldo) ELSE
IF @Modulo = 'CXP' INSERT INTO CxpD (Sucursal, ID, Renglon, RenglonSub, Aplica, AplicaID, Importe) VALUES (@Sucursal, @ID, @Renglon, 0, 'Redondeo', NULL, @Saldo)
IF @@ERROR <> 0 SELECT @Ok = 1
EXEC spSaldo @Sucursal, @Accion, @Empresa, @Usuario, @RamaRedondeo, @ContactoMoneda, @ContactoTipoCambio, @Contacto, NULL, NULL, NULL,
@Modulo, @ID, @Mov, @MovID, 0, @Saldo, NULL, NULL,
@FechaAfectacion, @Ejercicio, @Periodo, 'Redondeo', NULL, 0, 0, 0,
@Ok OUTPUT, @OkRef OUTPUT
END ELSE
SELECT @Ok = 30230, @OkRef = 'Diferencia: '+LTRIM(CONVERT(char, @Saldo))
END
END/* ELSE
IF ABS(@Saldo) > @AutoAjuste AND @CfgAplicaDif = 0 AND @TieneDescuentoRecargos = 0 AND @Ok IS NULL
SELECT @Ok = 30230, @OkRef = 'Diferencia: '+LTRIM(CONVERT(char, @Saldo))*/
END
END
END
IF @VerificarAplica = 1 AND @MovTipo = 'CXP.PAG' AND @Ok IS NULL AND @Vencimiento < @UltimoVencimiento
SELECT @Condicion = '(Fecha)', @Vencimiento = @UltimoVencimiento
IF @VerificarAplica = 0
BEGIN
DELETE MovImpuesto WHERE Modulo = @Modulo AND ModuloID = @ID
IF EXISTS(SELECT * FROM #CxAplicaMovImpuesto)
BEGIN
INSERT MovImpuesto
(Modulo,  ModuloID, Impuesto1, Impuesto2, Impuesto3, LoteFijo, Importe1,      Importe2,      Importe3,      SubTotal)
SELECT @Modulo, @ID,      Impuesto1, Impuesto2, Impuesto3, LoteFijo, SUM(Importe1), SUM(Importe2), SUM(Importe3), SUM(SubTotal)
FROM #CxAplicaMovImpuesto
GROUP BY Impuesto1, Impuesto2, Impuesto3, LoteFijo
ORDER BY Impuesto1, Impuesto2, Impuesto3, LoteFijo
END
IF @PPTO = 1
BEGIN
IF EXISTS(SELECT * FROM #CxAplicaMovPresupuesto)
BEGIN
INSERT MovPresupuesto
(Modulo,  ModuloID, CuentaPresupuesto, Importe)
SELECT @Modulo, @ID,      CuentaPresupuesto, SUM(Importe)
FROM #CxAplicaMovPresupuesto
GROUP BY CuentaPresupuesto
ORDER BY CuentaPresupuesto
END
END
END
RETURN
END
GO
