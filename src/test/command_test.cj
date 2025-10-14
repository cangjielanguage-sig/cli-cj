internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect}
import cli.*

@Test
class CommandBuildTest {
    @TestCase
    func testBuildWithInput(): Unit {
        let command = Command("test").arg(Arg("verbose").short(r'v').action(SetTrue)).action {
            argMatch => @Expect(argMatch.isEnabled("verbose"))
        }

        command.build(["--verbose"])
    }

    @TestCase
    func testBuildWithInputShortOption(): Unit {
        let command = Command("test").arg(Arg("verbose").short(r'v').action(SetTrue)).action {
            argMatch => @Expect(argMatch.isEnabled("verbose"))
        }

        command.build(["-v"])
    }

    @TestCase
    func testBuildWithInputMultipleArgs(): Unit {
        let command = Command("test").arg(Arg("name")).arg(Arg("age")).action {
            argMatch =>
                @Expect("Alice", argMatch.getString("name"))
                @Expect(25, argMatch.get<Int64>("age"))
        }

        command.build(["--name", "Alice", "--age", "25"])
    }

    @TestCase
    func testBuildWithInputSubcommand(): Unit {
        let executed = Box(false)
        let subcommand = Command("run").action {
            argMatch => executed.value = true
        }

        let command = Command("test").subcommand(subcommand).action {_ =>}

        command.build(["run"])

        @Expect(executed.value)
    }

    @TestCase
    func testBuildWithInputSubcommandWithOptions(): Unit {
        let executed = Box(false)
        let subcommand = Command("run").arg(Arg("env")).action {
            argMatch =>
                executed.value = true
                @Expect("prod", argMatch.getString("env"))
        }

        let command = Command("test").subcommand(subcommand).action {_ =>}

        command.build(["run", "--env", "prod"])

        @Expect(executed.value)
    }
}

@Test
class CommandAliasTest {
    
    @TestCase
    func testSingleAlias() {
        let command = Command("test").alias("t")
        
        // Check that the alias was added
        // We'll test this indirectly by trying to use the alias in command matching
        let subcommand = Command("sub").alias("s")
        let rootCommand = Command("root").subcommand(subcommand)
        
        // Test that we can match using the alias
        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["s"])
        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, [])
    }
    
    @TestCase
    func testMultipleAliases() {
        let subcommand = Command("sub").aliases(["s", "subby", "child"])
        let rootCommand = Command("root").subcommand(subcommand)
        
        // Test that we can match using any of the aliases
        let (targetCommand1, remainingArgs1) = targetCommandMatch(rootCommand, ["s"])
        @Expect(targetCommand1.name, "sub")
        @Expect(remainingArgs1, [])
        
        let (targetCommand2, remainingArgs2) = targetCommandMatch(rootCommand, ["subby"])
        @Expect(targetCommand2.name, "sub")
        @Expect(remainingArgs2, [])
        
        let (targetCommand3, remainingArgs3) = targetCommandMatch(rootCommand, ["child"])
        @Expect(targetCommand3.name, "sub")
        @Expect(remainingArgs3, [])
    }
    
    @TestCase
    func testAliasWithArguments() {
        let executed = Box(false)
        let nameValue = Box<String>("")
        
        let subcommand = Command("sub")
            .alias("s")
            .arg(Arg("name"))
            .action { argMatch =>
                executed.value = true
                nameValue.value = argMatch.getString("name")
            }
        
        let rootCommand = Command("root")
            .subcommand(subcommand)
            .action { _ => }
        
        // Build the command with alias and arguments
        rootCommand.build(["s", "--name", "testuser"])
        
        @Expect(executed.value, true)
        @Expect(nameValue.value, "testuser")
    }
    
    @TestCase
    func testAliasWithSubSubcommands() {
        let deepCommand = Command("deep").alias("d")
        let subCommand = Command("sub").alias("s").subcommand(deepCommand)
        let rootCommand = Command("root").subcommand(subCommand)
        
        // Test navigating using aliases to nested commands
        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["s", "d", "extra"])
        @Expect(targetCommand.name, "deep")
        @Expect(remainingArgs, ["extra"])
    }
    
    @TestCase
    func testAliasWithPositionalArguments() {
        let executed = Box(false)
        let positionalValue = Box<String>("")
        
        let subcommand = Command("process")
            .alias("p")
            .arg(Arg("input").positionalArgsSet(false, 0, 1..1))
            .action { argMatch =>
                executed.value = true
                positionalValue.value = argMatch.getString("input")
            }
        
        let rootCommand = Command("tool")
            .subcommand(subcommand)
            .action { _ => }
        
        // Test using alias with positional arguments
        rootCommand.build(["p", "data.txt"])
        
        @Expect(executed.value, true)
        @Expect(positionalValue.value, "data.txt")
    }
    
    @TestCase
    func testDuplicateAliasThrowsException() {
        @ExpectThrows[IllegalArgumentException] (
            Command("test").alias("a").alias("a")  // Adding duplicate alias
        )
    }
    
    @TestCase
    func testRegularNameStillWorksAfterAliasAdded() {
        let subcommand = Command("sub").alias("s")
        let rootCommand = Command("root").subcommand(subcommand)
        
        // Test that the original name still works after alias is added
        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub"])
        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, [])
        
        // And test that the alias also works
        let (targetCommand2, remainingArgs2) = targetCommandMatch(rootCommand, ["s"])
        @Expect(targetCommand2.name, "sub")
        @Expect(remainingArgs2, [])
    }
    
    @TestCase
    func testAliasWithNoSubcommands() {
        let command = Command("main").alias("m")
        
        // Just test that we can create a command with an alias without subcommands
        @Expect(command.name, "main")
        // This test passes if no exception is thrown during creation
    }
    
    @TestCase
    func testAliasWithShortOptionConflictDoesNotAffect() {
        // Test that aliases don't interfere with argument short options
        let subcommand = Command("sub").alias("s")
            .arg(Arg("verbose").short(r'v'))
        
        let rootCommand = Command("root").subcommand(subcommand)
        
        // Use alias to select subcommand, then use short option
        let executed = Box(false)
        let verboseValue = Box(false)
        
        let fullCommand = Command("app")
            .subcommand(
                Command("sub")
                    .alias("s")
                    .arg(Arg("verbose").short(r'v').action(SetTrue))
                    .action { argMatch =>
                        executed.value = true
                        verboseValue.value = argMatch.isEnabled("verbose")
                    }
            )
            .action { _ => }
        
        fullCommand.build(["s", "-v"])
        
        @Expect(executed.value, true)
        @Expect(verboseValue.value, true)
    }
    
    @TestCase
    func testCommandWithMultipleAliasesCanUseAnyAlias() {
        let executed = Box(false)
        let commandName = Box<String>("")
        
        let subcommand = Command("original")
            .aliases(["first_alias", "second_alias", "third_alias"])
            .action { argMatch =>
                executed.value = true
                // Note: commandName access might not be available; this test might need adjustment
            }
        
        let rootCommand = Command("root")
            .subcommand(subcommand)
            .action { _ => }
        
        // Test first alias
        executed.value = false
        rootCommand.build(["first_alias"])
        @Expect(executed.value, true)
        
        // Test second alias
        executed.value = false
        rootCommand.build(["second_alias"])
        @Expect(executed.value, true)
        
        // Test third alias
        executed.value = false
        rootCommand.build(["third_alias"])
        @Expect(executed.value, true)
        
        // Test original name still works
        executed.value = false
        rootCommand.build(["original"])
        @Expect(executed.value, true)
    }
}
