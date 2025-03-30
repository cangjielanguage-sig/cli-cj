protected package cli.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.{ArrayList, HashMap}
import cli.{inputArgsParser, InputArgs}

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
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("a", ArrayList([InputArgs("111", 1)])),
            ("f", ArrayList([InputArgs("324", 3)]))
        ]))
    }

    @TestCase
    func testLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "112345678"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("name", ArrayList([InputArgs("11", 1)])),
            ("flag", ArrayList([InputArgs("324", 3)])),
            ("size", ArrayList([InputArgs("112345678", 5)]))
        ]))
    }

    @TestCase
    func testMultiShortArgs(): Unit {
        let parser = inputArgsParser(["-a", "11", "-b", "222", "-a", "22", "-b", "333", "-a", "444"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("a", ArrayList([InputArgs("11", 1), InputArgs("22", 5), InputArgs("444", 9)])),
            ("b", ArrayList([InputArgs("222", 3), InputArgs("333", 7)]))
        ]))
    }

    @TestCase
    func testMultiLongArgs(): Unit {
        let parser = inputArgsParser(["--name", "11", "--flag", "324", "--size", "12345678", "--name", "44444", "--flag",
            "555"])
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("name", ArrayList([InputArgs("11", 1), InputArgs("44444", 7)])),
            ("flag", ArrayList([InputArgs("324", 3), InputArgs("555", 9)])),
            ("size", ArrayList([InputArgs("12345678", 5)]))
        ]))
    }

    @TestCase
    func testMixedArgs(): Unit {
        let parser = inputArgsParser(["-a", "111", "--name", "test", "-f", "324", "--size", "100", "-b", "222", "--flag", "true"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("a", ArrayList([InputArgs("111", 1)])),
            ("name", ArrayList([InputArgs("test", 3)])),
            ("f", ArrayList([InputArgs("324", 5)])),
            ("size", ArrayList([InputArgs("100", 7)])),
            ("b", ArrayList([InputArgs("222", 9)])),
            ("flag", ArrayList([InputArgs("true", 11)]))
        ]))
    }

    @TestCase
    func testEmptyValueArgs(): Unit {
        let parser = inputArgsParser(["-a", "", "--empty", ""])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("a", ArrayList([InputArgs("", 1)])),
            ("empty", ArrayList([InputArgs("", 3)]))
        ]))
    }

    @TestCase
    func testSpecialCharacterValues(): Unit {
        let parser = inputArgsParser(["-s", "!@#$%^&*", "--path", "/usr/local/bin"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("s", ArrayList([InputArgs("!@#$%^&*", 1)])),
            ("path", ArrayList([InputArgs("/usr/local/bin", 3)]))
        ]))
    }

    @TestCase
    func testNumberLikeArgs(): Unit {
        let parser = inputArgsParser(["-1", "value", "--2", "another"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("1", ArrayList([InputArgs("value", 1)])),
            ("2", ArrayList([InputArgs("another", 3)]))
        ]))
    }

    @TestCase
    func testSingleHyphenArg(): Unit {
        let parser = inputArgsParser(["-", "standalone", "--", "double-hyphen"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        println(parser.args)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("", ArrayList([InputArgs("standalone", 1), InputArgs("double-hyphen", 3)]))
        ]))
    }

    @TestCase
    func testBooleanLikeArgs(): Unit {
        let parser = inputArgsParser(["-t", "true", "-f", "false", "--yes", "1", "--no", "0"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("t", ArrayList([InputArgs("true", 1)])),
            ("f", ArrayList([InputArgs("false", 3)])),
            ("yes", ArrayList([InputArgs("1", 5)])),
            ("no", ArrayList([InputArgs("0", 7)]))
        ]))
    }

    @TestCase
    func testMixedCaseArgs(): Unit {
        let parser = inputArgsParser(["-aBc", "lowerUPPER", "--CamelCase", "Value"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("aBc", ArrayList([InputArgs("lowerUPPER", 1)])),
            ("CamelCase", ArrayList([InputArgs("Value", 3)]))
        ]))
    }

    @TestCase
    func testUnicodeArgs(): Unit {
        let parser = inputArgsParser(["-中文", "值", "--日本語", "値"])
        
        @Expect(parser.subcommands.size, 0)
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("中文", ArrayList([InputArgs("值", 1)])),
            ("日本語", ArrayList([InputArgs("値", 3)]))
        ]))
    }

    // -----------------------------------------
    // Test subcommands
    // -----------------------------------------
    @TestCase
    func testSubcommandWithShortOptions(): Unit {
        let parser = inputArgsParser(["build", "release", "-o", "output", "-v", "3"])
        @Expect(parser.subcommands, [
            InputArgs("build", 0),
            InputArgs("release", 1)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("o", ArrayList([InputArgs("output", 3)])),
            ("v", ArrayList([InputArgs("3", 5)]))
        ]))
    }

    @TestCase
    func testSubcommandOnly(): Unit {
        let parser = inputArgsParser(["start"])
        @Expect(parser.subcommands, [
            InputArgs("start", 0)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args.size, 0)
    }

    @TestCase
    func testMultiLevelSubcommand(): Unit {
        let parser = inputArgsParser(["git", "remote", "add", "origin", "--url", "git@example.com"])
        @Expect(parser.subcommands, [
            InputArgs("git", 0),
            InputArgs("remote", 1),
            InputArgs("add", 2),
            InputArgs("origin", 3)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("url", ArrayList([InputArgs("git@example.com", 5)]))
        ]))
    }

    @TestCase
    func testSubcommandWithMixedOptions(): Unit {
        let parser = inputArgsParser(["docker", "run", "-it", "--rm", "--name", "myapp", "-p", "8080:80"])
        @Expect(parser.subcommands, [
            InputArgs("docker", 0),
            InputArgs("run", 1)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("it", ArrayList([InputArgs("", 2)])),  // 短选项无值
            ("rm", ArrayList([InputArgs("", 3)])),  // 长选项无值
            ("name", ArrayList([InputArgs("myapp", 5)])),
            ("p", ArrayList([InputArgs("8080:80", 7)]))
        ]))
    }

    @TestCase
    func testSubcommandWithPositionalAfterOptions(): Unit {
        let parser = inputArgsParser(["npm", "install", "--save-dev", "lodash", "express"])
        @Expect(parser.subcommands, [
            InputArgs("npm", 0),
            InputArgs("install", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArgs("express", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("save-dev", ArrayList([InputArgs("lodash", 3)]))  // 长选项无值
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
            InputArgs("kubectl", 0),
            InputArgs("apply", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArgs("extra-arg", 6)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("f", ArrayList([InputArgs("deployment.yaml", 3)])),
            ("namespace", ArrayList([InputArgs("production", 5)])),
            ("dry-run", ArrayList([InputArgs("client", 8)]))
        ]))
    }

    // -----------------------------------------
    // Test positional arguments
    // -----------------------------------------
    @TestCase
    func testPositionalArgsAfterOption(): Unit {
        let parser = inputArgsParser(["cmd", "--flag", "value", "pos1", "pos2"])
        
        @Expect(parser.subcommands, [
            InputArgs("cmd", 0)
        ])
        @Expect(parser.positionalArgs, [
            InputArgs("pos1", 3),
            InputArgs("pos2", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("flag", ArrayList([InputArgs("value", 2)]))
        ]))
    }

    // 混合子命令、选项和位置参数
    @TestCase
    func testMixedCommandAndPositional(): Unit {
        let parser = inputArgsParser(["git", "commit", "-m", "message", "file.txt", "--amend"])
        
        @Expect(parser.subcommands, [
            InputArgs("git", 0),
            InputArgs("commit", 1)
        ])
        @Expect(parser.positionalArgs, [
            InputArgs("file.txt", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("m", ArrayList([InputArgs("message", 3)])),
            ("amend", ArrayList([InputArgs("", 5)])) // 无值选项
        ]))
    }

    // 位置参数包含特殊字符
    @TestCase
    func testPositionalArgsWithSpecialChars(): Unit {
        let parser = inputArgsParser(["process", "--name", "worker", "file@1.txt", "dir/subdir"])
        
        @Expect(parser.subcommands, [
            InputArgs("process", 0)
        ])
        @Expect(parser.positionalArgs, [
            InputArgs("file@1.txt", 3),
            InputArgs("dir/subdir", 4)
        ])
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("name", ArrayList([InputArgs("worker", 2)]))
        ]))
    }

    // 边界测试：选项后无位置参数
    @TestCase
    func testNoPositionalAfterOptions(): Unit {
        let parser = inputArgsParser(["init", "--force"])
        
        @Expect(parser.subcommands, [
            InputArgs("init", 0)
        ])
        @Expect(parser.positionalArgs.size, 0)
        @Expect(parser.args, HashMap<String, ArrayList<InputArgs>>([
            ("force", ArrayList([InputArgs("", 1)])) // 无值选项
        ]))
    }
}
