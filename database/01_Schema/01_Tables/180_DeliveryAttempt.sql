SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DeliveryAttempt (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    DeliveryOrderId  BIGINT        NOT NULL,
    AttemptNo        INT           NOT NULL,
    AttemptDate      DATETIME2(3)  NOT NULL,
    Outcome          NVARCHAR(9)   NOT NULL,
    FailureReasonId  BIGINT        NULL,
    FailureNotes     NVARCHAR(500) NULL,
    ProposedActionId BIGINT        NULL,  -- Officer's proposal: Reschedule or ReturnToWarehouse
    ActionTakenId    BIGINT        NULL,  -- Manager's decision via approval
    NewScheduledDate DATE          NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_DeliveryAttempt_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_DeliveryAttempt_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_DeliveryAttempt PRIMARY KEY (Id),
    CONSTRAINT CK_DeliveryAttempt_Outcome CHECK (Outcome IN ('Delivered','Failed')),
    CONSTRAINT FK_DeliveryAttempt_DeliveryOrderId FOREIGN KEY (DeliveryOrderId) REFERENCES dbo.DeliveryOrder(Id),
    CONSTRAINT FK_DeliveryAttempt_FailureReasonId FOREIGN KEY (FailureReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_DeliveryAttempt_ProposedActionId FOREIGN KEY (ProposedActionId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_DeliveryAttempt_ActionTakenId FOREIGN KEY (ActionTakenId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_DeliveryAttempt_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryAttempt_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryAttempt_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_DeliveryAttempt
    ON dbo.DeliveryAttempt (DeliveryOrderId, AttemptNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DeliveryAttempt_FailureReason ON dbo.DeliveryAttempt (FailureReasonId) WHERE FailureReasonId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryAttempt_ProposedAction ON dbo.DeliveryAttempt (ProposedActionId) WHERE ProposedActionId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryAttempt_ActionTaken ON dbo.DeliveryAttempt (ActionTakenId) WHERE ActionTakenId IS NOT NULL;
GO
