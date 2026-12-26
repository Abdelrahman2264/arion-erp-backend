ALTER TABLE dbo.UserAccount
    ADD CONSTRAINT FK_UserAccount_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id);
GO
