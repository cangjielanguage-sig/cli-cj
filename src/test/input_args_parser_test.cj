protected package cli.test

import std.unittest.*
import std.unittest.testmacro.*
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("a", ArrayList([InputArg("111", 1)])),
            ("f", ArrayList([InputArg("324", 3)]))
        ]))
    }

    @TestCase
    func testLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "112345678"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("name", ArrayList([InputArg("11", 1)])),
            ("flag", ArrayList([InputArg("324", 3)])),
            ("size", ArrayList([InputArg("112345678", 5)]))
        ]))
    }

    @TestCase
    func testMultiShortArgs(): Unit {
        let parser = inputArgsParser(["-a", "11", "-b", "222", "-a", "22", "-b", "333", "-a", "444"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("a", ArrayList([InputArg("11", 1), InputArg("22", 5), InputArg("444", 9)])),
            ("b", ArrayList([InputArg("222", 3), InputArg("333", 7)]))
        ]))
    }

    @TestCase
    func testMultiLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "12345678", "--name", "44444", "--flag",
            "555"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("name", ArrayList([InputArg("11", 1), InputArg("44444", 7)])),
            ("flag", ArrayList([InputArg("324", 3), InputArg("555", 9)])),
            ("size", ArrayList([InputArg("12345678", 5)]))
        ]))
    }

    @TestCase
    func testMixedArgs(): Unit {
        let parser = inputArgsParser(["-a", "111", "--name", "test", "-f", "324", "--size", "100", "-b", "222", "--flag", "true"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("a", ArrayList([InputArg("111", 1)])),
            ("name", ArrayList([InputArg("test", 3)])),
            ("f", ArrayList([InputArg("324", 5)])),
            ("size", ArrayList([InputArg("100", 7)])),
            ("b", ArrayList([InputArg("222", 9)])),
            ("flag", ArrayList([InputArg("true", 11)]))
        ]))
    }

    @TestCase
    func testEmptyValueArgs(): Unit {
        let parser = inputArgsParser(["-a", "", "--empty", ""])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("a", ArrayList([InputArg("", 1)])),
            ("empty", ArrayList([InputArg("", 3)]))
        ]))
    }

    @TestCase
    func testSpecialCharacterValues(): Unit {
        let parser = inputArgsParser(["-s", "!@#$%^&*", "--path", "/usr/local/bin"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("s", ArrayList([InputArg("!@#$%^&*", 1)])),
            ("path", ArrayList([InputArg("/usr/local/bin", 3)]))
        ]))
    }

    @TestCase
    func testNumberLikeArgs(): Unit {
        let parser = inputArgsParser(["-1", "value", "--2", "another"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("1", ArrayList([InputArg("value", 1)])),
            ("2", ArrayList([InputArg("another", 3)]))
        ]))
    }

    @TestCase
    func testSingleHyphenArg(): Unit {
        let parser = inputArgsParser(["-", "standalone", "--", "double-hyphen"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        println(parser.args)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("", ArrayList([InputArg("standalone", 1), InputArg("double-hyphen", 3)]))
        ]))
    }

    @TestCase
    func testBooleanLikeArgs(): Unit {
        let parser = inputArgsParser(["-t", "true", "-f", "false", "--yes", "1", "--no", "0"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("t", ArrayList([InputArg("true", 1)])),
            ("f", ArrayList([InputArg("false", 3)])),
            ("yes", ArrayList([InputArg("1", 5)])),
            ("no", ArrayList([InputArg("0", 7)]))
        ]))
    }

    @TestCase
    func testMixedCaseArgs(): Unit {
        let parser = inputArgsParser(["-aBc", "lowerUPPER", "--CamelCase", "Value"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("aBc", ArrayList([InputArg("lowerUPPER", 1)])),
            ("CamelCase", ArrayList([InputArg("Value", 3)]))
        ]))
    }

    @TestCase
    func testUnicodeArgs(): Unit {
        let parser = inputArgsParser(["-中文", "值", "--日本語", "値"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("中文", ArrayList([InputArg("值", 1)])),
            ("日本語", ArrayList([InputArg("値", 3)]))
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("o", ArrayList([InputArg("output", 3)])),
            ("v", ArrayList([InputArg("3", 5)]))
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("url", ArrayList([InputArg("git@example.com", 5)]))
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("it", ArrayList([InputArg("", 2)])),  // 短选项无值
            ("rm", ArrayList([InputArg("", 3)])),  // 长选项无值
            ("name", ArrayList([InputArg("myapp", 5)])),
            ("p", ArrayList([InputArg("8080:80", 7)]))
        ]))
    }

    @TestCase
    func testSubcommandWithPositionalAfterOptions(): Unit {
        let parser = inputArgsParser(["npm", "install", "--save-dev", "lodash", "express"])
        @Expect(parser.subcommands, [
            InputArg("npm", 0),
            InputArg("install", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("express", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("save-dev", ArrayList([InputArg("lodash", 3)]))  // 长选项无值
        ]))
    }

    @TestCase
    func testComplexSubcommandScenario(): Unit {
        let parser = inputArgsParser([
            "kubectl", "apply", "-f", "deployment.yaml",
            "--namespace", "production",
            "extra-arg",
            "--dry-run", "client"
        ])
        @Expect(parser.subcommands, [
            InputArg("kubectl", 0),
            InputArg("apply", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("extra-arg", 6)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("f", ArrayList([InputArg("deployment.yaml", 3)])),
            ("namespace", ArrayList([InputArg("production", 5)])),
            ("dry-run", ArrayList([InputArg("client", 8)]))
        ]))
    }

    // -----------------------------------------
    // Test positional arguments
    // -----------------------------------------
    @TestCase
    func testPositionalArgsAfterOption(): Unit {
        let parser = inputArgsParser(["cmd", "--flag", "value", "pos1", "pos2"])
        
        @Expect(parser.subcommands, [
            InputArg("cmd", 0)
        ])
        @Expect(parser.positionalArgs, [
            InputArg("pos1", 3),
            InputArg("pos2", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("flag", ArrayList([InputArg("value", 2)]))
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("m", ArrayList([InputArg("message", 3)])),
            ("amend", ArrayList([InputArg("", 5)])) // 无值选项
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("name", ArrayList([InputArg("worker", 2)]))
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
        @Expect(parser.args, HashMap<String, ArrayList<InputArg>>([
            ("force", ArrayList([InputArg("", 1)])) // 无值选项
        ]))
    }
}
