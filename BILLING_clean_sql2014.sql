/**************************************/
/******     BILLING DB Script    ******/
/******    Type 1 - by Roslaw    ******/
/****** Odin Secure Project 2020 ******/
/**************************************/
USE [BILLING]
GO

/****** Object:  StoredProcedure [dbo].[RF_Cancel]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_Cancel]
	@ItemUID varchar(19),
	@Success int OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	-- Not Complete Function (force to true)
	SET @Success = (SELECT [Status] FROM [dbo].[tbl_CashLog] WHERE [ItemID] = @ItemUID)
	
	IF (@@ERROR <> 0 OR @Success IS NULL)
	BEGIN
		SET @Success = 0
	END
END

GO
/****** Object:  StoredProcedure [dbo].[RF_ChargeBalance]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_ChargeBalance]
	@Login varchar(17),
	@Char varchar(21),
	@ItemID varchar(8),
	@ItemAmount int,
	@Server varchar(21),
	@ItemUID varchar(19),
	@Cost float,
	@DCRate float,
	@Status int OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	-- Complete Function (Roslaw Version)
	DECLARE @TotalAmount float
	DECLARE @CashBalance float
	
	IF (@Login IS NULL OR RTRIM(@Login) = '' OR @Cost IS NULL OR @Cost <= 0 OR 
		@ItemAmount IS NULL OR @ItemAmount <= 0 OR @DCRate IS NULL OR @DCRate < 0 OR @DCRate >= 100 OR 
		@ItemID IS NULL OR RTRIM(@ItemID) = '' OR @Server IS NULL OR RTRIM(@Server) = '' OR @Char IS NULL OR RTRIM(@Char) = '')
	BEGIN
		SET @Status = 0
		RETURN
	END

	SET @CashBalance = (
		SELECT [Cash]
		FROM [dbo].[tbl_UserStatus] WITH (READUNCOMMITTED)
		WHERE [Id] = CONVERT(binary(13), @Login)
		)
		
	SET @TotalAmount = CONVERT(float, (@Cost * @ItemAmount) - (((@Cost * @ItemAmount) / 100) * @DCRate))	
	SET @CashBalance = @CashBalance - @TotalAmount	
	SET @Status = 0
	
	IF (@CashBalance >= 0)
	BEGIN
		SET @Status = 1
		UPDATE [dbo].[tbl_UserStatus] SET [Cash] = @CashBalance WHERE [Id] = CONVERT(binary(13), @Login)
	END
	IF (@@ERROR <> 0)
	BEGIN
		SET @Status = 0
	END
	
	INSERT INTO [dbo].[tbl_CashLog] ([Account], [Char], [ItemID], [Amount], [Server], [ItemUID], [Cost], [Discount], [Status])
    VALUES (CONVERT(binary(13), @Login), @Char, @ItemID, @ItemAmount, @Server, @ItemUID, @Cost, @DCRate, @Status)
END

GO
/****** Object:  StoredProcedure [dbo].[RF_CheckAccountStatus]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_CheckAccountStatus]
	@Login varchar(13),
	@Status int OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	-- Complete Function (Roslaw Version)
	DECLARE @Serial int
	DECLARE @PremDay int
	DECLARE @StartDt datetime
	DECLARE @EndDt datetime
	
	SELECT @Serial = [Serial], @StartDt = [DTStartPrem], @EndDt = [DTEndPrem] 
	FROM [dbo].[tbl_UserStatus] WITH (READUNCOMMITTED) 
	WHERE [Id] = CONVERT(binary(13), @Login)
	
	IF (@@ERROR <> 0 OR @Serial < 1 OR @Serial IS NULL)
	BEGIN
		SET @Status = 0
		RETURN
	END
	
	SET @Status = 1
	SET @PremDay = 0
	
	IF (@StartDt <= GETDATE() AND @EndDt >= GETDATE())
	BEGIN
		SET @Status = 2
		SET @PremDay = DATEDIFF(dd, GETDATE(), @EndDt)
	END
	
	UPDATE [dbo].[tbl_UserStatus] SET [Status] = @Status, [PremiDay] = @PremDay WHERE [Serial] = @Serial
END

GO
/****** Object:  StoredProcedure [dbo].[RF_CheckBalance]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_CheckBalance]
	@Login varchar(13),
	@Balance float OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	-- Complete Function (Roslaw Version)
	SET @Balance = (
		SELECT [Cash]
		FROM [dbo].[tbl_UserStatus] WITH (READUNCOMMITTED)
		WHERE [Id] = CONVERT(binary(13), @Login)
		)

	IF (@@ERROR <> 0 OR @Balance IS NULL)
	BEGIN
		SET @Balance = 0
	END
END

GO
/****** Object:  StoredProcedure [dbo].[RF_CheckDayBilling]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_CheckDayBilling]
	@Login varchar(13),
	@Days float OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	-- Complete Function (Roslaw Version)
	SET @Days = (
		SELECT [PremiDay]
		FROM [dbo].[tbl_UserStatus] WITH (READUNCOMMITTED)
		WHERE [Id] = CONVERT(binary(13), @Login)
		)

	IF (@@ERROR <> 0 OR @Days IS NULL)
	BEGIN
		SET @Days = 0
	END
END

GO
/****** Object:  StoredProcedure [dbo].[RF_CheckItemPrice]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_CheckItemPrice]
	@Server varchar(21),
	@ItemID varchar(8),
	@Result float OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	-- Complete Function (Roslaw Version)
	IF (@Server IS NULL OR RTRIM(@Server) = '' OR @ItemID IS NULL OR RTRIM(@ItemID) = '')
	BEGIN
		SET @Result = 0
		RETURN
	END
	
	SET @Result = (SELECT [Price] FROM [dbo].[tbl_CashList] WHERE [ItemID] = @ItemID AND [Server] = @Server)
	
	IF (@@ERROR <> 0 OR @Result IS NULL)
	BEGIN
		SET @Result = 0
	END
END

GO
/****** Object:  StoredProcedure [dbo].[RF_GetCashPrem]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_GetCashPrem]
	@Login varchar(13),
	@Times int,
	@Cash float
AS
BEGIN
	SET NOCOUNT ON;
	-- Complete Function (Roslaw Version) Rev 1.0 Dev-Corp Report
	DECLARE @Serial int
	DECLARE @PremDay int
	DECLARE @CurDate datetime
	DECLARE @EndDate datetime
	DECLARE @PlusDate datetime
	
	SELECT @Serial = [Serial], @CurDate = [DTStartPrem], @EndDate = [DTEndPrem] FROM [dbo].[tbl_UserStatus] WHERE [Id] = CONVERT(binary(13), @Login)
		
	IF (@Serial < 1 OR @Serial IS NULL)
	BEGIN
		SET @PlusDate = DATEADD(dd, @Times, GETDATE())
		SET @PremDay = DATEDIFF(dd, GETDATE(), @PlusDate)
		INSERT INTO [dbo].[tbl_UserStatus] ([Id], [Status], [DTStartPrem], [DTEndPrem], [Cash], [PremiDay])
		VALUES (CONVERT(binary(13), @Login), 2, GETDATE(), @PlusDate, @Cash, @PremDay)
		RETURN
	END
	
	IF (@CurDate IS NULL OR @EndDate IS NULL OR @EndDate < GETDATE())
	BEGIN
		SET @PlusDate = DATEADD(dd, @Times, GETDATE())
		SET @PremDay = DATEDIFF(dd, GETDATE(), @PlusDate)
		UPDATE [dbo].[tbl_UserStatus] SET [Status] = 2, [Cash] = [Cash]+@Cash, [DTStartPrem] = GETDATE(), [DTEndPrem] = @PlusDate, [PremiDay] = @PremDay WHERE [Serial] = @Serial
		RETURN
	END
	
	-- Calculating Remaining Days and add Days of Premium Service
	SET @PlusDate = DATEADD(dd, @Times, @EndDate)
	SET @PremDay = DATEDIFF(dd, GETDATE(), @PlusDate)
	UPDATE [dbo].[tbl_UserStatus] SET [Status] = 2, [Cash] = [Cash]+@Cash, [DTStartPrem] = @CurDate, [DTEndPrem] = @PlusDate, [PremiDay] = @PremDay WHERE [Serial] = @Serial
END

GO
/****** Object:  StoredProcedure [dbo].[RF_PaymentCash]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[RF_PaymentCash]
	@Inv_ID bigint,
	@Price float
AS
BEGIN
	SET NOCOUNT ON;
	/* Not Complete Function (Roslaw Experimental)
	DECLARE @Aggree bit
	DECLARE @PayID bigint
	DECLARE @Login binary(13)

	SELECT @Login = [UserID], @PayID = [PayID], @Aggree = [Accept] FROM [dbo].[tbl_PayLog] WHERE [PayID] = @Inv_ID
	SET @Status = 'A'
	
	IF (@Aggree = CONVERT(bit, 0) AND @PayID > 0)
	BEGIN
		UPDATE [dbo].[tbl_UserStatus] SET [Cash] = ([Cash] + (@Price * 100)) WHERE [Id] = @Login
		UPDATE [dbo].[tbl_PayLog] SET [Accept] = CONVERT(bit, 1), [Sum] = @mon WHERE [PayID] = @Inv_ID
		SET @rw = 'T'
		RETURN
	END
	IF (@p IS NULL)
	BEGIN
		SET @rw = 'F'
		RETURN
	END
	IF (@a IS NULL AND @p <> NULL)
	BEGIN
		SET @rw = 'C'
		RETURN
	END
	*/
END

GO
/****** Object:  StoredProcedure [dbo].[RF_PING]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RF_PING]
	@Success int OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	-- Not Complete Function (force to true)
	IF NOT EXISTS(SELECT [OBJECT_ID] FROM [sys].[tables] WHERE [name] = 'tbl_UserStatus')
	BEGIN
		SET @Success = 0
		RETURN
	END
	
	SET @Success = 1
END

GO
/****** Object:  Table [dbo].[tbl_cashList]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[tbl_cashList](
	[id] [varchar](20) NOT NULL,
	[name] [varchar](50) NOT NULL,
	[cost] [int] NOT NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[tbl_CashLog]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[tbl_CashLog](
	[Serial] [int] IDENTITY(1,1) NOT NULL,
	[Account] [binary](17) NOT NULL,
	[Char] [varchar](21) NOT NULL,
	[ItemID] [varchar](8) NOT NULL,
	[Amount] [int] NOT NULL,
	[Server] [varchar](21) NOT NULL,
	[ItemUID] [varchar](19) NOT NULL,
	[Cost] [float] NOT NULL,
	[Discount] [float] NOT NULL,
	[Status] [int] NOT NULL,
 CONSTRAINT [PK_tbl_CashLog] PRIMARY KEY CLUSTERED 
(
	[Serial] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[tbl_PayLog]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[tbl_PayLog](
	[PayID] [bigint] NOT NULL,
	[UserID] [binary](13) NOT NULL,
	[Price] [float] NOT NULL,
	[PremiDay] [int] NOT NULL,
	[Accept] [bit] NOT NULL,
	[PayTime] [datetime] NOT NULL,
	[CheckSum] [binary](4) NOT NULL,
 CONSTRAINT [PK_tbl_PayLog] PRIMARY KEY CLUSTERED 
(
	[PayID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[tbl_UserStatus]    Script Date: 25.04.2020 01:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[tbl_UserStatus](
	[Serial] [int] IDENTITY(1,1) NOT NULL,
	[Id] [binary](13) NOT NULL,
	[Status] [int] NOT NULL,
	[DTStartPrem] [datetime] NULL,
	[DTEndPrem] [datetime] NULL,
	[Cash] [float] NOT NULL,
	[PremiDay] [int] NOT NULL,
 CONSTRAINT [PK_tbl_UserStatus] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
ALTER TABLE [dbo].[tbl_PayLog] ADD  CONSTRAINT [DF_tbl_PayLog_Accept]  DEFAULT ((0)) FOR [Accept]
GO
ALTER TABLE [dbo].[tbl_PayLog] ADD  CONSTRAINT [DF_tbl_PayLog_PayTime]  DEFAULT (getdate()) FOR [PayTime]
GO
ALTER TABLE [dbo].[tbl_PayLog] ADD  CONSTRAINT [DF_tbl_PayLog_CheckSum]  DEFAULT (0xFFFFFFFF) FOR [CheckSum]
GO
ALTER TABLE [dbo].[tbl_UserStatus] ADD  CONSTRAINT [DF_tbl_UserStatus_Cash]  DEFAULT ((0)) FOR [Cash]
GO
ALTER TABLE [dbo].[tbl_UserStatus] ADD  CONSTRAINT [DF_tbl_UserStatus_Actmonths]  DEFAULT ((0)) FOR [PremiDay]
GO
USE [master]
GO
ALTER DATABASE [BILLING] SET  READ_WRITE 
GO
