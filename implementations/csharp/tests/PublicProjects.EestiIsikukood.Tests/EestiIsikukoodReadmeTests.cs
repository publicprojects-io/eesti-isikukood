// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class EestiIsikukoodReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "37605030299";
        if (EestiIsikukood.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(EestiIsikukood.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(EestiIsikukoodError error) => error switch
        {
                EestiIsikukoodError.Characters => "This number contains characters that are not allowed.",
                EestiIsikukoodError.Length => "This number has the wrong number of characters.",
                EestiIsikukoodError.Checksum => "This number looks mistyped: its check digit does not match.",
                EestiIsikukoodError.Date => "The date of birth in this number is not a real date.",
                EestiIsikukoodError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = EestiIsikukood.Validate("\u00a77605030299");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(EestiIsikukood id) => $"stored {id.Value.Length} characters";

        var id = EestiIsikukood.Parse("37605030299");
        Assert.Equal("37605030299", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("37605030299", EestiIsikukood.Compact("37605030299"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["37605030299", "\u00a77605030299", ""];
        var accepted = inputs.Where(EestiIsikukood.IsValid).ToArray();
        Assert.Equal(new[] { "37605030299" }, accepted);

        var problems = inputs.Select(EestiIsikukood.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<EestiIsikukoodException>(() => EestiIsikukood.Parse("\u00a77605030299"));
        Assert.Equal(EestiIsikukoodError.Characters, thrown.Error);
        Assert.False(EestiIsikukood.TryParse("\u00a77605030299", out _));
    }
}
