using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed class PaymentTerm : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public PaymentTermType TermType { get; private set; }
    public int? DueDays { get; private set; }
    public bool IsActive { get; private set; } = true;

    private PaymentTerm() { }

    public static PaymentTerm Create(string code, string name, PaymentTermType termType, int? dueDays)
    {
        ValidateDueDays(termType, dueDays);
        return new PaymentTerm
        {
            Code = code.Trim(),
            Name = name.Trim(),
            TermType = termType,
            DueDays = dueDays
        };
    }

    public void Update(string name, PaymentTermType termType, int? dueDays)
    {
        ValidateDueDays(termType, dueDays);
        Name = name.Trim();
        TermType = termType;
        DueDays = dueDays;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private static void ValidateDueDays(PaymentTermType termType, int? dueDays)
    {
        if (termType == PaymentTermType.Credit && dueDays is null)
        {
            throw new InvariantViolationException("Credit payment terms require DueDays.");
        }
    }
}
