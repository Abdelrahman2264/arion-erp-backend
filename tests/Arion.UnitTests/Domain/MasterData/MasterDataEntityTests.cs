using Arion.Domain.MasterData.Entities;
using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Exceptions;
using Shouldly;

namespace Arion.UnitTests.Domain.MasterData;

public sealed class MasterDataEntityTests
{
    [Fact]
    public void PaymentTermCreditWithoutDueDaysThrows()
    {
        Should.Throw<InvariantViolationException>(() =>
            PaymentTerm.Create("NET30", "Net 30", PaymentTermType.Credit, null));

        var term = PaymentTerm.Create("UPF", "Upfront", PaymentTermType.Upfront, null);
        Should.Throw<InvariantViolationException>(() =>
            term.Update("Credit", PaymentTermType.Credit, null));
    }

    [Fact]
    public void TaxRateEffectiveToBeforeEffectiveFromThrows()
    {
        var from = new DateOnly(2026, 6, 1);
        var to = new DateOnly(2026, 5, 31);

        Should.Throw<InvariantViolationException>(() =>
            TaxRate.Create(1, 14m, from, to));

        var valid = TaxRate.Create(1, 14m, from, from);
        valid.EffectiveTo.ShouldBe(from);
    }

    [Fact]
    public void ItemCodeIsNormalizedAndInvalidCodeThrows()
    {
        var item = Item.Create("  raw-01a  ", "Steel Sheet", ItemType.RawMaterial, 1, false, false);
        item.ItemCode.ShouldBe("RAW-01A");

        Should.Throw<InvariantViolationException>(() =>
            Item.Create("BAD_CODE!", "Bad Item", ItemType.RawMaterial, 1, false, false));
    }

    [Fact]
    public void ProductLineSerialPrefixIsNormalizedAndValidated()
    {
        var line = ProductLine.Create(1, "PL1", "Chillers", " ch ");
        line.SerialPrefix.ShouldBe("CH");

        Should.Throw<InvariantViolationException>(() =>
            ProductLine.Create(1, "PL2", "Too Short", "A"));

        Should.Throw<InvariantViolationException>(() =>
            ProductLine.Create(1, "PL3", "Too Long", "ABCDEFG"));

        Should.Throw<InvariantViolationException>(() =>
            ProductLine.Create(1, "PL4", "Has Digit", "AB1"));
    }

    [Fact]
    public void CurrencyCodeIsNormalizedAndValidated()
    {
        var currency = Currency.Create(" egp ", "Egyptian Pound", "E£", 2, true);
        currency.Code.ShouldBe("EGP");

        Should.Throw<InvariantViolationException>(() =>
            Currency.Create("US", "Too Short", "$", 2, false));

        Should.Throw<InvariantViolationException>(() =>
            Currency.Create("US1", "Has Digit", "$", 2, false));
    }
}
