internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect, ExpectThrows}
import std.collection.{ArrayList, HashMap}
import cli.{inputArgsParser, InputArg, ArgMatch, Command, argLongShortCombine, Arg, argActionExec, ArgAction, 
    setPositionalArgs}
import cli.{MissingArgumentValueException, InvalidArgumentException}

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
        @Expect(parser.positionalArgs, [InputArg("double-hyphen", 3)])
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

@Test
class ArgMatchTest {
    @TestCase
    func testSingleGet(): Unit {
        let input = [
            ("name", ["user1", "user2"]),
            ("flag1", ["true"]),
            ("flag2", ["false"]),
            ("flag3", ["-1"]),
            ("flag4", ["1"])
        ]
        let argMatch = ArgMatch(HashMap(input))
        // 已存在的选项
        @Expect(argMatch.getString("name"), "user2")
        @Expect(argMatch.isEnabled("flag1"), true)
        @Expect(argMatch.isEnabled("flag2"), false)
        @Expect(argMatch.get<Int64>("flag3"), -1)
        @Expect(argMatch.get<Int64>("flag4"), 1)

        // 不存在的选项
        @ExpectThrows[NoneValueException](
            argMatch.get<Int64>("age")
        )
        @ExpectThrows[NoneValueException](
            argMatch.getString("age")
        )

        // 解析失败的选项
        @ExpectThrows[IllegalArgumentException](
            argMatch.get<Int64>("flag1")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.get<Rune>("flag2")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.get<UInt8>("flag3")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.get<Bool>("flag4")
        )
    }

    @TestCase
    func testMultiGet(): Unit {
        let input = [
            ("name", ["user1", "user2", "user3"]),
            ("flag1", ["true", "false"]),
            ("flag2", ["a", "b", "c"]),
            ("flag3", ["-1", "0.3", "0"]),
            ("flag4", ["1"])
        ]
        let argMatch = ArgMatch(HashMap(input))
        // 已存在的选项
        @Expect(argMatch.getStringArray("name"), ["user1", "user2", "user3"])
        @Expect(argMatch.getArray<Bool>("flag1"), [true, false])
        @Expect(argMatch.getStringArray("flag2"), ["a", "b", "c"])
        @Expect(argMatch.getArray<Float64>("flag3"), [-1.0, 0.3, 0.0])
        @Expect(argMatch.getArray<Int64>("flag4"), [1])

        // 不存在的选项
        @ExpectThrows[NoneValueException](
            argMatch.getStringArray("age")
        )
        @ExpectThrows[NoneValueException](
            argMatch.getArray<Bool>("age")
        )

        // 解析失败的选项
        @ExpectThrows[IllegalArgumentException](
            argMatch.getArray<Int64>("flag1")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.getArray<Rune>("flag2")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.getArray<UInt8>("flag3")
        )
        @ExpectThrows[IllegalArgumentException](
            argMatch.getArray<Bool>("flag4")
        )
    }
}

@Test
class ArgActionExecTest {
    let command = Command("test")
        .arg(Arg("verbose").action(SetTrue)) // 无值参数
        .arg(Arg("silent").action(SetFalse)) // 无值参数
        .arg(Arg("output").action(Set)) // 需要值的参数
        .arg(Arg("file").action(Append)) // 需要值的参数

    // SetTrue 参数正常情况
    @TestCase
    func testSetTrueAction(): Unit {
        // 多个无值参数
        let InputArgs = HashMap([("verbose", ArrayList<Option<InputArg>>([None, None]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["verbose"].size, 2)
        @Expect(result["verbose"].iterator().all { i => i.name == "true" })
    }

    // SetTrue 参数跟随数值情况
    @TestCase
    func testSetTrueWithValuesAction(): Unit {
        let InputArgs = HashMap(
            // 同时包含多个有值和无值参数
            [("verbose", ArrayList<Option<InputArg>>([None, None, InputArg("a", 3), InputArg("b", 4)]))])

        let (result, positionArgs) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["verbose"].size, 4)
        @Expect(result["verbose"].iterator().all { i => i.name == "true" })

        @Expect(positionArgs.size, 2)
        @Expect(positionArgs, [InputArg("a", 3), InputArg("b", 4)])
    }

    // SetFalse 参数正常情况
    @TestCase
    func testSetFalseAction(): Unit {
        let InputArgs = HashMap([("silent", ArrayList<Option<InputArg>>([None]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["silent"].size, 1)
        @Expect(result["silent"].iterator().all { i => i.name == "false" })
    }

    // SetFalse 参数跟随情况
    @TestCase
    func testSetFalseWithValuesAction(): Unit {
        let InputArgs = HashMap([("silent", ArrayList<Option<InputArg>>([None, InputArg("a", 2)]))])

        let (result, positionArgs) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["silent"].size, 2)
        @Expect(result["silent"].iterator().all { i => i.name == "false" })

        @Expect(positionArgs.size, 1)
        @Expect(positionArgs, [InputArg("a", 2)])
    }

    // Set 参数正常情况
    @TestCase
    func testSetAction(): Unit {
        let InputArgs = HashMap([("output", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["output"].size, 1)
        @Expect(result["output"][0], InputArg("file.txt", 1))
    }

    // Append 参数正常情况
    @TestCase
    func testAppendAction(): Unit {
        let InputArgs = HashMap(
            [("file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 1), InputArg("file2.txt", 2)]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["file"].size, 2)
        @Expect(result["file"][0], InputArg("file1.txt", 1))
        @Expect(result["file"][1], InputArg("file2.txt", 2))
    }

    // Set 参数有空值异常情况
    @TestCase
    func testSetWithoutValueThrows(): Unit {
        let InputArgs = HashMap([("output", ArrayList<Option<InputArg>>([None, InputArg("out1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(command, InputArgs)
        )
    }

    // Append 参数有空值异常情况
    @TestCase
    func testAppendWithoutValueThrows(): Unit {
        let InputArgs = HashMap([("file", ArrayList<Option<InputArg>>([None, InputArg("file1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(command, InputArgs)
        )
    }

    // 混合多种参数类型
    @TestCase
    func testMixedArgActions(): Unit {
        let InputArgs = HashMap(
            [
                ("verbose", ArrayList<Option<InputArg>>([None])),
                ("output", ArrayList<Option<InputArg>>([InputArg("out.txt", 1)])),
                ("silent", ArrayList<Option<InputArg>>([None, None])),
                ("file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 3), InputArg("file2.txt", 5)]))
            ]
        )

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 4)

        @Expect(result["verbose"].size, 1)
        @Expect(result["verbose"].iterator().all { i => i.name == "true" })

        @Expect(result["output"].size, 1)
        @Expect(result["output"][0], InputArg("out.txt", 1))

        @Expect(result["silent"].size, 2)
        @Expect(result["silent"].iterator().all { i => i.name == "false" })

        @Expect(result["file"].size, 2)
        @Expect(result["file"][0], InputArg("file1.txt", 3))
        @Expect(result["file"][1], InputArg("file2.txt", 5))
    }
}

@Test
class ArgLongShortCombineTest {
    @TestCase
    func testOnlyLongArgs(): Unit {
        let command = Command("").arg(Arg("output"))
        let inputArgs = HashMap([("--output", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))])

        let result = argLongShortCombine(command, inputArgs)

        @Expect(result.size, 1)
        @Expect(result["output"].size, 1)
        @Expect(result["output"], ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
    }

    @TestCase
    func testOnlyShortArgs(): Unit {
        let command = Command("").arg(Arg("output").short(r'o'))
        let inputArgs = HashMap([("-o", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))])

        let result = argLongShortCombine(command, inputArgs)

        @Expect(result.size, 1)
        @Expect(result["output"], ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
    }

    @TestCase
    func testLongAndShortArgsCombined(): Unit {
        let command = Command("").arg(Arg("verbose").short(r'v'))
        let inputArgs = HashMap(
            [("--verbose", ArrayList<Option<InputArg>>([None])), ("-v", ArrayList<Option<InputArg>>([None]))])

        let result = argLongShortCombine(command, inputArgs)

        @Expect(result.size, 1)
        @Expect(result["verbose"], ArrayList<Option<InputArg>>([None, None]))
    }

    @TestCase
    func testUndefinedArgsThrowsException(): Unit {
        let command = Command("").arg(Arg("version").short(r'v'))
        let inputArgs = HashMap(
            [
                ("--unknown", ArrayList<Option<InputArg>>([None])),
                ("-v", ArrayList<Option<InputArg>>([None, None])),
                ("--version", ArrayList<Option<InputArg>>([None]))
            ]
        )

        @ExpectThrows[InvalidArgumentException](
            argLongShortCombine(command, inputArgs)
        )
    }

    @TestCase
    func testEmptyInput(): Unit {
        let command = Command("").arg(Arg("debug").short(r'd'))
        let inputArgs = HashMap<String, ArrayList<Option<InputArg>>>()

        let result = argLongShortCombine(command, inputArgs)

        @Expect(result.isEmpty())
    }

    @TestCase
    func testRepeatedLongAndShortArgs(): Unit {
        let command = Command("").arg(Arg("level").short(r'l'))
        let inputArgs = HashMap(
            [("--level", ArrayList<Option<InputArg>>([InputArg("1", 1), InputArg("2", 3)])),
                ("-l", ArrayList<Option<InputArg>>([InputArg("3", 5)]))])

        let result = argLongShortCombine(command, inputArgs)

        @Expect(result["level"], ArrayList<Option<InputArg>>([
            InputArg("1", 1),
            InputArg("2", 3),
            InputArg("3", 5)
        ]))
    }

    @TestCase
    func testOnlyPositionalArgs() {
        let command = Command("").arg(Arg("x").positionalArgsSet(true, 0, 1..1))

        // 测试：test --x 1
        @ExpectThrows[InvalidArgumentException](argLongShortCombine(command, HashMap([("x", ArrayList([Some(InputArg("1", 1))]))])))
    }
}

@Test
class SetPositionalArgsTest {
    // positionalArgsSet有两种传参方式，效果是一样的，因此使用参数化测试简化代码
    @TestCase[command in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 1 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 1, max: 1)) ]]
    func testSinglePositionalArg(command: Command) {
        // 示例：test 1
        @Expect(HashMap([("x", ArrayList([InputArg("1", 1)]))]), setPositionalArgs(command, HashMap(), [InputArg("1", 1)]))
        // 示例: test --x 1 2
        @Expect(HashMap([("x", ArrayList([InputArg("1", 1), InputArg("2", 2)]))]), setPositionalArgs(command, HashMap([("x", ArrayList([InputArg("1", 1)]))]), [InputArg("2", 2)]))
        // 示例: test --x 2 1
        @Expect(HashMap([("x", ArrayList([InputArg("2", 1), InputArg("1", 2)]))]), setPositionalArgs(command, HashMap([("x", ArrayList([InputArg("2", 1)]))]), [InputArg("1", 2)]))
    }

    @TestCase[command in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 1 .. 1)).arg(Arg("y").positionalArgsSet(false, 1, 1 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 1, max: 1)).arg(Arg("y").positionalArgsSet(false, 1, min: 1, max: 1)) ]]
    func testMultiPositionalArgs(command: Command) {
        // 示例：test 1 2
        @Expect(
        HashMap([
            ("x", ArrayList([InputArg("1", 1)])),
            ("y", ArrayList([InputArg("2", 2)]))
        ]), 
        setPositionalArgs(command, HashMap(), [
            InputArg("1", 1),
            InputArg("2", 2)
        ]))

        // 示例：test --x 1 --y 2 3 4
        @Expect(
        HashMap([
            ("x", ArrayList([InputArg("1", 1), InputArg("3", 3)])),
            ("y", ArrayList([InputArg("2", 2), InputArg("4", 4)]))
        ]), 
        setPositionalArgs(command, HashMap([
            ("x", ArrayList([InputArg("1", 1)])),
            ("y", ArrayList([InputArg("2", 2)]))
        ]), [InputArg("3", 3), InputArg("4", 4)]))

        // 示例：test 1 2 --x 3 --y 4
        @Expect(
        HashMap([
            ("x", ArrayList([InputArg("1", 1), InputArg("3", 3)])),
            ("y", ArrayList([InputArg("2", 2), InputArg("4", 4)]))
        ]), 
        setPositionalArgs(command, HashMap([
            ("x", ArrayList([InputArg("3", 3)])),
            ("y", ArrayList([InputArg("4", 4)]))
        ]), [InputArg("1", 1), InputArg("2", 2)]))

        // 示例：test --x 1 2 3 --y 4
        @Expect(
        HashMap([
            ("x", ArrayList([InputArg("1", 1), InputArg("2", 2)])),
            ("y", ArrayList([InputArg("3", 3), InputArg("4", 4)]))
        ]), 
        setPositionalArgs(command, HashMap([
            ("x", ArrayList([InputArg("1", 1)])),
            ("y", ArrayList([InputArg("4", 4)]))
        ]), [InputArg("2", 2), InputArg("3", 3)]))
    }

    @TestCase[
        command0 in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 0 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 0, max: 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, max: 1)) ], 
        command1 in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 1 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 1, max: 1)) ], 
        command2 in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 1 .. 2)).arg(Arg("y").positionalArgsSet(false, 1, 1 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 1, max: 2)).arg(Arg("y").positionalArgsSet(false, 1, min: 1, max: 1)) ], 
    // todo, 当前似乎无法添加多于3个参数，暂时没法添加(传参范围和传参最大/小值共存测试)、(只填写传参最小值测试)，等问题修复后需要加上
    ]
    func testInputCountRange(command0: Command, command1: Command, command2: Command) {
        // 示例：test
        @Expect(HashMap<String, ArrayList<InputArg>>(), setPositionalArgs(command0, HashMap(), []))

        // 示例：test
        @ExpectThrows[IllegalArgumentException](setPositionalArgs(command1, HashMap(), []))
        @ExpectThrows[IllegalArgumentException](setPositionalArgs(command1, HashMap(), []))

        // 示例：test 1
        @Expect(HashMap([
            ("x", ArrayList([InputArg("1", 1)]))
        ]), setPositionalArgs(command1, HashMap(), [InputArg("1", 1)]))

        // 示例：test 1 2
        @ExpectThrows[InvalidArgumentException](setPositionalArgs(command1, HashMap(), [InputArg("1", 1), InputArg("2", 2)]))

        // 测试位置参数不连续时，应该传给第二个参数的位置参数，是否仍然被传给第一个
        // 正确情况是由于不连续，x只收到1个，y收到2个，因为y设置了最大接收数量为1，所以会抛出异常
        // 示例：test 1 --x 2 3 4
        @ExpectThrows[InvalidArgumentException](setPositionalArgs(command2, HashMap([("x", ArrayList([InputArg("2", 2)]))]), [InputArg("1", 1), InputArg("3", 3), InputArg("4", 4)]))
    }
}

@Test
class OnlyShortArgsTest {
    @TestCase
    func testDuplicateShortArgs() {
        @ExpectThrows[IllegalStateException](
            Arg(r't').short(r'b')
        )
        @ExpectThrows[IllegalStateException](
            Arg(r'a').short(r'c')
        )
    }
}
