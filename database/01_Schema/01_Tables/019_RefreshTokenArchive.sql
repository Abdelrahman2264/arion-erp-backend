SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RefreshTokenArchive (
    Id                BIGINT       NOT NULL,
    SessionId         BIGINT       NOT NULL,
    TokenHash         CHAR(64)     NOT NULL,
    IssuedAt          DATETIME2(3) NOT NULL,
    ExpiresAt         DATETIME2(3) NOT NULL,
    UsedAt            DATETIME2(3) NULL,
    RevokedAt         DATETIME2(3) NULL,
    ReplacedByTokenId BIGINT       NULL,
    CreatedAt         DATETIME2(3) NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    ArchivedAt        DATETIME2(3) NOT NULL,

    CONSTRAINT PK_RefreshTokenArchive PRIMARY KEY(Id)
);
GO
