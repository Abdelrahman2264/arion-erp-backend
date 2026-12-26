SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.WithholdingCertificate (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    PaymentId            BIGINT        NOT NULL,
    WithholdingTaxCodeId BIGINT        NOT NULL,
    Direction            NVARCHAR(8)   NOT NULL,
    CertificateNumber    NVARCHAR(50)  NOT NULL,
    CertificateDate      DATE          NOT NULL,
    BaseAmount           DECIMAL(18,2) NOT NULL,
    WithheldAmount       DECIMAL(18,2) NOT NULL,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_WithholdingCertificate_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_WithholdingCertificate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_WithholdingCertificate PRIMARY KEY (Id),
    CONSTRAINT CK_WithholdingCertificate_Direction CHECK (Direction IN ('Customer','Supplier')),
    CONSTRAINT FK_WithholdingCertificate_PaymentId FOREIGN KEY (PaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_WithholdingCertificate_WithholdingTaxCodeId FOREIGN KEY (WithholdingTaxCodeId) REFERENCES dbo.WithholdingTaxCode(Id),
    CONSTRAINT FK_WithholdingCertificate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_WithholdingCertificate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_WithholdingCertificate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Withholding_Certificate
    ON dbo.WithholdingCertificate (WithholdingTaxCodeId, CertificateNumber)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_WithholdingCertificate_Payment ON dbo.WithholdingCertificate (PaymentId);
GO
