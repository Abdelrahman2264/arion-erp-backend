SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Carrier (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    ContactName NVARCHAR(150) NULL,
    Phone       NVARCHAR(30)  NULL,
    Email       NVARCHAR(256) NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Carrier_IsActive DEFAULT 1,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_Carrier_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Carrier_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Carrier_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Carrier PRIMARY KEY (Id),
    CONSTRAINT FK_Carrier_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Carrier_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Carrier_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Carrier_Code
    ON dbo.Carrier (Code)
    WHERE IsDeleted = 0;
GO
