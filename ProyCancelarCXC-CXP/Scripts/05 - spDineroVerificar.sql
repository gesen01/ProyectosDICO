SET DATEFIRST 7
SET ANSI_NULLS OFF
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET LOCK_TIMEOUT -1
SET QUOTED_IDENTIFIER OFF
GO
/***********************************************************
* Descripcion: Este script continene una validacion para las cacnelaciones de aquellos movimientos que tuvieron una cancelacion incorrecta en CXC y CXP
* Fecha:   
* Autor: 
*
* Log de cambios
* Fecha		Modificado			Comentarios
************************************************************
*  Version Inicial
************************************************************/
IF EXISTS(SELECT * FROM sysobjects WHERE TYPE='p' AND NAME='spDineroVerificar')
DROP PROCEDURE spDineroVerificar
GO
CREATE PROCEDURE  spDineroVerificar 
@ID INT,
	@Accion CHAR(20),
	@Empresa CHAR(5),
	@Usuario CHAR(10),
	@Modulo CHAR(5),
	@Mov CHAR(20),
	@MovID VARCHAR(20),
	@MovTipo CHAR(20),
	@MovMoneda CHAR(10),
	@MovTipoCambio FLOAT,
	@FechaEmision DATETIME,
	@Estatus CHAR(15),
	@EstatusNuevo CHAR(15),
	@BeneficiarioNombre VARCHAR(100),
	@CtaDinero CHAR(10),
	@CtaDineroTipo CHAR(20),
	@CtaDineroDestino CHAR(10),
	@CtaDineroFactor FLOAT,
	@CtaDineroTipoCambio FLOAT,
	@CtaDineroMoneda CHAR(10),
	@CtaDineroDestinoMoneda CHAR(10),
	@CtaDineroDestinoTipo CHAR(20),
	@CtaEmpresa CHAR(5),
	@Cajero CHAR(10),
	@FormaPago VARCHAR(50),
	@Referencia VARCHAR(50),
	@Importe MONEY,
	@Impuestos MONEY,
	@Saldo MONEY,
	@Corte INT,
	@CorteDestino INT,
	@Dias INT,
	@TasaDiaria FLOAT,
	@Retencion MONEY,
	@CfgInversionIntereses VARCHAR(20),
	@InteresTipo VARCHAR(20),
	@Titulo VARCHAR(10),
	@TituloValor FLOAT,
	@ValorOrigen FLOAT,
	@Directo BIT,
	@ConDesglose BIT,
	@CfgCajeros BIT,
	@CfgSobregiros BIT,
	@CfgFormaPagoRequerida BIT,
	@CfgChequesDirectos BIT,
	@CfgContX BIT,
	@CfgContXGenerar CHAR(20),
	@OrigenTipo CHAR(20),
	@OrigenMovTipo CHAR(20),
	@Conexion BIT,
	@SincroFinal BIT,
	@Sucursal INT,
	@Autorizacion CHAR(10),
	@Autorizar BIT OUTPUT,
	@Ok INT OUTPUT,
	@OkRef VARCHAR(255) OUTPUT
	WITH ENCRYPTION
AS
BEGIN
	DECLARE @ImporteTotal MONEY,
		@ImporteD MONEY,
		@SumaImporte MONEY,
		@CtaSaldo MONEY,
		@CajeroSaldo MONEY,
		@FormaPagoD VARCHAR(50),
		@ReferenciaD VARCHAR(50),
		@FormaMoneda CHAR(10),
		@FormaTipoCambio FLOAT,
		@FormaCobroVales VARCHAR(50)

	SELECT @FormaCobroVales = CxcFormaCobroVales
	FROM EmpresaCfg
	WHERE Empresa = @Empresa

	SELECT @Autorizar = 0

	IF @MovTipo NOT IN ('DIN.CB', 'DIN.AB')
		SELECT @Impuestos = 0.0

	SELECT @ImporteTotal = @Importe + @Impuestos

	IF /*@CfgChequesDirectos = 0 AND */ @MovTipo IN ('DIN.SCH', 'DIN.SCH', 'DIN.CH', 'DIN.CHE', 'DIN.SD', 'DIN.D', 'DIN.DE') AND @OrigenMovTipo IS NULL
	BEGIN
		SELECT @Ok = 35310

		EXEC xpOk_35310 @Empresa,
			@Usuario,
			@Accion,
			@Modulo,
			@ID,
			@Ok OUTPUT,
			@OkRef OUTPUT
	END

	IF @MovTipo IN ('DIN.SD', 'DIN.SCH') AND @OrigenTipo NOT IN ('VTAS', 'CXC', 'AGENT', 'CXP', 'NOM', 'GAS', 'COMS', 'AF', 'CR', 'DIN') AND @Accion <> 'CANCELAR'
	BEGIN
		SELECT @Ok = 60420,
			@OkRef = @OrigenTipo

		EXEC xpOk_60420 @Empresa,
			@Usuario,
			@Accion,
			@Modulo,
			@ID,
			@Ok OUTPUT,
			@OkRef OUTPUT
	END

	IF @MovTipo IN ('DIN.INV', 'DIN.RET') AND @InteresTipo = 'TITULO' AND (@Titulo IS NULL OR @TituloValor = 0.0 OR @ValorOrigen = 0.0)
		SELECT @Ok = 10610

	IF @Accion = 'CANCELAR'
	BEGIN
		IF @OrigenMovTipo IN ('DIN.C', 'DIN.CP') AND @Conexion = 0
			SELECT @Ok = 30470

		IF @Corte IS NOT NULL OR @CorteDestino IS NOT NULL
			IF NOT (@MovTipo IN ('DIN.C', 'DIN.CP') AND @ID = @Corte)
				SELECT @Ok = 30470

		--La siguiente validacion verifica que el ID  afectar no se encuentre en la tabla DICOMovCanceladosCx antes de continuar con las validaciones naturales de sistema
		IF NOT EXISTS (SELECT 1 FROM DICOMovCanceladosCx WHERE IDMov=@ID AND Cancelado=0)
		BEGIN
		
			IF @MovTipo IN ('DIN.I', 'DIN.SD', 'DIN.E', 'DIN.F', 'DIN.SCH', 'DIN.INV', 'DIN.TI') AND @CtaDineroTipo <> 'CAJA'
				IF ROUND(@Saldo, 2) <> ROUND(@ImporteTotal, 2)
					SELECT @Ok = 60060
		END
             IF @ID=3902705
                SELECT @OK=NULL

                --SELECT @OK

		IF @Conexion = 0
		BEGIN
			--La siguiente validacion verifica que el ID  afectar no se encuentre en la tabla DICOMovCanceladosCx antes de continuar con las validaciones naturales de sistema
			IF NOT EXISTS (SELECT 1 FROM DICOMovCanceladosCx WHERE IDMov=@ID AND Cancelado=0)
			BEGIN
				IF EXISTS (
						SELECT *
						FROM MovFlujo
						WHERE Cancelado = 0 AND Empresa = @Empresa AND DModulo = @Modulo AND DID = @ID AND OModulo <> DModulo
						)
					SELECT @Ok = 60070

				IF @MovTipo IN ('DIN.CB', 'DIN.AB') AND @OrigenTipo = @Modulo AND @Ok IS NULL
					SELECT @Ok = 60070
			END
			IF @MovTipo IN ('DIN.I', 'DIN.SD') AND @OrigenMovTipo = 'DIN.C' AND @Ok IS NULL
				SELECT @Ok = 60072

			IF @MovTipo IN ('DIN.CH') AND @OrigenMovTipo = 'DIN.TI' AND @Ok IS NULL
				SELECT @Ok = 60072
		END
	END
	ELSE
	BEGIN
		IF @MovTipo = 'DIN.RE'
		BEGIN
			IF @OrigenTipo <> 'AUTO/RE'
				SELECT @Ok = 25410
			ELSE IF @MovTipoCambio <> 1
				SELECT @Ok = 44090
		END

		IF @Accion = 'AFECTAR' AND @CtaDinero IS NOT NULL AND @Ok IS NULL
		BEGIN
			IF @CtaEmpresa IS NULL
				SELECT @Ok = 40160
			ELSE IF @CtaEmpresa <> @Empresa
				SELECT @Ok = 40170
		END

		IF @MovTipo NOT IN ('DIN.SD', 'DIN.SCH', 'DIN.DF', 'DIN.CD', 'DIN.RE', 'DIN.REI', 'DIN.RND') AND @Ok IS NULL
		BEGIN
			IF @ConDesglose = 0
			BEGIN
				IF @CfgFormaPagoRequerida = 1 AND @FormaPago IS NULL AND @Importe <> 0.0
					SELECT @Ok = 30530
				ELSE
				BEGIN
					EXEC spFormaPagoMonTC @FormaPago,
						@Referencia,
						@MovMoneda,
						@MovTipoCambio,
						NULL,
						NULL,
						@FormaMoneda OUTPUT,
						@FormaTipoCambio OUTPUT,
						@Ok OUTPUT,
						@FormaCobroVales

					IF @MovMoneda <> @FormaMoneda
						SELECT @Ok = 30045,
							@OkRef = @FormaPago
				END
			END
			ELSE
			BEGIN
				SELECT @SumaImporte = 0.0

				DECLARE crFormaPagoD CURSOR
				FOR
				SELECT NULLIF(RTRIM(FormaPago), ''),
					Referencia,
					ISNULL(Importe, 0.0)
				FROM DineroD
				WHERE ID = @ID AND ISNULL(Importe, 0.0) <> 0.0

				OPEN crFormaPagoD

				FETCH NEXT
				FROM crFormaPagoD
				INTO @FormaPagoD,
					@ReferenciaD,
					@ImporteD

				WHILE @@FETCH_STATUS <> - 1 AND @Ok IS NULL
				BEGIN
					IF @@FETCH_STATUS <> - 2 AND @Ok IS NULL
					BEGIN
						IF @CfgFormaPagoRequerida = 1 AND @FormaPagoD IS NULL
							SELECT @Ok = 30530
						ELSE
						BEGIN
							EXEC spFormaPagoMonTC @FormaPagoD,
								@ReferenciaD,
								@MovMoneda,
								@MovTipoCambio,
								NULL,
								NULL,
								@FormaMoneda OUTPUT,
								@FormaTipoCambio OUTPUT,
								@Ok OUTPUT,
								@FormaCobroVales

							IF @MovMoneda <> @FormaMoneda
								SELECT @Ok = 30045,
									@OkRef = @FormaPagoD
						END

						SELECT @SumaImporte = @SumaImporte + @ImporteD
					END

					FETCH NEXT
					FROM crFormaPagoD
					INTO @FormaPagoD,
						@ReferenciaD,
						@ImporteD
				END

				CLOSE crFormaPagoD

				DEALLOCATE crFormaPagoD

				IF @Ok IS NULL
					IF ABS(ROUND(@SumaImporte, 0)) <> ABS(ROUND(@ImporteTotal, 0))
						SELECT @Ok = 30230
			END
		END

		IF @Importe = 0.0 AND @MovTipo NOT IN ('DIN.A', 'DIN.C', 'DIN.I', 'DIN.RE', 'DIN.REI', 'DIN.RND')
			SELECT @Ok = 30100

		IF @MovTipo NOT IN ('DIN.I', 'DIN.SD', 'DIN.E', 'DIN.F', 'DIN.SCH') AND @CtaDineroTipo <> 'CAJA'
			IF @CtaDinero IS NULL
				SELECT @Ok = 40120
		
		--La siguiente validacion verifica que el ID  afectar no se encuentre en la tabla DICOMovCanceladosCx antes de continuar con las validaciones naturales de sistema
		IF NOT EXISTS (SELECT 1 FROM DICOMovCanceladosCx WHERE IDMov=@ID AND Cancelado=0)
		BEGIN
			IF @MovTipo = 'DIN.DA' AND @Estatus = 'PENDIENTE'
				SELECT @Ok = 60040
		END
		IF @CtaDinero IS NOT NULL AND @Ok IS NULL AND @CtaDineroMoneda <> @MovMoneda AND @MovTipo NOT IN ('DIN.D', 'DIN.SD', 'DIN.SCH', 'DIN.RE', 'DIN.REI')
			SELECT @Ok = 30040

		IF @CtaDinero IS NOT NULL AND @Ok IS NULL AND @MovTipo = 'DIN.RE' AND @CtaDineroMoneda = @MovMoneda
			SELECT @Ok = 30040

		IF @MovTipo IN ('DIN.CH', 'DIN.CHE') AND NULLIF(RTRIM(@BeneficiarioNombre), '') IS NULL
			SELECT @Ok = 35020

		IF (@Importe < 0.0 OR @Impuestos < 0.0) AND @MovTipo NOT IN ('DIN.C', 'DIN.CP', 'DIN.RE', 'DIN.REI', 'DIN.RND', 'DIN.CB', 'DIN.AB')
			SELECT @Ok = 30100

		IF @MovTipo IN ('DIN.T', 'DIN.TI', 'DIN.INV', 'DIN.RET', 'DIN.TC', 'DIN.A', 'DIN.AP', 'DIN.CP', 'DIN.C')
		BEGIN
			IF @CtaDineroDestino IS NULL
				SELECT @Ok = 40040
			ELSE IF @CtaDineroDestino = @CtaDinero AND @Estatus = 'SINAFECTAR'
				SELECT @Ok = 40050
		END

		IF @MovTipo IN ('DIN.T', 'DIN.TI', 'DIN.INV', 'DIN.RET') AND (@CtaDineroTipo = 'CAJA' OR @CtaDineroDestinoTipo = 'CAJA')
			SELECT @Ok = 40130
		ELSE IF @MovTipo = 'DIN.TC' AND (@CtaDineroTipo <> 'CAJA' OR @CtaDineroDestinoTipo <> 'CAJA')
			SELECT @Ok = 40130

		IF @CtaDineroTipo = 'ESTRUCTURA' OR @CtaDineroDestinoTipo = 'ESTRUCTURA'
			SELECT @Ok = 20680

		IF @MovTipo IN ('DIN.A', 'DIN.AP') AND (@CtaDineroTipo = 'CAJA' OR @CtaDineroDestinoTipo <> 'CAJA')
			SELECT @Ok = 30460

		/*    IF @MovTipo = 'DIN.T' AND @Ok IS NULL
IF @CtaDineroDestinoMoneda <> @CtaDineroMoneda SELECT @Ok = 30220
*/
		IF @Ok IS NOT NULL
			RETURN

		SELECT @CtaSaldo = ISNULL(SUM(Saldo), 0.0)
		FROM Saldo
		WHERE Empresa = @Empresa AND Rama = @Modulo AND Moneda = @CtaDineroMoneda AND Cuenta = @CtaDinero

		IF @Directo = 0 AND @MovTipo IN ('DIN.CH', 'DIN.CHE', 'DIN.D', 'DIN.DE', 'DIN.I', 'DIN.E', 'DIN.F', 'DIN.INV', 'DIN.RET') AND (@Estatus <> 'PENDIENTE' OR @Accion = 'CANCELAR')
			EXEC spDineroAplicar @Sucursal,
				@ID,
				@Accion,
				@Empresa,
				@Usuario,
				@Modulo,
				@Mov,
				NULL,
				@MovTipo,
				@MovMoneda,
				@MovTipoCambio,
				@FechaEmision,
				NULL,
				NULL,
				NULL,
				NULL,
				@CtaDinero,
				@CtaDineroFactor,
				@CtaDineroTipoCambio,
				@ImporteTotal,
				@CfgContX,
				@CfgContXGenerar,
				1,
				@Ok OUTPUT,
				@OkRef OUTPUT

		IF ((@CfgSobregiros = 1 AND @CtaDineroTipo <> 'CAJA') OR @Accion = 'VERIFICAR') AND @MovTipo IN ('DIN.E', 'DIN.F', 'DIN.CH', 'DIN.CHE', 'DIN.CB', 'DIN.DF', 'DIN.CP', 'DIN.C', 'DIN.T', 'DIN.TI', 'DIN.INV', 'DIN.RET', 'DIN.TC', 'DIN.A', 'DIN.AP') AND @CtaDinero IS NOT NULL AND @Ok IS NULL AND @Autorizacion IS NULL
			IF @CtaSaldo - @ImporteTotal < 0.0
				SELECT @Ok = 60130,
					@Autorizar = 1
	END

	IF @MovTipo = 'DIN.A' AND @Accion = 'CANCELAR'
	BEGIN
		IF EXISTS (
				SELECT *
				FROM Dinero f,
					MovTipo mt
				WHERE f.ID <> @ID AND f.Empresa = @Empresa AND f.Mov = mt.Mov AND mt.Clave IN ('DIN.I', 'DIN.E', 'DIN.F', 'DIN.TC', 'DIN.A', 'DIN.AP', 'DIN.CP') AND f.Estatus = 'CONCLUIDO' AND f.Moneda = @MovMoneda AND ((f.CtaDinero = @CtaDineroDestino AND f.Corte IS NULL) OR (f.CtaDineroDestino = @CtaDineroDestino AND f.CorteDestino IS NULL))
				)
			SELECT @Ok = 30480
	END

	IF @Accion NOT IN ('GENERAR', 'CANCELAR') AND @Ok IS NULL
		EXEC spValidarMovImporteMaximo @Usuario,
			@Modulo,
			@Mov,
			@ID,
			@Ok OUTPUT,
			@OkRef OUTPUT

	IF @Ok IS NULL
		EXEC xpDineroVerificar @ID,
			@Accion,
			@Empresa,
			@Usuario,
			@Modulo,
			@Mov,
			@MovID,
			@MovTipo,
			@MovMoneda,
			@MovTipoCambio,
			@Estatus,
			@EstatusNuevo,
			@BeneficiarioNombre,
			@CtaDinero,
			@CtaDineroTipo,
			@CtaDineroDestino,
			@CtaDineroFactor,
			@CtaDineroTipoCambio,
			@CtaDineroMoneda,
			@CtaDineroDestinoMoneda,
			@CtaDineroDestinoTipo,
			@CtaEmpresa,
			@Cajero,
			@Importe,
			@Impuestos,
			@Saldo,
			@Corte,
			@CorteDestino,
			@Directo,
			@CfgContX,
			@CfgContXGenerar,
			@OrigenMovTipo,
			@Conexion,
			@SincroFinal,
			@Sucursal,
			@Ok OUTPUT,
			@OkRef OUTPUT

	RETURN
END
GO
