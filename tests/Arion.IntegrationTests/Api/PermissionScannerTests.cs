using Arion.SharedKernel.Security;
using Arion.Api.Authorization;
using Arion.Domain.Identity.Enums;
using Microsoft.AspNetCore.Mvc;

namespace Arion.IntegrationTests.Api;

public sealed class PermissionScannerTests
{
    [Fact]
    public void ScanRealApiAssemblyReturnsDefinitions()
    {
        var definitions = PermissionDefinitionScanner.Scan([typeof(Program).Assembly]);

        Assert.NotEmpty(definitions);
        Assert.Contains(definitions, d => d.Code == "platform.users.view" && d.ModuleCode == "PLATFORM");
    }

    [Fact]
    public void CodeUsedOnTwoActionsWithMetadataOnOnlyOneIsAccepted()
    {
        var definitions = PermissionDefinitionScanner.ScanTypes([typeof(PartialMetadataController)]);

        var def = Assert.Single(definitions);
        Assert.Equal("platform.items.view", def.Code);
        Assert.Equal("PLATFORM", def.ModuleCode);
        Assert.Equal("Items", def.Area);
        Assert.Equal(PermissionAction.View, def.Action);
    }

    [Fact]
    public void ConflictingDuplicatesThrowWithOffendingCode()
    {
        var ex = Assert.Throws<InvalidOperationException>(() =>
            PermissionDefinitionScanner.ScanTypes([typeof(ConflictingController)]));

        Assert.Contains("platform.conflict.edit", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void MissingModuleThrowsWithOffendingCode()
    {
        var ex = Assert.Throws<InvalidOperationException>(() =>
            PermissionDefinitionScanner.ScanTypes([typeof(MissingModuleController)]));

        Assert.Contains("platform.nomodule.view", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void WrongModulePrefixThrowsWithOffendingCode()
    {
        var ex = Assert.Throws<InvalidOperationException>(() =>
            PermissionDefinitionScanner.ScanTypes([typeof(WrongPrefixController)]));

        Assert.Contains("sales.wrong.view", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void BadCodePatternThrowsWithOffendingCode()
    {
        var ex = Assert.Throws<InvalidOperationException>(() =>
            PermissionDefinitionScanner.ScanTypes([typeof(BadPatternController)]));

        Assert.Contains("platform.bad", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void DuplicateAreaActionThrowsWithBothCodes()
    {
        var ex = Assert.Throws<InvalidOperationException>(() =>
            PermissionDefinitionScanner.ScanTypes([typeof(DuplicateAreaController)]));

        Assert.Contains("platform.dup.one", ex.Message, StringComparison.Ordinal);
        Assert.Contains("platform.dup.two", ex.Message, StringComparison.Ordinal);
    }

    private sealed class PartialMetadataController : ControllerBase
    {
        [HasPermission("platform.items.view", Module = "PLATFORM", Area = "Items", Action = PermissionAction.View, Name = "View items")]
        public OkResult List() => Ok();

        [HasPermission("platform.items.view")]
        public OkResult Get() => Ok();
    }

    private sealed class ConflictingController : ControllerBase
    {
        [HasPermission("platform.conflict.edit", Module = "PLATFORM", Area = "Conflict", Action = PermissionAction.Edit, Name = "Name A")]
        public OkResult First() => Ok();

        [HasPermission("platform.conflict.edit", Module = "PLATFORM", Area = "Conflict", Action = PermissionAction.Edit, Name = "Name B")]
        public OkResult Second() => Ok();
    }

    private sealed class MissingModuleController : ControllerBase
    {
        [HasPermission("platform.nomodule.view", Area = "NoMod", Action = PermissionAction.View, Name = "No module")]
        public OkResult Get() => Ok();
    }

    private sealed class WrongPrefixController : ControllerBase
    {
        [HasPermission("sales.wrong.view", Module = "PLATFORM", Area = "Wrong", Action = PermissionAction.View, Name = "Wrong prefix")]
        public OkResult Get() => Ok();
    }

    private sealed class BadPatternController : ControllerBase
    {
        [HasPermission("platform.bad", Module = "PLATFORM", Area = "Bad", Action = PermissionAction.View, Name = "Bad pattern")]
        public OkResult Get() => Ok();
    }

    private sealed class DuplicateAreaController : ControllerBase
    {
        [HasPermission("platform.dup.one", Module = "PLATFORM", Area = "SharedArea", Action = PermissionAction.View, Name = "Dup one")]
        public OkResult One() => Ok();

        [HasPermission("platform.dup.two", Module = "PLATFORM", Area = "SharedArea", Action = PermissionAction.View, Name = "Dup two")]
        public OkResult Two() => Ok();
    }
}

