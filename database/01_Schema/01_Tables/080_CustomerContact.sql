SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CustomerContact (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    CustomerCompanyId BIGINT        NOT NULL,
    FullName          NVARCHAR(150) NOT NULL,
    JobTitle          NVARCHAR(100) NULL,
    Email             NVARCHAR(256) NULL,
    Phone             NVARCHAR(30)  NULL,
    IsPrimary         BIT           NOT NULL,
    IsActive          BIT           NOT NULL CONSTRAINT DF_CustomerContact_IsActive DEFAULT 1,
    IsSimulated       BIT           NOT NULL CONSTRAINT DF_CustomerContact_IsSimulated DEFAULT 0,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_CustomerContact_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_CustomerContact_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_CustomerContact PRIMARY KEY (Id),
    CONSTRAINT FK_CustomerContact_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_CustomerContact_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerContact_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerContact_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CustomerContact_CustomerCompany ON dbo.CustomerContact (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_CustomerContact_Email ON dbo.CustomerContact (Email);
CREATE NONCLUSTERED INDEX IX_CustomerContact_FullName ON dbo.CustomerContact (FullName);
GO
