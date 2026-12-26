SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: only attempts with Outcome = 'Delivered' may have a proof
CREATE TABLE dbo.ProofOfDelivery (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    DeliveryAttemptId BIGINT        NOT NULL,
    ReceiverName      NVARCHAR(150) NOT NULL,
    ReceivedAt        DATETIME2(3)  NOT NULL,
    Notes             NVARCHAR(500) NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_ProofOfDelivery_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_ProofOfDelivery_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_ProofOfDelivery PRIMARY KEY (Id),
    CONSTRAINT FK_ProofOfDelivery_DeliveryAttemptId FOREIGN KEY (DeliveryAttemptId) REFERENCES dbo.DeliveryAttempt(Id),
    CONSTRAINT FK_ProofOfDelivery_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProofOfDelivery_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProofOfDelivery_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ProofOfDelivery
    ON dbo.ProofOfDelivery (DeliveryAttemptId)
    WHERE IsDeleted = 0;
GO
