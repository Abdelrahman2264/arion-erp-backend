SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Driver (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    CarrierId     BIGINT        NOT NULL,
    FullName      NVARCHAR(150) NOT NULL,
    Phone         NVARCHAR(30)  NULL,
    LicenseNumber NVARCHAR(30)  NULL,
    IsActive      BIT           NOT NULL CONSTRAINT DF_Driver_IsActive DEFAULT 1,
    IsSimulated   BIT           NOT NULL CONSTRAINT DF_Driver_IsSimulated DEFAULT 0,
    IsDeleted     BIT           NOT NULL CONSTRAINT DF_Driver_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_Driver_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT        NOT NULL,
    UpdatedAt     DATETIME2(3)  NULL,
    UpdatedById   BIGINT        NULL,
    RowVersion    ROWVERSION    NOT NULL,
    DeletedAt     DATETIME2(3)  NULL,
    DeletedById   BIGINT        NULL,

    CONSTRAINT PK_Driver PRIMARY KEY (Id),
    CONSTRAINT FK_Driver_CarrierId FOREIGN KEY (CarrierId) REFERENCES dbo.Carrier(Id),
    CONSTRAINT FK_Driver_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Driver_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Driver_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Driver_Carrier ON dbo.Driver (CarrierId);
CREATE NONCLUSTERED INDEX IX_Driver_LicenseNumber ON dbo.Driver (LicenseNumber);
GO
