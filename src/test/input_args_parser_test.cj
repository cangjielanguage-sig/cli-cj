protected package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect, ExpectThrows, Assert}
import std.collection.{ArrayList, HashMap}
import cli.{inputArgsParser, InputArg}

@Test
class InputArgsParserTest {
    // -----------------------------------------
    // Test args
    // -----------------------------------------
    @TestCase
    func testShortArgs(): Unit {
        let parser = inputArgsParser(["-a", "111", "-f", "324"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("111", 1)])),
            ("-f", ArrayList<Option<InputArg>>([InputArg("324", 3)]))
        ]))
    }

    @TestCase
    func testLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "112345678"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("11", 1)])),
            ("--flag", ArrayList<Option<InputArg>>([InputArg("324", 3)])),
            ("--size", ArrayList<Option<InputArg>>([InputArg("112345678", 5)]))
        ]))
    }

    @TestCase
    func testMultiShortArgs(): Unit {
        let parser = inputArgsParser(["-a", "11", "-b", "222", "-c", "-a", "22", "-b", "333", "-a", "444", "-c"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("11", 1), InputArg("22", 6), InputArg("444", 10)])),
            ("-b", ArrayList<Option<InputArg>>([InputArg("222", 3), InputArg("333", 8)])),
            ("-c", ArrayList<Option<InputArg>>([None, None]))
        ]))
    }

    @TestCase
    func testMultiLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "12345678", "--name", "44444", "--flag",
            "555"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("11", 1), InputArg("44444", 7)])),
            ("--flag", ArrayList<Option<InputArg>>([InputArg("324", 3), InputArg("555", 9)])),
            ("--size", ArrayList<Option<InputArg>>([InputArg("12345678", 5)]))
        ]))
    }

    @TestCase
    func testMixedArgs(): Unit {
        let parser = inputArgsParser(
            ["-a", "111", "--name", "test", "-f", "324", "--size", "100", "-b", "222", "-c", "--flag", "true"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("111", 1)])),
            ("--name", ArrayList<Option<InputArg>>([InputArg("test", 3)])),
            ("-f", ArrayList<Option<InputArg>>([InputArg("324", 5)])),
            ("--size", ArrayList<Option<InputArg>>([InputArg("100", 7)])),
            ("-b", ArrayList<Option<InputArg>>([InputArg("222", 9)])),
            ("--flag", ArrayList<Option<InputArg>>([InputArg("true", 12)])),
            ("-c", ArrayList<Option<InputArg>>([None]))
        ]))
    }

    @TestCase
    func testEmptyValueArgs(): Unit {
        let parser = inputArgsParser(["-a", "", "--empty", ""])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("", 1)])),
            ("--empty", ArrayList<Option<InputArg>>([InputArg("", 3)]))
        ]))
    }

    @TestCase
    func testSpecialCharacterValues(): Unit {
        let parser = inputArgsParser(["-s", "!@#$%^&*", "--path", "/usr/local/bin"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-s", ArrayList<Option<InputArg>>([InputArg("!@#$%^&*", 1)])),
            ("--path", ArrayList<Option<InputArg>>([InputArg("/usr/local/bin", 3)]))
        ]))
    }

    @TestCase
    func testNumberLikeArgs(): Unit {
        let parser = inputArgsParser(["-1", "value", "--2", "another"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-1", ArrayList<Option<InputArg>>([InputArg("value", 1)])),
            ("--2", ArrayList<Option<InputArg>>([InputArg("another", 3)]))
        ]))
    }

    @TestCase
    func testSingleHyphenArg(): Unit {
        let parser = inputArgsParser(["-", "standalone", "--", "double-hyphen"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 1)
        @Expect(parser.args, HashMap([
            ("-", ArrayList<Option<InputArg>>([InputArg("standalone", 1)]))
        ]))
        // Bug, 无法编译
        // @Expect(parser.positionalArgs, ArrayList<String>(["double-hyphen"]))
    }

    @TestCase
    func testBooleanLikeArgs(): Unit {
        let parser = inputArgsParser(["-t", "true", "-f", "false", "--yes", "1", "--no", "0"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-t", ArrayList<Option<InputArg>>([InputArg("true", 1)])),
            ("-f", ArrayList<Option<InputArg>>([InputArg("false", 3)])),
            ("--yes", ArrayList<Option<InputArg>>([InputArg("1", 5)])),
            ("--no", ArrayList<Option<InputArg>>([InputArg("0", 7)]))
        ]))
    }

    @TestCase
    func testMixedCaseArgs(): Unit {
        let parser = inputArgsParser(["-aBc", "lowerUPPER", "--CamelCase", "Value"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([None])),
            ("-B", ArrayList<Option<InputArg>>([None])),
            ("-c", ArrayList<Option<InputArg>>([InputArg("lowerUPPER", 1)])),
            ("--CamelCase", ArrayList<Option<InputArg>>([InputArg("Value", 3)]))
        ]))
    }

    @TestCase
    func testUnicodeArgs(): Unit {
        let parser = inputArgsParser(["-中文", "值", "--日本語", "値"])

        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-中", ArrayList<Option<InputArg>>([None])),
            ("-文", ArrayList<Option<InputArg>>([InputArg("值", 1)])),
            ("--日本語", ArrayList<Option<InputArg>>([InputArg("値", 3)]))
        ]))
    }

    @TestCase
    func testComposedShortArgs(): Unit {
        let parser = inputArgsParser("-abc", "12345678", "-ca")
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([None, None])),
            ("-b", ArrayList<Option<InputArg>>([None])),
            ("-c", ArrayList<Option<InputArg>>([InputArg("12345678", 1), None]))
        ]))
    }

    // -----------------------------------------
    // Test subcommands
    // -----------------------------------------
    @TestCase
    func testSubcommandWithShortOptions(): Unit {
        let parser = inputArgsParser(["build", "release", "-o", "output", "-v", "3"])
        @Expect(parser.subcommands, [
            InputArg("build", 0),
            InputArg("release", 1)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-o", ArrayList<Option<InputArg>>([InputArg("output", 3)])),
            ("-v", ArrayList<Option<InputArg>>([InputArg("3", 5)]))
        ]))
    }

    @TestCase
    func testSubcommandOnly(): Unit {
        let parser = inputArgsParser(["start"])
        @Expect(parser.subcommands, [
            InputArg("start", 0)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args.size, 0)
    }

    @TestCase
    func testMultiLevelSubcommand(): Unit {
        let parser = inputArgsParser(["git", "remote", "add", "origin", "--url", "git@example.com"])
        @Expect(parser.subcommands, [
            InputArg("git", 0),
            InputArg("remote", 1),
            InputArg("add", 2),
            InputArg("origin", 3)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("--url", ArrayList<Option<InputArg>>([InputArg("git@example.com", 5)]))
        ]))
    }

    @TestCase
    func testSubcommandWithMixedOptions(): Unit {
        let parser = inputArgsParser(["docker", "run", "-it", "--rm", "--name", "myapp", "-p", "8080:80"])
        @Expect(parser.subcommands, [
            InputArg("docker", 0),
            InputArg("run", 1)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("-i", ArrayList<Option<InputArg>>([None])), // 短选项无值
            ("-t", ArrayList<Option<InputArg>>([None])), // 短选项无值
            ("--rm", ArrayList<Option<InputArg>>([None])), // 长选项无值
            ("--name", ArrayList<Option<InputArg>>([InputArg("myapp", 5)])),
            ("-p", ArrayList<Option<InputArg>>([InputArg("8080:80", 7)]))
        ]))
    }

    @TestCase
    func testSubcommandWithPositionalAfterOptions(): Unit {
        let parser = inputArgsParser(["npm", "install", "--save-dev", "lodash", "express"])
        // Bug, 不知道为啥不过
        @Expect(parser.subcommands, [
            InputArg("npm", 0),
            InputArg("install", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("express", 4)
        ])
        @Expect(parser.args, HashMap([
            ("--save-dev", ArrayList<Option<InputArg>>([InputArg("lodash", 3)])) // 长选项无值
        ]))
    }

    @TestCase
    func testComplexSubcommandScenario(): Unit {
        let parser = inputArgsParser(
            ["kubectl", "apply", "-f", "deployment.yaml", "--namespace", "production", "extra-arg", "--dry-run",
                "client"])
        @Expect(parser.subcommands, [
            InputArg("kubectl", 0),
            InputArg("apply", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("extra-arg", 6)
        ])
        @Expect(parser.args, HashMap([
            ("-f", ArrayList<Option<InputArg>>([InputArg("deployment.yaml", 3)])),
            ("--namespace", ArrayList<Option<InputArg>>([InputArg("production", 5)])),
            ("--dry-run", ArrayList<Option<InputArg>>([InputArg("client", 8)]))
        ]))
    }

    // -----------------------------------------
    // Test positional arguments
    // -----------------------------------------
    @TestCase
    func testPositionalArgsAfterOption(): Unit {
        let parser = inputArgsParser(["cmd", "--flag", "value", "pos1", "pos2"])

        // Bug, 不知道为啥不过
        @Expect(parser.subcommands, [
            InputArg("cmd", 0)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("pos1", 3),
            InputArg("pos2", 4)
        ])
        @Expect(parser.args, HashMap([
            ("--flag", ArrayList<Option<InputArg>>([InputArg("value", 2)]))
        ]))
    }

    // 混合子命令、选项和位置参数
    @TestCase
    func testMixedCommandAndPositional(): Unit {
        let parser = inputArgsParser(["git", "commit", "-m", "message", "file.txt", "--amend"])

        @Expect(parser.subcommands, [
            InputArg("git", 0),
            InputArg("commit", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("file.txt", 4)
        ])
        @Expect(parser.args, HashMap([
            ("-m", ArrayList<Option<InputArg>>([InputArg("message", 3)])),
            ("--amend", ArrayList<Option<InputArg>>([None])) // 无值选项
        ]))
    }

    // 位置参数包含特殊字符
    @TestCase
    func testPositionalArgsWithSpecialChars(): Unit {
        let parser = inputArgsParser(["process", "--name", "worker", "file@1.txt", "dir/subdir"])

        @Expect(parser.subcommands, [
            InputArg("process", 0)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("file@1.txt", 3),
            InputArg("dir/subdir", 4)
        ])
        @Expect(parser.args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("worker", 2)]))
        ]))
    }

    // 边界测试：选项后无位置参数
    @TestCase
    func testNoPositionalAfterOptions(): Unit {
        let parser = inputArgsParser(["init", "--force"])

        @Expect(parser.subcommands, [
            InputArg("init", 0)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap([
            ("--force", ArrayList<Option<InputArg>>([None])) // 无值选项
        ]))
    }
}
