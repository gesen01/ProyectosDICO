SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
/***********************************************************
* Descripcion:   Este script continene una validacion para las cacnelaciones de aquellos movimientos que tuvieron una cancelacion incorrecta en CXC y CXP
* Fecha:   3 nov 2026
* Autor: IGG
*
*
* Log de cambios
* Fecha		Modificado			Comentarios
************************************************************
*  Version Inicial
************************************************************/

IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='spGenerarDinero')
DROP PROCEDURE spGenerarDinero
GO
CREATE PROCEDURE spGenerarDinero
		   @Sucursal			int,
	           @SucursalOrigen		int, 
	           @SucursalDestino		int, 
		   @Accion			char(20),
    		   @Empresa	      		char(5),
    		   @Modulo	      		char(5),
                   @ID				int,
 		   @Mov				char(20),
    		   @MovID             		varchar(20),
    		   @MovTipo     		char(20),
    		   @MovMoneda	      		char(10),
    		   @MovTipoCambio	 	float,
    		   @FechaAfectacion    		datetime,
    		   @Concepto	      		varchar(50),
    	 	   @Proyecto	      		varchar(50),
    		   @Usuario	      		char(10),
    		   @Autorizacion      		char(10),
    		   @Referencia	      		varchar(50),
    		   @DocFuente	      		int,
    		   @Observaciones     		varchar(255),

		   @ConDesglose			bit,
		   @GenerarSolicitud		bit,

    		   @FechaRegistro     		datetime,
    		   @Ejercicio	      		int,
    		   @Periodo	      		int,

		   @FormaPago			varchar(50),
		   @Tipo			char(20),
                   @Beneficiario		int,

		   @Cuenta			char(10), 
		   @CtaDinero			char(10),
		   @Cajero			char(10),
		   @Importe			money,
    		   @Impuestos			money,

		   @MovEspecifico		char(20),
		   @BeneficiarioEspecifico	varchar(100),
		   @Vencimiento			datetime,

    		   @DineroMov			char(20)	OUTPUT,
    		   @DineroMovID			varchar(20)	OUTPUT,

		   @Ok				int		OUTPUT,
		   @OkRef			varchar(255)	OUTPUT,
		   @ContactoEspecifico		char(10)	= NULL,
                   @IVAFiscal			float		= NULL,
                   @IEPSFiscal			float		= NULL,
                   @DesgloseManual		bit		= 0,
		   @OrigenTipo			char(10)	= NULL,
		   @ProveedorAutoEndoso		varchar(10)	= NULL,
		   @Nota			varchar(100)	= NULL,
		   @IgnorarFormaPago		bit		= 0,
		   @SeparacionDelIVA		bit		= 0

WITH ENCRYPTION
AS BEGIN
  -- SET nocount ON
  DECLARE
    @DineroID			int,
    @IDGenerar			int,
    @OID			int,
    @AplicaMov			char(20),
    @AplicaMovID		varchar(20),
    @CtaDineroTipo		char(20),
    @CfgMovDeposito		char(20),
    @CfgMovCheque		char(20),
    @CfgMovChequeTraspaso	char(20),
    @CfgMovSolicitudDeposito	char(20),
    @CfgMovSolicitudCheque	char(20),
    @CfgMovChequeDevuelto	char(20),
    @CfgMovCajaIngreso		char(20),
    @CfgMovCajaEgreso		char(20),
    @CfgTipoAfectacion		char(20),
    @CfgCargoBancario		char(20),
    @CfgCargoBancarioIVA	char(20),
    @CfgAbonoBancario		char(20),
    @CfgAbonoBancarioIVA	char(20),
    @CfgEmpresaDinero		char(5),
    @CfgFormaPagoCambio		varchar(50),
    @CfgFormaPagoRequerida	bit,
    @ImporteTotal		money,
    @MovIngreso			char(20),
    @MovEgreso			char(20),
    @DineroEstatus		char(15),
    @DineroAccion		char(20),
    @Nombre			varchar(100),
    @BeneficiarioNombre		varchar(100),
    @LeyendaCheque		varchar(100),
    @DineroMovTipo		char(20),
    @GenerarDinero		bit,
    @FormasPagoRestringidas	bit,
    @Contacto			char(10),
    @ContactoTipo		varchar(20),
    @ContactoEnviarA		int,
    @OrigenID			int,
    @OrigenEstatus 		char(15), 
    @OrigenSucursal		int,
    @OrigenUEN			int,
    @Hoy			datetime,
    @DetalleNegativo		bit,
    @ArrastrarMovID		bit

  -- Inicializar
  SELECT @DineroID              = NULL,
         @Nombre             	= NULL,
         @BeneficiarioNombre 	= NULL, 
         @LeyendaCheque		= NULL,
         @MovIngreso         	= NULL,
         @MovEgreso          	= NULL,
         @CtaDineroTipo	     	= NULL,
         @DineroMov	     	= NULL,
         @DineroMovID        	= NULL,    
         @DineroEstatus		= 'SINAFECTAR',
         @DineroAccion		= @Accion,
	 @FormasPagoRestringidas = 1,
         @DetalleNegativo       = 0, 
         @Contacto		= NULL,
         @ContactoTipo		= NULL,
         @ContactoEnviarA	= NULL

  SELECT @CtaDinero = NULLIF(RTRIM(@CtaDinero), '')
/*Enrique Toral 
Se modifico el xpCuentaDineroNivelSucursal
Original   EXEC xpCuentaDineroNivelSucursal @Empresa, @Sucursal, @FormaPago, @CtaDinero OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
*/
  EXEC xpCuentaDineroNivelSucursal @Empresa, @Modulo, @ID, @MovTipo, @Sucursal, @FormaPago, @CtaDinero OUTPUT, @Ok = @Ok OUTPUT, @OkRef = @OkRef OUTPUT

  IF @Modulo = 'CXC'
    SELECT @Contacto = Cte.Cliente,
           @ContactoEnviarA = Cxc.ClienteEnviarA,
           @ContactoTipo = 'Cliente', 
           @FormasPagoRestringidas = Cte.FormasPagoRestringidas,
           @IVAFiscal = Cxc.IVAFiscal,
           @IEPSFiscal = Cxc.IEPSFiscal
      FROM Cxc, Cte
     WHERE Cxc.ID = @ID AND Cxc.Cliente = Cte.Cliente
  IF @Modulo = 'VTAS'
    SELECT @Contacto = Cte.Cliente,
           @ContactoTipo = 'Cliente', 
           @FormasPagoRestringidas = Cte.FormasPagoRestringidas,
           @IVAFiscal = Venta.IVAFiscal,
           @IEPSFiscal = Venta.IEPSFiscal
      FROM Venta, Cte
     WHERE Venta.ID = @ID AND Venta.Cliente = Cte.Cliente
  IF @Modulo = 'CXP'
    SELECT @Contacto = Proveedor,
           @ContactoTipo = 'Proveedor', 
           @IVAFiscal = IVAFiscal,
           @IEPSFiscal = IEPSFiscal
      FROM Cxp
     WHERE ID = @ID
  IF @Modulo = 'GAS'
    SELECT @Contacto = Acreedor,
           @ContactoTipo = 'Proveedor', 
           @IVAFiscal = IVAFiscal,
           @IEPSFiscal = IEPSFiscal
      FROM Gasto
     WHERE ID = @ID
  IF @Modulo = 'AF'
    SELECT @Contacto = Proveedor,
           @ContactoTipo = 'Proveedor'
      FROM ActivoFijo
     WHERE ID = @ID
  IF @Modulo = 'COMS'
    SELECT @Contacto = Proveedor,
           @ContactoTipo = 'Proveedor'
      FROM Compra
     WHERE ID = @ID
  IF @Modulo = 'AGENT'
    SELECT @Contacto = Agente,
           @ContactoTipo = 'Agente'
      FROM Agent
     WHERE ID = @ID
  IF @Modulo = 'NOM' 
  BEGIN
    IF @ContactoEspecifico IS NOT NULL
      SELECT @Contacto = @ContactoEspecifico,
             @ContactoTipo = 'Personal'
    ELSE BEGIN
      SELECT @Contacto = MIN(Proveedor) FROM Prov WHERE Nombre = @BeneficiarioEspecifico
      IF @Contacto IS NOT NULL SELECT @ContactoTipo = 'Proveedor'
    END
  END

  IF @Modulo = 'VALE'
    SELECT @Contacto = Cliente,
           @ContactoTipo = 'Cliente',
	   @ImporteTotal = ISNULL(Importe, 0) -- kike, Toma importe
      FROM Vale
     WHERE ID = @ID

  IF @Modulo = 'CR'
    SELECT @Contacto = Cajero,
           @ContactoTipo = 'Agente'
      FROM CR
     WHERE ID = @ID

  IF @Modulo = 'CAM' 
    SELECT @Contacto = Cliente,
           @ContactoTipo = 'Cliente', 
           @Referencia = LTRIM(CONVERT(char, @MovID)) 
      FROM Cambio
     WHERE ID = @ID

--  ELSE SELECT @Referencia = RTRIM(@Mov)+' '+LTRIM(CONVERT(char, @MovID))

  SELECT @CfgFormaPagoCambio      = FormaPagoCambio,
         @CfgFormaPagoRequerida   = FormaPagoRequerida
    FROM EmpresaCfg
   WHERE Empresa = @Empresa

  SELECT @CfgMovSolicitudDeposito = BancoSolicitudDeposito,
         @CfgMovDeposito	  = BancoDeposito,
         @CfgMovSolicitudCheque   = BancoSolicitudCheque,
         @CfgMovCheque		  = BancoCheque,
         @CfgMovChequeTraspaso    = BancoChequeTraspaso,
	 @CfgMovCajaIngreso       = CajaIngreso,
         @CfgMovCajaEgreso        = CajaEgreso,         
         @CfgMovChequeDevuelto    = CASE @Modulo
			             WHEN 'CXC' THEN NULLIF(RTRIM(BancoDepositoEnFalso), '')
  			  	     WHEN 'CXP' THEN NULLIF(RTRIM(BancoChequeDevuelto), '')
  				     ELSE NULL
  		         	   END,
         @CfgCargoBancario	 = BancoCargoBancario,
         @CfgCargoBancarioIVA    = BancoCargoBancarioIVA,
         @CfgAbonoBancario	 = BancoAbonoBancario,
         @CfgAbonoBancarioIVA	 = BancoAbonoBancarioIVA
    FROM EmpresaCfgMov
   WHERE Empresa = @Empresa
  IF @@ERROR <> 0 SELECT @Ok = 1

  SELECT @CtaDineroTipo = ISNULL(UPPER(Tipo), 'BANCO') FROM CtaDinero WHERE CtaDinero = @CtaDinero

  SELECT @CfgEmpresaDinero  = UPPER(NULLIF(RTRIM(EmpresaDinero), ''))
    FROM EmpresaGral
   WHERE Empresa = @Empresa
  IF @@ERROR <> 0 SELECT @Ok = 1

  IF @CfgEmpresaDinero <> 'MISMA' AND @CfgEmpresaDinero <> 'MISMO' AND @CfgEmpresaDinero IS NOT NULL
    SELECT @Empresa = @CfgEmpresaDinero

  IF @IgnorarFormaPago = 0 AND @CtaDinero IS NOT NULL AND @FormaPago IS NOT NULL --AND @CtaDineroTipo <> 'CAJA' AND @MovTipo NOT IN ('DIN.C', 'DIN.CP')/*AND @GenerarSolicitud = 0*/
    SELECT @MovIngreso = NULLIF(RTRIM(MovIngresos), ''),
           @MovEgreso  = NULLIF(RTRIM(MovEgresos), '')
      FROM FormaPago
     WHERE FormaPago = @FormaPago

  IF @MovIngreso IS NULL 
    SELECT @MovIngreso = CASE @CtaDineroTipo
		           WHEN 'CAJA' THEN @CfgMovCajaIngreso
  	    	           ELSE @CfgMovSolicitudDeposito
		         END
  IF @MovEgreso IS NULL 
    SELECT @MovEgreso  = CASE @CtaDineroTipo
     	                   WHEN 'CAJA' THEN @CfgMovCajaEgreso
		           ELSE @CfgMovSolicitudCheque
  		         END
  IF @MovTipo IN ('VTAS.N','VTAS.FM','VTAS.F','VTAS.FAR','VTAS.FB','VTAS.P','VTAS.S') 
  BEGIN
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovIngreso 
    ELSE 
    BEGIN
      SELECT @DineroMov = @MovEgreso, @Importe = -@Importe, @ConDesglose = 0
      IF @Cuenta IS NOT NULL 
        SELECT @BeneficiarioNombre = NULLIF(RTRIM(Nombre), '') FROM Cte WHERE Cliente = @Cuenta 
    END
  END ELSE
  IF @MovTipo IN ('VTAS.VP', 'VTAS.SD', 'VTAS.B', 'VTAS.D', 'VTAS.DF')
  BEGIN 
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovEgreso 
    ELSE
      SELECT @DineroMov = @MovIngreso, @Importe = -@Importe, @DetalleNegativo = 1
  END ELSE
  IF @MovTipo = 'DIN.TI'
    SELECT @DineroMov = @CfgMovChequeTraspaso, @ContactoTipo = 'Empresa', @Contacto = @Empresa, @BeneficiarioNombre = Nombre FROM Empresa WHERE Empresa = @Empresa
  ELSE
  IF @MovTipo IN ('DIN.C', 'DIN.CP')
  BEGIN 
    IF @OrigenTipo = 'CR'
      SELECT @MovIngreso = @CfgMovDeposito, @MovEgreso = @CfgMovCheque

    IF @Importe > 0.0 
      SELECT @DineroMov = @MovIngreso
    ELSE
      SELECT @DineroMov = @MovEgreso, @Importe = -@Importe, @DetalleNegativo = 1
  END ELSE
  IF @MovTipo IN ('CXC.C','CXC.DP','CXC.NCP','CXC.ANC','CXC.A','CXC.AA','CXC.AR','CXP.CAP','CXP.C','CXP.DE','CXP.DC','GAS.DA','GAS.DC','GAS.OI','AGENT.CO') SELECT @DineroMov = @MovIngreso ELSE
  IF @MovTipo IN ('CXP.P','CXP.DP','CXP.NCP','CXP.ANC','CXP.A','CXP.AA','CXC.CAP','CXC.DE','CXC.DFA','CXC.DI','CXC.DC','AGENT.P','AGENT.A','GAS.A','GAS.C','GAS.CCH','GAS.CP','AF.RE','AF.MA', 'AF.PS', 'AF.PM') 
  BEGIN
    SELECT @DineroMov = @MovEgreso
    IF @Cuenta IS NOT NULL
    BEGIN
      IF @Modulo = 'CXC' 
      BEGIN
        SELECT @BeneficiarioNombre = NULLIF(RTRIM(Nombre), '') FROM Cte  WHERE Cliente   = @Cuenta 
        IF (SELECT CxcEnviarABeneficiario FROM EmpresaCfg2 WHERE Empresa = @Empresa) = 1
          SELECT @BeneficiarioNombre = NULLIF(RTRIM(Nombre), '') FROM CteEnviarA WHERE Cliente = @Contacto AND ID = @ContactoEnviarA
      END ELSE
      IF @Modulo IN ('CXP','GAS', 'AF') SELECT @Nombre = NULLIF(RTRIM(Nombre), ''), @BeneficiarioNombre = NULLIF(RTRIM(BeneficiarioNombre), ''), @LeyendaCheque = NULLIF(RTRIM(LeyendaCheque), '') FROM Prov WHERE Proveedor = @Cuenta 
      IF @Modulo = 'AGENT' SELECT @Nombre = NULLIF(RTRIM(Nombre), ''), @BeneficiarioNombre = NULLIF(RTRIM(BeneficiarioNombre), '') FROM Agente WHERE Agente = @Cuenta 
      IF @BeneficiarioNombre IS NULL SELECT @BeneficiarioNombre = @Nombre
    END
  END ELSE
  IF @MovTipo IN ('GAS.CB', 'GAS.AB')
  BEGIN
    SELECT @DineroMovID = @MovID
    IF @SeparacionDelIVA = 0
    BEGIN
      IF @MovTipo = 'GAS.CB' SELECT @DineroMov = @CfgCargoBancario ELSE
      IF @MovTipo = 'GAS.AB' SELECT @DineroMov = @CfgAbonoBancario
    END ELSE 
    BEGIN
      IF @MovTipo = 'GAS.CB' SELECT @DineroMov = @CfgCargoBancarioIVA ELSE
      IF @MovTipo = 'GAS.AB' SELECT @DineroMov = @CfgAbonoBancarioIVA
    END
    IF EXISTS(SELECT * FROM MovTipo WHERE Modulo = 'DIN' AND Mov=@DineroMov AND GenerarGasto = 1)
      SELECT @Ok = 70140, @OkRef = @DineroMov
  END ELSE
  IF @MovTipo IN ('CXC.CD','CXP.CD') 
    SELECT @DineroMov = @CfgMovChequeDevuelto
  ELSE
  IF @MovTipo IN ('AC.SE', 'AC.C')
  BEGIN
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovIngreso
    ELSE
      SELECT @DineroMov = @MovEgreso, @Importe = -@Importe, @DetalleNegativo = 1
  END ELSE
  IF @MovTipo IN ('AC.D', 'AC.R')
  BEGIN
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovEgreso
    ELSE
      SELECT @DineroMov = @MovIngreso, @Importe = -@Importe, @DetalleNegativo = 1
  END ELSE
  IF @MovTipo IN ('CAM.O', 'CAM.V', 'CAM.S')
  BEGIN
    IF @MovTipo = 'CAM.V' AND UPPER(@Tipo) IN ('COMPRA', 'COBRO')
    BEGIN
      SELECT @DineroMov = @MovIngreso
    END ELSE
    BEGIN
      SELECT @DineroMov = @MovEgreso
      SELECT @BeneficiarioNombre = NULLIF(RTRIM(Nombre), '') FROM Beneficiario WHERE Beneficiario = @Beneficiario
      IF @BeneficiarioNombre IS NULL SELECT @BeneficiarioNombre = '.'
    END
  END ELSE 
  IF @MovTipo IN ('VALE.A', 'VALE.AT') 	-- ETO Tarjetas 9-Feb-2007
  BEGIN
    SELECT @DineroMov = @MovEgreso, @BeneficiarioNombre = RTRIM(@Mov)+' '+RTRIM(@MovID)
-- kike. Considera si Aplicacion Tarjeta es negativo, genera ingreso
    IF @MovTipo = 'VALE.AT' AND ISNULL(@ImporteTotal, 0) < 0
      SELECT @DineroMov = @MovIngreso
  END
  ELSE
  IF @MovTipo = 'NOM.DP'
  BEGIN
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovIngreso
    ELSE
      SELECT @DineroMov = @MovEgreso, 
             @BeneficiarioNombre = @BeneficiarioEspecifico,
             @Importe = -@Importe 
  END ELSE
  IF @MovTipo IN ('NOM.N', 'NOM.NE', 'NOM.NC')
  BEGIN
    IF @Importe > 0.0 
      SELECT @DineroMov = @MovEgreso, 
             @DineroMov = ISNULL(NULLIF(RTRIM(@MovEspecifico), ''), @MovEgreso),
             @BeneficiarioNombre = @BeneficiarioEspecifico
    ELSE
      SELECT @DineroMov = @MovIngreso, @Importe = -@Importe 
  END ELSE
  IF @MovTipo = 'NOM.PI'
    SELECT @DineroMov = @MovEgreso, @BeneficiarioNombre = @BeneficiarioEspecifico
  ELSE 
    IF @MovEspecifico IS NOT NULL SELECT @DineroMov = @MovEspecifico
  ELSE SELECT @Ok = 70020

  IF EXISTS(SELECT * FROM EmpresaCfgMovGenera WHERE Empresa = @Empresa AND Modulo = @Modulo AND Mov = @Mov AND GeneraModulo = 'DIN')
  BEGIN
    SELECT @DineroMov = GeneraMov, @ArrastrarMovID = ArrastrarMovID FROM EmpresaCfgMovGenera WHERE Empresa = @Empresa AND Modulo = @Modulo AND Mov = @Mov AND GeneraModulo = 'DIN'
    IF @ArrastrarMovID = 1 SELECT @DineroMovID = @MovID
  END

  IF @DineroMov IS NULL SELECT @Ok = 70020
  SELECT @DineroMovTipo = Clave FROM MovTipo WHERE Modulo = 'DIN' AND Mov = @DineroMov

--  IF @CfgFormaPagoRequerida = 1 AND @DineroMovTipo IN ('DIN.A', 'DIN.AP', 'DIN.I', 'DIN.E', 'DIN.F', 'DIN.TC', 'DIN.CP', 'DIN.C') AND NULLIF(RTRIM(@FormaPago), '') IS NULL SELECT @Ok = 30530

  IF @Ok IS NOT NULL RETURN

  IF @Accion = 'CANCELAR' SELECT @GenerarDinero = 0 ELSE SELECT @GenerarDinero = 1
  IF @Modulo = 'CXC'  UPDATE Cxc   SET GenerarDinero = @GenerarDinero WHERE ID = @ID ELSE
  IF @Modulo = 'CXP'  UPDATE Cxp   SET GenerarDinero = @GenerarDinero WHERE ID = @ID ELSE
  IF @Modulo = 'GAS'  UPDATE Gasto SET GenerarDinero = @GenerarDinero WHERE ID = @ID ELSE
  IF @Modulo = 'VTAS' UPDATE Venta SET GenerarDinero = @GenerarDinero WHERE ID = @ID 


  IF @Accion = 'CANCELAR' OR @Tipo = 'APLICA_POSFECHADO'
  BEGIN
    SELECT @OID = NULL
    IF @Tipo = 'APLICA_POSFECHADO'
    BEGIN 
      IF @MovTipo IN ('CXC.ANC','CXP.ANC')
      BEGIN
        IF @Modulo = 'CXC' SELECT @OID = c.ID, @AplicaMov = c.Mov, @AplicaMovID = c.MovID FROM Cxc d, Cxc c WHERE d.ID = @ID AND d.MovAplica = c.Mov AND d.MovAplicaID = c.MovID AND c.Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'CANCELADO') AND c.Empresa = @Empresa ELSE
        IF @Modulo = 'CXP' SELECT @OID = c.ID, @AplicaMov = c.Mov, @AplicaMovID = c.MovID FROM Cxp d, Cxp c WHERE d.ID = @ID AND d.MovAplica = c.Mov AND d.MovAplicaID = c.MovID AND c.Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'CANCELADO') AND c.Empresa = @Empresa 
      END ELSE
      BEGIN
        IF @Modulo = 'CXC' SELECT @OID = c.ID, @AplicaMov = d.Aplica, @AplicaMovID = d.AplicaID FROM CxcD d, Cxc c WHERE d.ID = @ID AND d.Aplica = c.Mov AND d.AplicaID = c.MovID AND c.Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'CANCELADO') AND c.Empresa = @Empresa ELSE
        IF @Modulo = 'CXP' SELECT @OID = c.ID, @AplicaMov = d.Aplica, @AplicaMovID = d.AplicaID FROM CxpD d, Cxp c WHERE d.ID = @ID AND d.Aplica = c.Mov AND d.AplicaID = c.MovID AND c.Estatus NOT IN ('SINAFECTAR', 'CONFIRMAR', 'CANCELADO') AND c.Empresa = @Empresa 
      END
    END ELSE 
      SELECT @OID = @ID  

    IF @OID IS NULL SELECT @Ok = 60220

    SELECT @DineroID = DID, @DineroMov = DMov, @DineroMovID = DMovID 
      FROM MovFlujo 
     WHERE Cancelado = 0 
       AND Empresa = @Empresa 
       AND OModulo = @Modulo 
       AND OID     = @OID
       AND DModulo = 'DIN'
    IF @@ERROR <> 0 SELECT @Ok = 1

   --IGG, 03 nov 2026 validacion para las cacnelaciones de aquellos movimientos que tuvieron una cancelacion incorrecta en CXC y CXP

   IF @DineroID IS NULL 
    BEGIN
      IF @Accion = 'CANCELAR'
	  BEGIN
		IF NOT EXISTS(SELECT 1 FROM DICOMovCanceladosCx WHERE IDMov=@ID)
			SELECT @Ok = 60060 
	  END ELSE SELECT @Ok = 60065
      SELECT @OkRef = RTRIM(@DineroMov)+' '+LTRIM(Convert(Char, @DineroMovID))
    END ELSE
    BEGIN
      IF @Tipo = 'APLICA_POSFECHADO' AND @Accion <> 'CANCELAR' 
      BEGIN
        SELECT @Hoy = GETDATE()
        EXEC spExtraerFecha @Hoy OUTPUT
        UPDATE Dinero SET FechaEmision = @Hoy WHERE ID = @DineroID AND Estatus = 'POSFECHADO'
      END
    END
  END ELSE
  BEGIN  
    SELECT @DineroAccion = 'AFECTAR'
    IF @Modulo NOT IN ('DIN', 'NOM') AND @MovTipo NOT IN ('CXC.C', 'CXC.DE','CXC.DFA','CXC.A','CXC.AA','CXC.AR','CXC.CAP','VTAS.N','VTAS.FM','VTAS.F','VTAS.FAR','VTAS.FB','VTAS.P','VTAS.S') SELECT @ConDesglose = 0

    IF @MovTipo IN ('CXC.DP','CXC.NCP','CXP.DP','CXP.NCP')
    BEGIN
      SELECT @DineroEstatus = 'POSFECHADO'
      IF @DineroAccion = 'AFECTAR' SELECT @DineroAccion = 'CONSECUTIVO'
    END
    SELECT @ImporteTotal = @Importe + ISNULL(@Impuestos, 0.0)

    SELECT @OrigenID = dbo.fnModuloID(@Empresa, @Modulo, @Mov, @MovID, @Ejercicio, @Periodo)
    /*SELECT @OrigenEstatus = Estatus, @OrigenSucursal = Sucursal, @OrigenUEN = UEN
      FROM dbo.fnMovReg(@Modulo, @OrigenID)*/
    EXEC spMovInfo NULL, @Modulo, @Mov, @MovID, @OrigenEstatus OUTPUT, @OrigenSucursal OUTPUT, @OrigenUEN OUTPUT

    INSERT Dinero (Sucursal,  SucursalOrigen,  SucursalDestino,  Empresa,  Mov,        MovID,        FechaEmision,     Concepto,  Proyecto,  Moneda,     TipoCambio,     Usuario,  Autorizacion,  Referencia,  DocFuente,  Observaciones,  Estatus,        CtaDinero,  Cajero,  Importe,  Impuestos,  BeneficiarioNombre,  LeyendaCheque,  Beneficiario,  ConDesglose,  FormaPago,  OrigenTipo, Origen, OrigenID, UEN,        FechaProgramada, IVAFiscal,  IEPSFiscal,  Contacto,  ContactoTipo,  ContactoEnviarA,  ProveedorAutoEndoso,  Nota)
           VALUES (@Sucursal, @SucursalOrigen, @SucursalDestino, @Empresa, @DineroMov, @DineroMovID, @FechaAfectacion, @Concepto, @Proyecto, @MovMoneda, @MovTipoCambio, @Usuario, @Autorizacion, @Referencia, @DocFuente, @Observaciones, @DineroEstatus, @CtaDinero, @Cajero, @Importe, @Impuestos, @BeneficiarioNombre, @LeyendaCheque, @Beneficiario, 1,            @FormaPago, @Modulo,    @Mov,   @MovID,   @OrigenUEN, @Vencimiento,    @IVAFiscal, @IEPSFiscal, @Contacto, @ContactoTipo, @ContactoEnviarA, @ProveedorAutoEndoso, @Nota)
    IF @@ERROR <> 0 SELECT @Ok = 1

    SELECT @DineroID = @@IDENTITY

    IF @ConDesglose = 0 OR @DesgloseManual = 1
      INSERT DineroD (Sucursal,  ID,        Renglon, Importe,  FormaPago,  Referencia) 
              VALUES (@Sucursal, @DineroID, 2048,    @ImporteTotal, @FormaPago, @Referencia) 
    ELSE
      EXEC spGenerarDineroDesglose @Sucursal, @Modulo, @ID, @DineroID, @CtaDinero, @BeneficiarioEspecifico, @CfgFormaPagoCambio, @Ok OUTPUT

    IF @DetalleNegativo = 1
      UPDATE DineroD SET Importe = -Importe WHERE ID = @DineroID

    IF @FormasPagoRestringidas = 0
    BEGIN 
      SELECT @OkRef = NULL 
      SELECT @OkRef = MIN(fp.FormaPago) 
        FROM DineroD d
        LEFT OUTER JOIN FormaPago fp ON d.FormaPago = fp.FormaPago AND fp.Restringida = 1
        WHERE d.ID = @DineroID
      IF @OkRef IS NOT NULL
        SELECT @Ok = 30580
      ELSE
        SELECT @OkRef = NULL
    END

    -- Copiar Anexos
    EXEC spMovCopiarAnexos @Sucursal, @Modulo, @ID, 'DIN', @DineroID
  END

  IF @Ok IS NULL AND @DineroID IS NOT NULL
    EXEC xpGenerarDinero @Sucursal, @SucursalOrigen, @SucursalDestino, @Accion, @Empresa, 
                         @Modulo, @ID, @Mov, @MovID, @MovTipo, @MovMoneda, @MovTipoCambio, @FechaAfectacion,
                         @Concepto, @Proyecto, @Usuario, @Autorizacion, @Referencia, @DocFuente, @Observaciones,
                         @ConDesglose, @GenerarSolicitud, @FechaRegistro, @Ejercicio, @Periodo, @FormaPago, @Tipo,
                         @Beneficiario, @Cuenta, @CtaDinero, @Cajero, @Importe, @Impuestos, @MovEspecifico, @BeneficiarioEspecifico,
                         @Vencimiento, @DineroMov, @DineroMovID, @Ok OUTPUT, @OkRef OUTPUT, @DineroID

  IF @Ok IS NULL AND @DineroID IS NOT NULL
    EXEC spDinero @DineroID, 'DIN', @DineroAccion, 'TODO', @FechaRegistro, NULL, @Usuario, 1, 0,
                  @DineroMov OUTPUT, @DineroMovID OUTPUT, @IDGenerar OUTPUT, @Ok OUTPUT, @OkRef OUTPUT
  IF @Ok = 80060 SELECT @Ok = NULL, @OkRef = NULL

  -- Registrar el Flujo    
  EXEC spMovFlujo @Sucursal, @Accion, @Empresa, @Modulo, @ID, @Mov, @MovID, 'DIN', @DineroID, @DineroMov, @DineroMovID, @Ok OUTPUT

  IF @Accion = 'CANCELAR' AND @Tipo = 'APLICA_POSFECHADO'
  BEGIN
    EXEC spValidarTareas @Empresa, @Modulo, @DineroID, 'POSFECHADO', @Ok OUTPUT, @OkRef OUTPUT
    UPDATE Dinero SET Estatus = 'POSFECHADO', FechaCancelacion = NULL, Saldo = NULL WHERE ID = @DineroID
    UPDATE MovFlujo SET Cancelado = 0 WHERE Empresa = @Empresa AND OModulo = @Modulo AND OID  = @OID AND DModulo = 'DIN' AND DID = @DineroID
   /* EXEC spMovFlujo @Sucursal, 'AFECTAR', @Empresa, @Modulo, @OID, @AplicaMov, @AplicaMovID, 'DIN', @DineroID, @DineroMov, @DineroMovID, @Ok OUTPUT*/
  END

  IF @DineroMovTipo IN ('DIN.CH', 'DIN.CHE', 'DIN.D', 'DIN.DE', 'DIN.I', 'DIN.E') AND @Ok IS NULL 
    EXEC spDineroRelacionar @Empresa, @Accion, 'DIN', @DineroID, @DineroMov, @DineroMovID, @CtaDinero

  -- Avisar Movimiento Generado
  IF @Modulo NOT IN ('CAM','VTAS') AND @Accion <> 'CANCELAR' AND @Tipo <> 'APLICA_POSFECHADO' AND @Ok IS NULL 
    SELECT @Ok = 80030, @OkRef = 'Movimiento: '+RTRIM(@DineroMov)+' '+LTRIM(Convert(Char, @DineroMovID))

  RETURN @DineroID
END
GO
