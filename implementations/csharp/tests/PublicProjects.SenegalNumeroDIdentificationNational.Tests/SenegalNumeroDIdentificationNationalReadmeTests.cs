// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SenegalNumeroDIdentificationNationalReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1 234 1985 01234";
        if (SenegalNumeroDIdentificationNational.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SenegalNumeroDIdentificationNational.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SenegalNumeroDIdentificationNationalError error) => error switch
        {
                SenegalNumeroDIdentificationNationalError.Characters => "This number contains characters that are not allowed.",
                SenegalNumeroDIdentificationNationalError.Length => "This number has the wrong number of characters.",
                SenegalNumeroDIdentificationNationalError.Checksum => "This number looks mistyped: its check digit does not match.",
                SenegalNumeroDIdentificationNationalError.Date => "The date of birth in this number is not a real date.",
                SenegalNumeroDIdentificationNationalError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SenegalNumeroDIdentificationNational.Validate("\u00a7 234 1985 01234");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SenegalNumeroDIdentificationNational id) => $"stored {id.Value.Length} characters";

        var id = SenegalNumeroDIdentificationNational.Parse("1 234 1985 01234");
        Assert.Equal("1234198501234", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1234198501234", SenegalNumeroDIdentificationNational.Compact("1 234 1985 01234"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1 234 1985 01234", "\u00a7 234 1985 01234", ""];
        var accepted = inputs.Where(SenegalNumeroDIdentificationNational.IsValid).ToArray();
        Assert.Equal(new[] { "1 234 1985 01234" }, accepted);

        var problems = inputs.Select(SenegalNumeroDIdentificationNational.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SenegalNumeroDIdentificationNationalException>(() => SenegalNumeroDIdentificationNational.Parse("\u00a7 234 1985 01234"));
        Assert.Equal(SenegalNumeroDIdentificationNationalError.Characters, thrown.Error);
        Assert.False(SenegalNumeroDIdentificationNational.TryParse("\u00a7 234 1985 01234", out _));
    }
}
