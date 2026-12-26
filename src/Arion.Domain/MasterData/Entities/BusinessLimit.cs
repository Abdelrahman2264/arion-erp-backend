using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed class BusinessLimit : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public long AppModuleId { get; private set; }
    public LimitValueType ValueType { get; private set; }
    public decimal? NumericValue { get; private set; }
    public long? CurrencyId { get; private set; }
    public string? TextValue { get; private set; }
    public long OwnerRoleId { get; private set; }
    public long? FactoryId { get; private set; }
    public DateOnly EffectiveFrom { get; private set; }
    public DateOnly? EffectiveTo { get; private set; }
    public bool IsActive { get; private set; } = true;

    private BusinessLimit() { }

    public static BusinessLimit Create(
        string code,
        string name,
        long appModuleId,
        LimitValueType valueType,
        long ownerRoleId,
        DateOnly effectiveFrom,
        decimal? numericValue = null,
        long? currencyId = null,
        string? textValue = null,
        long? factoryId = null,
        DateOnly? effectiveTo = null)
    {
        ValidateDateRange(effectiveFrom, effectiveTo);
        return new BusinessLimit
        {
            Code = code.Trim(),
            Name = name.Trim(),
            AppModuleId = appModuleId,
            ValueType = valueType,
            NumericValue = numericValue,
            CurrencyId = currencyId,
            TextValue = textValue?.Trim(),
            OwnerRoleId = ownerRoleId,
            FactoryId = factoryId,
            EffectiveFrom = effectiveFrom,
            EffectiveTo = effectiveTo
        };
    }

    public void Update(
        string name,
        LimitValueType valueType,
        decimal? numericValue,
        long? currencyId,
        string? textValue,
        long ownerRoleId,
        DateOnly effectiveFrom,
        DateOnly? effectiveTo)
    {
        ValidateDateRange(effectiveFrom, effectiveTo);
        Name = name.Trim();
        ValueType = valueType;
        NumericValue = numericValue;
        CurrencyId = currencyId;
        TextValue = textValue?.Trim();
        OwnerRoleId = ownerRoleId;
        EffectiveFrom = effectiveFrom;
        EffectiveTo = effectiveTo;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private static void ValidateDateRange(DateOnly effectiveFrom, DateOnly? effectiveTo)
    {
        if (effectiveTo.HasValue && effectiveTo.Value < effectiveFrom)
        {
            throw new InvariantViolationException("BusinessLimit EffectiveTo must be on or after EffectiveFrom.");
        }
    }
}
