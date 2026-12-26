SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierScore (
    Id                        BIGINT       NOT NULL IDENTITY(1,1),
    SupplierId                BIGINT       NOT NULL,
    PeriodStart               DATE         NOT NULL,
    PeriodEnd                 DATE         NOT NULL,
    OnTimeDeliveryRatePercent DECIMAL(5,2) NOT NULL,
    QualityPassRatePercent    DECIMAL(5,2) NOT NULL,
    ReceiptsCount             INT          NOT NULL,
    HighRiskLotCount          INT          NOT NULL,
    CompositeScore            DECIMAL(5,2) NULL,
    CalculatedAt              DATETIME2(3) NOT NULL,
    IsDeleted                 BIT          NOT NULL CONSTRAINT DF_SupplierScore_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3) NOT NULL CONSTRAINT DF_SupplierScore_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT       NOT NULL,
    UpdatedAt                 DATETIME2(3) NULL,
    UpdatedById               BIGINT       NULL,
    RowVersion                ROWVERSION   NOT NULL,
    DeletedAt                 DATETIME2(3) NULL,
    DeletedById               BIGINT       NULL,

    CONSTRAINT PK_SupplierScore PRIMARY KEY (Id),
    CONSTRAINT CK_SupplierScore_OnTimeDeliveryRatePercent CHECK (OnTimeDeliveryRatePercent BETWEEN 0 AND 100),
    CONSTRAINT CK_SupplierScore_QualityPassRatePercent CHECK (QualityPassRatePercent BETWEEN 0 AND 100),
    CONSTRAINT FK_SupplierScore_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierScore_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierScore_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierScore_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierScore_SupplierId_PeriodStart_PeriodEnd
    ON dbo.SupplierScore (SupplierId, PeriodStart, PeriodEnd)
    WHERE IsDeleted = 0;
GO
