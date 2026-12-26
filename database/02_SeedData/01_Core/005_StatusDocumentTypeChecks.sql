SET NOCOUNT ON;

-- 6. CK_<Table>_StatusDocumentTypeId on every status table
--    Pins StatusDocumentTypeId to the table's own DocumentType id (the composite
--    FK to StatusDefinition then guarantees the status belongs to that type).
--    Needs the ids from section 2, which is why it lives here and not in 001.
--    One explicit block per table (no loop). Each block: looks up its own id,
--    stops with an error if the DocumentType is missing, drops the constraint
--    only if it holds a different id, then adds it if absent. WITH CHECK
--    validates existing rows. A CHECK cannot contain a subquery, so the id is
--    written into the statement with EXEC.
-- -----------------------------------------------------------------------------
DECLARE @DocId BIGINT, @Sql NVARCHAR(500);

-- CustomerCompany
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'CustomerCompany' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType CustomerCompany not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.CustomerCompany') AND name = N'CK_CustomerCompany_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.CustomerCompany DROP CONSTRAINT CK_CustomerCompany_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.CustomerCompany') AND name = N'CK_CustomerCompany_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.CustomerCompany WITH CHECK ADD CONSTRAINT CK_CustomerCompany_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Lead
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Lead' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Lead not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Lead') AND name = N'CK_Lead_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Lead DROP CONSTRAINT CK_Lead_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Lead') AND name = N'CK_Lead_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Lead WITH CHECK ADD CONSTRAINT CK_Lead_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Opportunity
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Opportunity' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Opportunity not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Opportunity') AND name = N'CK_Opportunity_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Opportunity DROP CONSTRAINT CK_Opportunity_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Opportunity') AND name = N'CK_Opportunity_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Opportunity WITH CHECK ADD CONSTRAINT CK_Opportunity_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Quotation
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Quotation' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Quotation not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Quotation') AND name = N'CK_Quotation_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Quotation DROP CONSTRAINT CK_Quotation_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Quotation') AND name = N'CK_Quotation_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Quotation WITH CHECK ADD CONSTRAINT CK_Quotation_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SalesOrder
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SalesOrder' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SalesOrder not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SalesOrder') AND name = N'CK_SalesOrder_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SalesOrder DROP CONSTRAINT CK_SalesOrder_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SalesOrder') AND name = N'CK_SalesOrder_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SalesOrder WITH CHECK ADD CONSTRAINT CK_SalesOrder_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- OrderChangeRequest
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'OrderChangeRequest' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType OrderChangeRequest not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.OrderChangeRequest') AND name = N'CK_OrderChangeRequest_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.OrderChangeRequest DROP CONSTRAINT CK_OrderChangeRequest_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.OrderChangeRequest') AND name = N'CK_OrderChangeRequest_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.OrderChangeRequest WITH CHECK ADD CONSTRAINT CK_OrderChangeRequest_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PlanningRun
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PlanningRun' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PlanningRun not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PlanningRun') AND name = N'CK_PlanningRun_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PlanningRun DROP CONSTRAINT CK_PlanningRun_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PlanningRun') AND name = N'CK_PlanningRun_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PlanningRun WITH CHECK ADD CONSTRAINT CK_PlanningRun_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PurchaseSuggestion
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PurchaseSuggestion' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PurchaseSuggestion not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseSuggestion') AND name = N'CK_PurchaseSuggestion_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PurchaseSuggestion DROP CONSTRAINT CK_PurchaseSuggestion_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseSuggestion') AND name = N'CK_PurchaseSuggestion_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PurchaseSuggestion WITH CHECK ADD CONSTRAINT CK_PurchaseSuggestion_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PurchaseRequirement
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PurchaseRequirement' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PurchaseRequirement not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseRequirement') AND name = N'CK_PurchaseRequirement_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PurchaseRequirement DROP CONSTRAINT CK_PurchaseRequirement_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseRequirement') AND name = N'CK_PurchaseRequirement_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PurchaseRequirement WITH CHECK ADD CONSTRAINT CK_PurchaseRequirement_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PurchaseRequisition
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PurchaseRequisition' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PurchaseRequisition not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseRequisition') AND name = N'CK_PurchaseRequisition_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PurchaseRequisition DROP CONSTRAINT CK_PurchaseRequisition_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseRequisition') AND name = N'CK_PurchaseRequisition_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PurchaseRequisition WITH CHECK ADD CONSTRAINT CK_PurchaseRequisition_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PurchaseOrder
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PurchaseOrder' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PurchaseOrder not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseOrder') AND name = N'CK_PurchaseOrder_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PurchaseOrder DROP CONSTRAINT CK_PurchaseOrder_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PurchaseOrder') AND name = N'CK_PurchaseOrder_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PurchaseOrder WITH CHECK ADD CONSTRAINT CK_PurchaseOrder_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PoShipment
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PoShipment' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PoShipment not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PoShipment') AND name = N'CK_PoShipment_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PoShipment DROP CONSTRAINT CK_PoShipment_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PoShipment') AND name = N'CK_PoShipment_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PoShipment WITH CHECK ADD CONSTRAINT CK_PoShipment_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SupplierReturn
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SupplierReturn' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SupplierReturn not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SupplierReturn') AND name = N'CK_SupplierReturn_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SupplierReturn DROP CONSTRAINT CK_SupplierReturn_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SupplierReturn') AND name = N'CK_SupplierReturn_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SupplierReturn WITH CHECK ADD CONSTRAINT CK_SupplierReturn_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- GoodsReceipt
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'GoodsReceipt' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType GoodsReceipt not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.GoodsReceipt') AND name = N'CK_GoodsReceipt_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.GoodsReceipt DROP CONSTRAINT CK_GoodsReceipt_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.GoodsReceipt') AND name = N'CK_GoodsReceipt_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.GoodsReceipt WITH CHECK ADD CONSTRAINT CK_GoodsReceipt_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Reservation
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Reservation' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Reservation not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Reservation') AND name = N'CK_Reservation_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Reservation DROP CONSTRAINT CK_Reservation_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Reservation') AND name = N'CK_Reservation_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Reservation WITH CHECK ADD CONSTRAINT CK_Reservation_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- StockIssue
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'StockIssue' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType StockIssue not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.StockIssue') AND name = N'CK_StockIssue_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.StockIssue DROP CONSTRAINT CK_StockIssue_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.StockIssue') AND name = N'CK_StockIssue_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.StockIssue WITH CHECK ADD CONSTRAINT CK_StockIssue_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- FinishedGoodsReceipt
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'FinishedGoodsReceipt' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType FinishedGoodsReceipt not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.FinishedGoodsReceipt') AND name = N'CK_FinishedGoodsReceipt_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.FinishedGoodsReceipt DROP CONSTRAINT CK_FinishedGoodsReceipt_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.FinishedGoodsReceipt') AND name = N'CK_FinishedGoodsReceipt_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.FinishedGoodsReceipt WITH CHECK ADD CONSTRAINT CK_FinishedGoodsReceipt_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- StockTransfer
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'StockTransfer' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType StockTransfer not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.StockTransfer') AND name = N'CK_StockTransfer_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.StockTransfer DROP CONSTRAINT CK_StockTransfer_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.StockTransfer') AND name = N'CK_StockTransfer_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.StockTransfer WITH CHECK ADD CONSTRAINT CK_StockTransfer_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- StockCount
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'StockCount' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType StockCount not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.StockCount') AND name = N'CK_StockCount_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.StockCount DROP CONSTRAINT CK_StockCount_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.StockCount') AND name = N'CK_StockCount_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.StockCount WITH CHECK ADD CONSTRAINT CK_StockCount_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- StockAdjustment
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'StockAdjustment' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType StockAdjustment not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.StockAdjustment') AND name = N'CK_StockAdjustment_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.StockAdjustment DROP CONSTRAINT CK_StockAdjustment_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.StockAdjustment') AND name = N'CK_StockAdjustment_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.StockAdjustment WITH CHECK ADD CONSTRAINT CK_StockAdjustment_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- QuarantineCase
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'QuarantineCase' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType QuarantineCase not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.QuarantineCase') AND name = N'CK_QuarantineCase_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.QuarantineCase DROP CONSTRAINT CK_QuarantineCase_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.QuarantineCase') AND name = N'CK_QuarantineCase_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.QuarantineCase WITH CHECK ADD CONSTRAINT CK_QuarantineCase_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ReturnReceipt
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ReturnReceipt' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ReturnReceipt not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ReturnReceipt') AND name = N'CK_ReturnReceipt_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ReturnReceipt DROP CONSTRAINT CK_ReturnReceipt_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ReturnReceipt') AND name = N'CK_ReturnReceipt_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ReturnReceipt WITH CHECK ADD CONSTRAINT CK_ReturnReceipt_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Bom
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Bom' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Bom not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Bom') AND name = N'CK_Bom_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Bom DROP CONSTRAINT CK_Bom_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Bom') AND name = N'CK_Bom_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Bom WITH CHECK ADD CONSTRAINT CK_Bom_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ProductionOrder
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ProductionOrder' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ProductionOrder not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ProductionOrder') AND name = N'CK_ProductionOrder_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ProductionOrder DROP CONSTRAINT CK_ProductionOrder_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ProductionOrder') AND name = N'CK_ProductionOrder_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ProductionOrder WITH CHECK ADD CONSTRAINT CK_ProductionOrder_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ProductionBatch
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ProductionBatch' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ProductionBatch not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ProductionBatch') AND name = N'CK_ProductionBatch_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ProductionBatch DROP CONSTRAINT CK_ProductionBatch_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ProductionBatch') AND name = N'CK_ProductionBatch_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ProductionBatch WITH CHECK ADD CONSTRAINT CK_ProductionBatch_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Unit
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Unit' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Unit not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Unit') AND name = N'CK_Unit_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Unit DROP CONSTRAINT CK_Unit_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Unit') AND name = N'CK_Unit_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Unit WITH CHECK ADD CONSTRAINT CK_Unit_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- AssemblyIssue
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'AssemblyIssue' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType AssemblyIssue not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.AssemblyIssue') AND name = N'CK_AssemblyIssue_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.AssemblyIssue DROP CONSTRAINT CK_AssemblyIssue_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.AssemblyIssue') AND name = N'CK_AssemblyIssue_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.AssemblyIssue WITH CHECK ADD CONSTRAINT CK_AssemblyIssue_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Inspection
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Inspection' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Inspection not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Inspection') AND name = N'CK_Inspection_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Inspection DROP CONSTRAINT CK_Inspection_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Inspection') AND name = N'CK_Inspection_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Inspection WITH CHECK ADD CONSTRAINT CK_Inspection_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- NonConformanceReport
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'NonConformanceReport' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType NonConformanceReport not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.NonConformanceReport') AND name = N'CK_NonConformanceReport_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.NonConformanceReport DROP CONSTRAINT CK_NonConformanceReport_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.NonConformanceReport') AND name = N'CK_NonConformanceReport_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.NonConformanceReport WITH CHECK ADD CONSTRAINT CK_NonConformanceReport_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PickList
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PickList' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PickList not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PickList') AND name = N'CK_PickList_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PickList DROP CONSTRAINT CK_PickList_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PickList') AND name = N'CK_PickList_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PickList WITH CHECK ADD CONSTRAINT CK_PickList_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- DeliveryOrder
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'DeliveryOrder' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType DeliveryOrder not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.DeliveryOrder') AND name = N'CK_DeliveryOrder_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.DeliveryOrder DROP CONSTRAINT CK_DeliveryOrder_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.DeliveryOrder') AND name = N'CK_DeliveryOrder_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.DeliveryOrder WITH CHECK ADD CONSTRAINT CK_DeliveryOrder_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ReturnShipment
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ReturnShipment' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ReturnShipment not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ReturnShipment') AND name = N'CK_ReturnShipment_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ReturnShipment DROP CONSTRAINT CK_ReturnShipment_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ReturnShipment') AND name = N'CK_ReturnShipment_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ReturnShipment WITH CHECK ADD CONSTRAINT CK_ReturnShipment_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Ticket
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Ticket' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Ticket not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Ticket') AND name = N'CK_Ticket_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Ticket DROP CONSTRAINT CK_Ticket_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Ticket') AND name = N'CK_Ticket_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Ticket WITH CHECK ADD CONSTRAINT CK_Ticket_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SparePartRequest
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SparePartRequest' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SparePartRequest not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SparePartRequest') AND name = N'CK_SparePartRequest_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SparePartRequest DROP CONSTRAINT CK_SparePartRequest_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SparePartRequest') AND name = N'CK_SparePartRequest_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SparePartRequest WITH CHECK ADD CONSTRAINT CK_SparePartRequest_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- CustomerReturn
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'CustomerReturn' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType CustomerReturn not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.CustomerReturn') AND name = N'CK_CustomerReturn_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.CustomerReturn DROP CONSTRAINT CK_CustomerReturn_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.CustomerReturn') AND name = N'CK_CustomerReturn_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.CustomerReturn WITH CHECK ADD CONSTRAINT CK_CustomerReturn_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SalesInvoice
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SalesInvoice' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SalesInvoice not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SalesInvoice') AND name = N'CK_SalesInvoice_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SalesInvoice DROP CONSTRAINT CK_SalesInvoice_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SalesInvoice') AND name = N'CK_SalesInvoice_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SalesInvoice WITH CHECK ADD CONSTRAINT CK_SalesInvoice_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SupplierInvoice
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SupplierInvoice' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SupplierInvoice not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SupplierInvoice') AND name = N'CK_SupplierInvoice_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SupplierInvoice DROP CONSTRAINT CK_SupplierInvoice_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SupplierInvoice') AND name = N'CK_SupplierInvoice_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SupplierInvoice WITH CHECK ADD CONSTRAINT CK_SupplierInvoice_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Payment
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Payment' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Payment not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Payment') AND name = N'CK_Payment_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Payment DROP CONSTRAINT CK_Payment_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Payment') AND name = N'CK_Payment_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Payment WITH CHECK ADD CONSTRAINT CK_Payment_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- FiscalPeriod
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'FiscalPeriod' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType FiscalPeriod not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.FiscalPeriod') AND name = N'CK_FiscalPeriod_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.FiscalPeriod DROP CONSTRAINT CK_FiscalPeriod_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.FiscalPeriod') AND name = N'CK_FiscalPeriod_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.FiscalPeriod WITH CHECK ADD CONSTRAINT CK_FiscalPeriod_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PeriodClosing
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PeriodClosing' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PeriodClosing not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PeriodClosing') AND name = N'CK_PeriodClosing_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PeriodClosing DROP CONSTRAINT CK_PeriodClosing_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PeriodClosing') AND name = N'CK_PeriodClosing_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PeriodClosing WITH CHECK ADD CONSTRAINT CK_PeriodClosing_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Budget
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Budget' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Budget not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Budget') AND name = N'CK_Budget_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Budget DROP CONSTRAINT CK_Budget_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Budget') AND name = N'CK_Budget_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Budget WITH CHECK ADD CONSTRAINT CK_Budget_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- RevaluationRun
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'RevaluationRun' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType RevaluationRun not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.RevaluationRun') AND name = N'CK_RevaluationRun_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.RevaluationRun DROP CONSTRAINT CK_RevaluationRun_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.RevaluationRun') AND name = N'CK_RevaluationRun_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.RevaluationRun WITH CHECK ADD CONSTRAINT CK_RevaluationRun_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- BankStatement
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'BankStatement' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType BankStatement not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.BankStatement') AND name = N'CK_BankStatement_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.BankStatement DROP CONSTRAINT CK_BankStatement_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.BankStatement') AND name = N'CK_BankStatement_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.BankStatement WITH CHECK ADD CONSTRAINT CK_BankStatement_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- BankReconciliation
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'BankReconciliation' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType BankReconciliation not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.BankReconciliation') AND name = N'CK_BankReconciliation_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.BankReconciliation DROP CONSTRAINT CK_BankReconciliation_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.BankReconciliation') AND name = N'CK_BankReconciliation_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.BankReconciliation WITH CHECK ADD CONSTRAINT CK_BankReconciliation_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- FixedAsset
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'FixedAsset' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType FixedAsset not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.FixedAsset') AND name = N'CK_FixedAsset_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.FixedAsset DROP CONSTRAINT CK_FixedAsset_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.FixedAsset') AND name = N'CK_FixedAsset_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.FixedAsset WITH CHECK ADD CONSTRAINT CK_FixedAsset_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- DepreciationRun
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'DepreciationRun' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType DepreciationRun not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.DepreciationRun') AND name = N'CK_DepreciationRun_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.DepreciationRun DROP CONSTRAINT CK_DepreciationRun_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.DepreciationRun') AND name = N'CK_DepreciationRun_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.DepreciationRun WITH CHECK ADD CONSTRAINT CK_DepreciationRun_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- AssetDisposal
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'AssetDisposal' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType AssetDisposal not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.AssetDisposal') AND name = N'CK_AssetDisposal_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.AssetDisposal DROP CONSTRAINT CK_AssetDisposal_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.AssetDisposal') AND name = N'CK_AssetDisposal_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.AssetDisposal WITH CHECK ADD CONSTRAINT CK_AssetDisposal_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- Vacancy
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'Vacancy' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType Vacancy not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.Vacancy') AND name = N'CK_Vacancy_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.Vacancy DROP CONSTRAINT CK_Vacancy_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.Vacancy') AND name = N'CK_Vacancy_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.Vacancy WITH CHECK ADD CONSTRAINT CK_Vacancy_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- JobApplication
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'JobApplication' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType JobApplication not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.JobApplication') AND name = N'CK_JobApplication_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.JobApplication DROP CONSTRAINT CK_JobApplication_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.JobApplication') AND name = N'CK_JobApplication_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.JobApplication WITH CHECK ADD CONSTRAINT CK_JobApplication_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- JobOffer
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'JobOffer' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType JobOffer not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.JobOffer') AND name = N'CK_JobOffer_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.JobOffer DROP CONSTRAINT CK_JobOffer_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.JobOffer') AND name = N'CK_JobOffer_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.JobOffer WITH CHECK ADD CONSTRAINT CK_JobOffer_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- SalaryStructure
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'SalaryStructure' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType SalaryStructure not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.SalaryStructure') AND name = N'CK_SalaryStructure_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.SalaryStructure DROP CONSTRAINT CK_SalaryStructure_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.SalaryStructure') AND name = N'CK_SalaryStructure_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.SalaryStructure WITH CHECK ADD CONSTRAINT CK_SalaryStructure_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PayrollRun
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PayrollRun' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PayrollRun not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PayrollRun') AND name = N'CK_PayrollRun_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PayrollRun DROP CONSTRAINT CK_PayrollRun_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PayrollRun') AND name = N'CK_PayrollRun_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PayrollRun WITH CHECK ADD CONSTRAINT CK_PayrollRun_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- PayrollRuleSet
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'PayrollRuleSet' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType PayrollRuleSet not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.PayrollRuleSet') AND name = N'CK_PayrollRuleSet_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.PayrollRuleSet DROP CONSTRAINT CK_PayrollRuleSet_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.PayrollRuleSet') AND name = N'CK_PayrollRuleSet_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.PayrollRuleSet WITH CHECK ADD CONSTRAINT CK_PayrollRuleSet_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- TrainingDataset
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'TrainingDataset' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType TrainingDataset not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.TrainingDataset') AND name = N'CK_TrainingDataset_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.TrainingDataset DROP CONSTRAINT CK_TrainingDataset_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.TrainingDataset') AND name = N'CK_TrainingDataset_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.TrainingDataset WITH CHECK ADD CONSTRAINT CK_TrainingDataset_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- AiModelVersion
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'AiModelVersion' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType AiModelVersion not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.AiModelVersion') AND name = N'CK_AiModelVersion_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.AiModelVersion DROP CONSTRAINT CK_AiModelVersion_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.AiModelVersion') AND name = N'CK_AiModelVersion_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.AiModelVersion WITH CHECK ADD CONSTRAINT CK_AiModelVersion_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- AiJob
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'AiJob' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType AiJob not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.AiJob') AND name = N'CK_AiJob_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.AiJob DROP CONSTRAINT CK_AiJob_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.AiJob') AND name = N'CK_AiJob_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.AiJob WITH CHECK ADD CONSTRAINT CK_AiJob_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ForecastRun
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ForecastRun' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ForecastRun not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ForecastRun') AND name = N'CK_ForecastRun_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ForecastRun DROP CONSTRAINT CK_ForecastRun_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ForecastRun') AND name = N'CK_ForecastRun_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ForecastRun WITH CHECK ADD CONSTRAINT CK_ForecastRun_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ForecastOverride
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ForecastOverride' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ForecastOverride not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ForecastOverride') AND name = N'CK_ForecastOverride_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ForecastOverride DROP CONSTRAINT CK_ForecastOverride_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ForecastOverride') AND name = N'CK_ForecastOverride_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ForecastOverride WITH CHECK ADD CONSTRAINT CK_ForecastOverride_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- RiskAlert
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'RiskAlert' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType RiskAlert not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.RiskAlert') AND name = N'CK_RiskAlert_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.RiskAlert DROP CONSTRAINT CK_RiskAlert_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.RiskAlert') AND name = N'CK_RiskAlert_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.RiskAlert WITH CHECK ADD CONSTRAINT CK_RiskAlert_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- ApprovalRequest
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'ApprovalRequest' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType ApprovalRequest not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.ApprovalRequest') AND name = N'CK_ApprovalRequest_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.ApprovalRequest DROP CONSTRAINT CK_ApprovalRequest_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.ApprovalRequest') AND name = N'CK_ApprovalRequest_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.ApprovalRequest WITH CHECK ADD CONSTRAINT CK_ApprovalRequest_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- NotificationDelivery
SET @DocId = (SELECT Id FROM dbo.DocumentType WHERE Code = N'NotificationDelivery' AND IsDeleted = 0);
IF @DocId IS NULL THROW 50001, N'DocumentType NotificationDelivery not found.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE parent_object_id = OBJECT_ID(N'dbo.NotificationDelivery') AND name = N'CK_NotificationDelivery_StatusDocumentTypeId'
             AND definition <> N'([StatusDocumentTypeId]=(' + CAST(@DocId AS NVARCHAR(20)) + N'))')
    ALTER TABLE dbo.NotificationDelivery DROP CONSTRAINT CK_NotificationDelivery_StatusDocumentTypeId;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.NotificationDelivery') AND name = N'CK_NotificationDelivery_StatusDocumentTypeId')
    BEGIN
        SET @Sql = N'ALTER TABLE dbo.NotificationDelivery WITH CHECK ADD CONSTRAINT CK_NotificationDelivery_StatusDocumentTypeId CHECK (StatusDocumentTypeId = ' + CAST(@DocId AS NVARCHAR(20)) + N');';
        EXEC (@Sql);
    END

-- -----------------------------------------------------------------------------
GO
