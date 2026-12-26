SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Payslip (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    PayrollLineId BIGINT       NOT NULL,
    PayslipNumber NVARCHAR(30) NOT NULL,  -- Never reused
    GeneratedAt   DATETIME2(3) NOT NULL,
    AttachmentId  BIGINT       NULL,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_Payslip_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_Payslip_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_Payslip PRIMARY KEY (Id),
    CONSTRAINT FK_Payslip_PayrollLineId FOREIGN KEY (PayrollLineId) REFERENCES dbo.PayrollLine(Id),
    CONSTRAINT FK_Payslip_AttachmentId FOREIGN KEY (AttachmentId) REFERENCES dbo.Attachment(Id),
    CONSTRAINT FK_Payslip_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Payslip_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Payslip_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Payslip_Line
    ON dbo.Payslip (PayrollLineId)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_Payslip_Number
    ON dbo.Payslip (PayslipNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Payslip_Attachment ON dbo.Payslip (AttachmentId) WHERE AttachmentId IS NOT NULL;
GO
