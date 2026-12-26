SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RefreshToken (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    SessionId         BIGINT       NOT NULL,
    TokenHash         CHAR(64)     NOT NULL,  -- Hash only; the token is never stored
    IssuedAt          DATETIME2(3) NOT NULL,
    ExpiresAt         DATETIME2(3) NOT NULL,
    UsedAt            DATETIME2(3) NULL,      -- Set on rotation; reuse revokes the session
    RevokedAt         DATETIME2(3) NULL,
    ReplacedByTokenId BIGINT       NULL,      -- Token issued in its place
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_RefreshToken_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt         DATETIME2(3) NULL,

    CONSTRAINT PK_RefreshToken PRIMARY KEY (Id),
    CONSTRAINT FK_RefreshToken_SessionId FOREIGN KEY (SessionId) REFERENCES dbo.Session(Id),
    CONSTRAINT FK_RefreshToken_ReplacedByTokenId FOREIGN KEY (ReplacedByTokenId) REFERENCES dbo.RefreshToken(Id)
);

CREATE UNIQUE INDEX UX_RefreshToken_Hash
    ON dbo.RefreshToken (TokenHash);

CREATE INDEX IX_RefreshToken_Session
    ON dbo.RefreshToken (SessionId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RefreshToken_ReplacedByToken ON dbo.RefreshToken (ReplacedByTokenId) WHERE ReplacedByTokenId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RefreshToken_ExpiresAt ON dbo.RefreshToken (ExpiresAt);
GO
