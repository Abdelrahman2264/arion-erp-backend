using System.Collections.Concurrent;

namespace Arion.Infrastructure.Identity;

internal sealed class PermissionCacheState : IDisposable
{
    private readonly Lock _resetLock = new();
    private CancellationTokenSource _resetTokenSource = new();
    private readonly ConcurrentDictionary<long, ConcurrentDictionary<string, byte>> _userKeys = new();

    public CancellationToken GetResetToken()
    {
        lock (_resetLock)
        {
            return _resetTokenSource.Token;
        }
    }

    public void TrackKey(long userId, string key)
    {
        var keys = _userKeys.GetOrAdd(userId, _ => new ConcurrentDictionary<string, byte>(StringComparer.Ordinal));
        keys.TryAdd(key, 0);
    }

    public IReadOnlyCollection<string> TakeKeysForUser(long userId)
    {
        return _userKeys.TryRemove(userId, out var keys)
            ? keys.Keys.ToArray()
            : [];
    }

    public void ResetAll()
    {
        CancellationTokenSource old;
        lock (_resetLock)
        {
            old = _resetTokenSource;
            _resetTokenSource = new CancellationTokenSource();
        }

        _userKeys.Clear();
        old.Cancel();
        old.Dispose();
    }

    public void Dispose()
    {
        lock (_resetLock)
        {
            _resetTokenSource.Dispose();
        }
    }
}
