SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Vehicle (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    CarrierId     BIGINT        NOT NULL,
    VehicleTypeId BIGINT        NOT NULL,
    PlateNumber   NVARCHAR(20)  NOT NULL,
    CapacityNotes NVARCHAR(100) NULL,
    IsActive      BIT           NOT NULL CONSTRAINT DF_Vehicle_IsActive DEFAULT 1,
    IsSimulated   BIT           NOT NULL CONSTRAINT DF_Vehicle_IsSimulated DEFAULT 0,
    IsDeleted     BIT           NOT NULL CONSTRAINT DF_Vehicle_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_Vehicle_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT        NOT NULL,
    UpdatedAt     DATETIME2(3)  NULL,
    UpdatedById   BIGINT        NULL,
    RowVersion    ROWVERSION    NOT NULL,
    DeletedAt     DATETIME2(3)  NULL,
    DeletedById   BIGINT        NULL,

    CONSTRAINT PK_Vehicle PRIMARY KEY (Id),
    CONSTRAINT FK_Vehicle_CarrierId FOREIGN KEY (CarrierId) REFERENCES dbo.Carrier(Id),
    CONSTRAINT FK_Vehicle_VehicleTypeId FOREIGN KEY (VehicleTypeId) REFERENCES dbo.VehicleType(Id),
    CONSTRAINT FK_Vehicle_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Vehicle_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Vehicle_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Vehicle_PlateNumber
    ON dbo.Vehicle (PlateNumber)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Vehicle_Carrier ON dbo.Vehicle (CarrierId);
CREATE NONCLUSTERED INDEX IX_Vehicle_VehicleType ON dbo.Vehicle (VehicleTypeId);
GO
