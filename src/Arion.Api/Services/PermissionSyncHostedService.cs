using Arion.Api.Authorization;
using Arion.Application.Common.Security;

namespace Arion.Api.Services;

public sealed partial class PermissionSyncHostedService(
    IServiceProvider serviceProvider,
    PermissionSyncSettings settings,
    ILogger<PermissionSyncHostedService> logger) : IHostedService
{
    public async Task StartAsync(CancellationToken cancellationToken)
    {
        if (!settings.Enabled)
        {
            LogSyncDisabled(logger);
            return;
        }

        try
        {
            var definitions = PermissionDefinitionScanner.Scan([typeof(Program).Assembly]);

            using var scope = serviceProvider.CreateScope();
            var syncService = scope.ServiceProvider.GetRequiredService<IPermissionSyncService>();
            var result = await syncService.SyncAsync(definitions, cancellationToken);

            LogSyncSummary(logger, result.Inserted, result.DescriptionsUpdated, result.GrantedToAdmin, result.Warnings.Count);

            foreach (var warning in result.Warnings)
            {
                LogSyncWarning(logger, warning);
            }
        }
        catch (Exception ex)
        {
            LogSyncFailed(logger, ex);
            if (settings.FailOnError)
            {
                throw;
            }
        }
    }

    public Task StopAsync(CancellationToken cancellationToken) => Task.CompletedTask;

    [LoggerMessage(Level = LogLevel.Information, Message = "Permission sync is disabled.")]
    private static partial void LogSyncDisabled(ILogger logger);

    [LoggerMessage(
        Level = LogLevel.Information,
        Message = "Permission sync finished: {Inserted} inserted, {Updated} descriptions updated, {Granted} granted to admin, {WarningCount} warning(s).")]
    private static partial void LogSyncSummary(ILogger logger, int inserted, int updated, int granted, int warningCount);

    [LoggerMessage(Level = LogLevel.Warning, Message = "Permission sync warning: {Warning}")]
    private static partial void LogSyncWarning(ILogger logger, string warning);

    [LoggerMessage(Level = LogLevel.Error, Message = "Permission sync failed.")]
    private static partial void LogSyncFailed(ILogger logger, Exception ex);
}
