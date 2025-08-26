internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect}
import cli.*

func getCommandHelp(command: Command): String {
    (command |> helpPrint).toString()
}

@Test
class HelpTest {
    @TestCase
    func testEmpty() {
        @Expect(0, (Command("") |> getCommandHelp).size)
        @Expect(0, (Command("t") |> getCommandHelp).size)
        @Expect(0, (Command("test") |> getCommandHelp).size)
    }

    @TestCase
    func testSingleSubcommand() {
        @Expect("Commands:\n  demo      demo help\n\n",
        Command("").subcommand(Command("demo").help("demo help")) |> getCommandHelp)

        @Expect("Commands:\n  d      d help\n\n",
        Command("").subcommand(Command("d").help("d help")) |> getCommandHelp)
    }

    @TestCase
    func testMultiSubcommands() {
        @Expect("Commands:\n  d         d help\n  aicv      aicv help\n\n", 
        Command("")
            .subcommand(Command("d").help("d help"))
            .subcommand(Command("aicv").help("aicv help"))
        |> getCommandHelp)

        @Expect("Commands:\n  d      d help\n  a      a help\n\n", 
        Command("")
            .subcommand(Command("d").help("d help"))
            .subcommand(Command("a").help("a help"))
        |> getCommandHelp)

        @Expect("Commands:\n  demo         demo help\n  ai           ai help\n  version      version help\n  c            c help\n  a            a help\n\n", 
        Command("")
            .subcommand(Command("demo").help("demo help"))
            .subcommand(Command("ai").help("ai help"))
            .subcommand(Command("version").help("version help"))
            .subcommand(Command("c").help("c help"))
            .subcommand(Command("a").help("a help"))
        |> getCommandHelp)
    }

    @TestCase
    func testSingleArg() {
        @Expect("Options:\n  --demo      demo help\n\n",
        Command("").arg(Arg("demo").help("demo help")) |> getCommandHelp)

        @Expect("Options:\n  --d      d help\n\n",
        Command("").arg(Arg("d").help("d help")) |> getCommandHelp)
    }

    @TestCase
    func testMultiArgs() {
        @Expect("Options:\n  --d         d help\n  --aicv      aicv help\n\n", 
        Command("")
            .arg(Arg("d").help("d help"))
            .arg(Arg("aicv").help("aicv help"))
        |> getCommandHelp)

        @Expect("Options:\n  --d      d help\n  --a      a help\n\n", 
        Command("")
            .arg(Arg("d").help("d help"))
            .arg(Arg("a").help("a help"))
        |> getCommandHelp)

        @Expect("Options:\n  --demo         demo help\n  --ai           ai help\n  --version      version help\n  --b            b help\n  --a            a help\n\n", 
        Command("")
            .arg(Arg("demo").help("demo help"))
            .arg(Arg("ai").help("ai help"))
            .arg(Arg("version").help("version help"))
            .arg(Arg("b").help("b help"))
            .arg(Arg("a").help("a help"))
        |> getCommandHelp)
    }

    @TestCase
    func testSubcommandsWithArgs() {
        @Expect("Commands:\n  d        d help\n\nOptions:\n  --a      a help\n\n",
        Command("")
            .subcommand(Command("d").help("d help"))
            .arg(Arg("a").help("a help")) |> getCommandHelp)

        @Expect("Commands:\n  daq      daq help\n\nOptions:\n  --a      a help\n\n",
        Command("")
            .subcommand(Command("daq").help("daq help"))
            .arg(Arg("a").help("a help")) |> getCommandHelp)

        @Expect("Commands:\n  a          a help\n\nOptions:\n  --daw      daw help\n\n",
        Command("")
            .subcommand(Command("a").help("a help"))
            .arg(Arg("daw").help("daw help")) |> getCommandHelp)

        @Expect("Commands:\n  run            Run application\n  build          Build project\n  a              subcommand a help\n  b              subcommand b help\n\nOptions:\n  --env          Environment config\n  --verbose      Enable verbose output\n  --a            arg a help\n  --b            arg b help\n\n",
        Command("")
            .subcommand(Command("run").help("Run application"))
            .subcommand(Command("build").help("Build project"))
            .subcommand(Command("a").help("subcommand a help"))
            .subcommand(Command("b").help("subcommand b help"))
            .arg(Arg("env").help("Environment config"))
            .arg(Arg("verbose").help("Enable verbose output"))
            .arg(Arg("a").help("arg a help"))
            .arg(Arg("b").help("arg b help")) |> getCommandHelp)
    }

    @TestCase
    func testArgShortName() {
        @Expect("Options:\n  -a, --a      a help\n\n",
        Command("")
            .arg(Arg("a").short(r'a').help("a help")) |> getCommandHelp)

        @Expect("Options:\n  -a, --ate      ate help\n\n",
        Command("")
            .arg(Arg("ate").short(r'a').help("ate help")) |> getCommandHelp)

        @Expect("Options:\n  -x, --xterm      first x\n  -y, --y          y help\n  -z, --x2         second x\n\n",
        Command("")
            .arg(Arg("xterm").short(r'x').help("first x"))
            .arg(Arg("y").short(r'y').help("y help"))
            .arg(Arg("x2").short(r'z').help("second x")) |> getCommandHelp)
    }

    @TestCase
    func testIdent() {
        @Expect("Commands:\n     run            Run application\n     build          Build project\n     a              subcommand a help\n     b              subcommand b help\n\nOptions:\n     --env          Environment config\n     --verbose      Enable verbose output\n     --a            arg a help\n     --b            arg b help\n\n",
        Command("")
            .ident(5)
            .subcommand(Command("run").help("Run application"))
            .subcommand(Command("build").help("Build project"))
            .subcommand(Command("a").help("subcommand a help"))
            .subcommand(Command("b").help("subcommand b help"))
            .arg(Arg("env").help("Environment config"))
            .arg(Arg("verbose").help("Enable verbose output"))
            .arg(Arg("a").help("arg a help"))
            .arg(Arg("b").help("arg b help")) |> getCommandHelp)
    }

    @TestCase
    func testHelpIdent() {
        @Expect("Commands:\n  electronVersion electronVersion help\n\nOptions:\n  --a             a help\n\n",
        Command("")
            .helpIdent(1)
            .subcommand(Command("electronVersion").help("electronVersion help"))
            .arg(Arg("a").help("a help")) |> getCommandHelp)

        @Expect("Commands:\n  private          private help\n\nOptions:\n  --abcde          abcde help\n  -b, --b          b help\n\n",
        Command("")
            .helpIdent(10)
            .subcommand(Command("private").help("private help"))
            .arg(Arg("abcde").help("abcde help"))
            .arg(Arg("b").short(r'b').help("b help")) |> getCommandHelp)
    }

    @TestCase
    func testonlyPositionalArgs() {
        @Expect("Options:\n  --y      y  help\n\n", Command("").arg(Arg("x").positionalArgsSet(true, 0, (1, 1))).arg(Arg("y").help("y  help")) |> getCommandHelp)
    }
}
