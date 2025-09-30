internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect}
import cli.*

@Test
class CommandBuildTest {
    @TestCase
    func testBuildWithInput(): Unit {
        let command = Command("test")
            .arg(Arg("verbose").short(r'v').action(SetTrue))
            .action {argMatch =>
                @Expect(argMatch.isEnabled("verbose"))
            }
        
        command.build(["--verbose"])
    }

    @TestCase
    func testBuildWithInputShortOption(): Unit {
        let command = Command("test")
            .arg(Arg("verbose").short(r'v').action(SetTrue))
            .action {argMatch =>
                @Expect(argMatch.isEnabled("verbose"))
            }
        
        command.build(["-v"])
    }

    @TestCase
    func testBuildWithInputMultipleArgs(): Unit {
        let command = Command("test")
            .arg(Arg("name"))
            .arg(Arg("age"))
            .action {argMatch =>
                @Expect("Alice", argMatch.getString("name"))
                @Expect(25, argMatch.get<Int64>("age"))
            }
        
        command.build(["--name", "Alice", "--age", "25"])
    }

    @TestCase
    func testBuildWithInputSubcommand(): Unit {
        let executed = Box(false)
        let subcommand = Command("run")
            .action {argMatch =>
                executed.value = true
            }
        
        let command = Command("test")
            .subcommand(subcommand)
            .action {_ =>}
        
        command.build(["run"])

        @Expect(executed.value)
    }

    @TestCase
    func testBuildWithInputSubcommandWithOptions(): Unit {
        let executed = Box(false)
        let subcommand = Command("run")
            .arg(Arg("env"))
            .action {argMatch =>
                executed.value = true
                @Expect("prod", argMatch.getString("env"))
            }
        
        let command = Command("test")
            .subcommand(subcommand)
            .action {_ =>}
        
        command.build(["run", "--env", "prod"])
        
        @Expect(executed.value)
    }
}
