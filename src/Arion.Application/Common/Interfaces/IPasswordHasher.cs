namespace Arion.Application.Common.Interfaces;

public interface IPasswordHasher
{
    const string HashAlgorithmName = "BCrypt";

    string Hash(string password);
    bool Verify(string hash, string password);
}
