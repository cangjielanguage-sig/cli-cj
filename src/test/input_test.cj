internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect, ExpectThrows}
import std.collection.{ArrayList, HashMap}
import cli.{inputArgsParser, InputArg, ArgMatch, Command, argLongShortCombine, Arg, argActionExec, ArgAction, 
    setPositionalArgs, targetCommandMatch}
import cli.{MissingArgumentValueException, InvalidArgumentException}

@Test
class InputArgsParserTest {
    // -----------------------------------------
    // Test args
    // -----------------------------------------
    @TestCase
    func testShortArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-a", "111", "-f", "324"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("111", 1)])),
            ("-f", ArrayList<Option<InputArg>>([InputArg("324", 3)]))
        ]))
    }

    @TestCase
    func testLongArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["--name", "11", "--flag", "324", "--size", "112345678"])
        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("11", 1)])),
            ("--flag", ArrayList<Option<InputArg>>([InputArg("324", 3)])),
            ("--size", ArrayList<Option<InputArg>>([InputArg("112345678", 5)]))
        ]))
    }

    @TestCase
    func testMultiShortArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-a", "11", "-b", "222", "-c", "-a", "22", "-b", "333", "-a",
            "444", "-c"])
        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("11", 1), InputArg("22", 6), InputArg("444", 10)])),
            ("-b", ArrayList<Option<InputArg>>([InputArg("222", 3), InputArg("333", 8)])),
            ("-c", ArrayList<Option<InputArg>>([None, None]))
        ]))
    }

    @TestCase
    func testMultiLongArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(
            ["--name", "11", "--flag", "324", "--size", "12345678", "--name", "44444", "--flag", "555"])
        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("11", 1), InputArg("44444", 7)])),
            ("--flag", ArrayList<Option<InputArg>>([InputArg("324", 3), InputArg("555", 9)])),
            ("--size", ArrayList<Option<InputArg>>([InputArg("12345678", 5)]))
        ]))
    }

    @TestCase
    func testMixedArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(
            ["-a", "111", "--name", "test", "-f", "324", "--size", "100", "-b", "222", "-c", "--flag", "true"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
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
        let (args, positionalArgs) = inputArgsParser(["-a", "", "--empty", ""])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([InputArg("", 1)])),
            ("--empty", ArrayList<Option<InputArg>>([InputArg("", 3)]))
        ]))
    }

    @TestCase
    func testSpecialCharacterValues(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-s", "!@#$%^&*", "--path", "/usr/local/bin"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-s", ArrayList<Option<InputArg>>([InputArg("!@#$%^&*", 1)])),
            ("--path", ArrayList<Option<InputArg>>([InputArg("/usr/local/bin", 3)]))
        ]))
    }

    @TestCase
    func testNumberLikeArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-1", "value", "--2", "another"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-1", ArrayList<Option<InputArg>>([InputArg("value", 1)])),
            ("--2", ArrayList<Option<InputArg>>([InputArg("another", 3)]))
        ]))
    }

    @TestCase
    func testSingleHyphenArg(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-", "standalone", "--", "double-hyphen"])

        @Expect(positionalArgs.size, 1)
        @Expect(args, HashMap([
            ("-", ArrayList<Option<InputArg>>([InputArg("standalone", 1)]))
        ]))
        @Expect(positionalArgs, [InputArg("double-hyphen", 3)])
    }

    @TestCase
    func testBooleanLikeArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-t", "true", "-f", "false", "--yes", "1", "--no", "0"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-t", ArrayList<Option<InputArg>>([InputArg("true", 1)])),
            ("-f", ArrayList<Option<InputArg>>([InputArg("false", 3)])),
            ("--yes", ArrayList<Option<InputArg>>([InputArg("1", 5)])),
            ("--no", ArrayList<Option<InputArg>>([InputArg("0", 7)]))
        ]))
    }

    @TestCase
    func testMixedCaseArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-aBc", "lowerUPPER", "--CamelCase", "Value"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([None])),
            ("-B", ArrayList<Option<InputArg>>([None])),
            ("-c", ArrayList<Option<InputArg>>([InputArg("lowerUPPER", 1)])),
            ("--CamelCase", ArrayList<Option<InputArg>>([InputArg("Value", 3)]))
        ]))
    }

    @TestCase
    func testUnicodeArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser(["-中文", "值", "--日本語", "値"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-中", ArrayList<Option<InputArg>>([None])),
            ("-文", ArrayList<Option<InputArg>>([InputArg("值", 1)])),
            ("--日本語", ArrayList<Option<InputArg>>([InputArg("値", 3)]))
        ]))
    }

    @TestCase
    func testComposedShortArgs(): Unit {
        let (args, positionalArgs) = inputArgsParser("-abc", "12345678", "-ca")
        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
            ("-a", ArrayList<Option<InputArg>>([None, None])),
            ("-b", ArrayList<Option<InputArg>>([None])),
            ("-c", ArrayList<Option<InputArg>>([InputArg("12345678", 1), None]))
        ]))
    }

    // -----------------------------------------
    // Test positional arguments
    // -----------------------------------------
    @TestCase
    func testPositionalArgsAfterOption(): Unit {
        let (args, positionalArgs) = inputArgsParser(["pos1", "--flag", "value", "pos2", "pos3"])

        @Expect(positionalArgs, [
            InputArg("pos1", 0),
            InputArg("pos2", 3),
            InputArg("pos3", 4)
        ])
        @Expect(args, HashMap([
            ("--flag", ArrayList<Option<InputArg>>([InputArg("value", 2)]))
        ]))
    }

    // 位置参数包含特殊字符
    @TestCase
    func testPositionalArgsWithSpecialChars(): Unit {
        let (args, positionalArgs) = inputArgsParser(["--name", "worker", "file@1.txt", "dir/subdir"])

        @Expect(positionalArgs, [
            InputArg("file@1.txt", 2),
            InputArg("dir/subdir", 3)
        ])
        @Expect(args, HashMap([
            ("--name", ArrayList<Option<InputArg>>([InputArg("worker", 1)]))
        ]))
    }

    // 边界测试：选项后无位置参数
    @TestCase
    func testNoPositionalAfterOptions(): Unit {
        let (args, positionalArgs) = inputArgsParser(["--force"])

        @Expect(positionalArgs.size, 0)
        @Expect(args, HashMap([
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
        @Expect(argMatch.get<String>("name"), "user2")
        @Expect(argMatch.isEnabled("flag1"), true)
        @Expect(argMatch.isEnabled("flag2"), false)
        @Expect(argMatch.get<Int64>("flag3"), -1)
        @Expect(argMatch.get<Int64>("flag4"), 1)

        // 不存在的选项
        @ExpectThrows[NoneValueException](
            argMatch.get<Int64>("age")
        )
        @ExpectThrows[NoneValueException](
            argMatch.get<String>("age")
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
        @Expect(argMatch.getArray<String>("name"), ["user1", "user2", "user3"])
        @Expect(argMatch.getArray<Bool>("flag1"), [true, false])
        @Expect(argMatch.getArray<String>("flag2"), ["a", "b", "c"])
        @Expect(argMatch.getArray<Float64>("flag3"), [-1.0, 0.3, 0.0])
        @Expect(argMatch.getArray<Int64>("flag4"), [1])

        // 不存在的选项
        @ExpectThrows[NoneValueException](
            argMatch.getArray<String>("age")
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

    @TestCase[command0 in [ Command("").arg(Arg("x").positionalArgsSet(false, 0, 0 .. 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, min: 0, max: 1)), Command("").arg(Arg("x").positionalArgsSet(false, 0, max: 1)) ], 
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

@Test
class NoArgsActionCommandTest {
    @TestCase
    func testNoArgsActionSingleArg(): Unit {
        let command = Command("test").arg(Arg("verbose").action(SetTrue)).noInputBuild("--verbose").action {
            args => @Expect(args.isEnabled("verbose"), true)
        }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithMultipleArgs(): Unit {
        let command = Command("test")
            .arg(Arg("output").action(Set))
            .arg(Arg("debug").action(SetTrue))
            .noInputBuild("--output", "result.txt", "--debug")
            .action {
                args =>
                    @Expect(args.get<String>("output"), "result.txt")
                    @Expect(args.isEnabled("debug"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithSubcommands(): Unit {
        let subcommand = Command("sub").arg(Arg("flag").action(SetTrue)).noInputBuild("--flag").action {
            args => @Expect(args.isEnabled("flag"), true)
        }

        let rootCommand = Command("main").subcommand(subcommand).action {_ =>}

        rootCommand.build("sub")
    }

    @TestCase
    func testNoArgsActionIndexAdjustment(): Unit {
        let command = Command("test")
            .arg(Arg("file").action(Append))
            .arg(Arg("count").action(Set))
            .noInputBuild("--file", "file1.txt", "--file", "file2.txt", "--count", "5")
            .action {
                args =>
                    let files = args.getArray<String>("file")
                    @Expect(files.size, 2)
                    @Expect(files[0], "file1.txt")
                    @Expect(files[1], "file2.txt")
                    @Expect(args.get<Int64>("count"), 5)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithShortOptions(): Unit {
        let command = Command("test")
            .arg(Arg("config").short(r'c').action(Set))
            .arg(Arg("output").short(r'o').action(Set))
            .arg(Arg("verbose").short(r'v').action(SetTrue))
            .noInputBuild("-c", "config.json", "-o", "result.txt", "-v")
            .action {
                args =>
                    @Expect(args.get<String>("config"), "config.json")
                    @Expect(args.get<String>("output"), "result.txt")
                    @Expect(args.isEnabled("verbose"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithPositionalArgs(): Unit {
        let command = Command("test")
            .arg(Arg("files").positionalArgsSet(false, 0, 1..3))
            .arg(Arg("verbose").action(SetTrue))
            .noInputBuild("file1.txt", "file2.txt", "--verbose")
            .action {
                args =>
                    let files = args.getArray<String>("files")
                    @Expect(files.size, 2)
                    @Expect(files[0], "file1.txt")
                    @Expect(files[1], "file2.txt")
                    @Expect(args.isEnabled("verbose"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithMixedShortAndLongOptions(): Unit {
        let command = Command("test")
            .arg(Arg("config").short(r'c').action(Set))
            .arg(Arg("output").action(Set))
            .arg(Arg("debug").short(r'd').action(SetTrue))
            .noInputBuild("-c", "app.conf", "--output", "/tmp/out", "-d")
            .action {
                args =>
                    @Expect(args.get<String>("config"), "app.conf")
                    @Expect(args.get<String>("output"), "/tmp/out")
                    @Expect(args.isEnabled("debug"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithBooleanFlags(): Unit {
        let command = Command("test")
            .arg(Arg("verbose").short(r'v').action(SetTrue))
            .arg(Arg("quiet").short(r'q').action(SetTrue))
            .arg(Arg("debug").short(r'd').action(SetTrue))
            .noInputBuild("-v", "-q", "-d")
            .action {
                args =>
                    @Expect(args.isEnabled("verbose"), true)
                    @Expect(args.isEnabled("quiet"), true)
                    @Expect(args.isEnabled("debug"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithAppendAction(): Unit {
        let command = Command("test")
            .arg(Arg("files").action(Append))
            .arg(Arg("verbose").action(SetTrue))
            .noInputBuild("--files", "file1.txt", "--files", "file2.txt", "--verbose", "--files", "file3.txt")
            .action {
                args =>
                    let files = args.getArray<String>("files")
                    @Expect(files.size, 3)
                    @Expect(files[0], "file1.txt")
                    @Expect(files[1], "file2.txt")
                    @Expect(files[2], "file3.txt")
                    @Expect(args.isEnabled("verbose"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithSetFalseAction(): Unit {
        let command = Command("test")
            .arg(Arg("silent").action(SetFalse))
            .arg(Arg("quiet").action(SetFalse))
            .noInputBuild("--silent", "--quiet")
            .action {
                args =>
                    @Expect(args.isEnabled("silent"), false)
                    @Expect(args.isEnabled("quiet"), false)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithComplexNestedSubcommands(): Unit {
        let nestedCommand = Command("nested").arg(Arg("deep").action(SetTrue)).noInputBuild("--deep").action {
            args => @Expect(args.isEnabled("deep"), true)
        }

        let subCommand = Command("sub")
            .subcommand(nestedCommand)
            .arg(Arg("flag").action(SetTrue))
            .noInputBuild("--flag")
            .action {
                args => @Expect(args.isEnabled("flag"), true)
            }

        let rootCommand = Command("main").subcommand(subCommand).action {_ =>}

        rootCommand.build("sub", "nested")
    }

    @TestCase
    func testNoArgsActionWithRequiredArgs(): Unit {
        let command = Command("test")
            .arg(Arg("input").action(Set).required(true))
            .arg(Arg("output").action(Set).required(true))
            .noInputBuild("--input", "data.txt", "--output", "result.txt")
            .action {
                args =>
                    @Expect(args.get<String>("input"), "data.txt")
                    @Expect(args.get<String>("output"), "result.txt")
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithDefaultValues(): Unit {
        let command = Command("test")
            .arg(Arg("format").action(Set).defaultValue(["json"]))
            .arg(Arg("verbose").action(SetTrue))
            .noInputBuild("--verbose")
            .action {
                args =>
                    // Default value should be used when not specified in noArgsAction
                    @Expect(args.get<String>("format"), "json")
                    @Expect(args.isEnabled("verbose"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithSpecialCharacters(): Unit {
        let command = Command("test")
            .arg(Arg("path").action(Set))
            .arg(Arg("pattern").action(Set))
            .noInputBuild("--path", "/usr/local/bin", "--pattern", "*.txt")
            .action {
                args =>
                    @Expect(args.get<String>("path"), "/usr/local/bin")
                    @Expect(args.get<String>("pattern"), "*.txt")
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithNumericValues(): Unit {
        let command = Command("test")
            .arg(Arg("count").action(Set))
            .arg(Arg("threshold").action(Set))
            .arg(Arg("verbose").action(SetTrue))
            .noInputBuild("--count", "42", "--threshold", "3.14", "--verbose")
            .action {
                args =>
                    @Expect(args.get<String>("count"), "42")
                    @Expect(args.get<String>("threshold"), "3.14")
                    @Expect(args.isEnabled("verbose"), true)
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithUnicodeValues(): Unit {
        let command = Command("test")
            .arg(Arg("name").action(Set))
            .arg(Arg("description").action(Set))
            .noInputBuild("--name", "测试", "--description", "这是一个测试")
            .action {
                args =>
                    @Expect(args.get<String>("name"), "测试")
                    @Expect(args.get<String>("description"), "这是一个测试")
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithEmptyStringValues(): Unit {
        let command = Command("test")
            .arg(Arg("title").action(Set))
            .arg(Arg("message").action(Set))
            .noInputBuild("--title", "", "--message", "")
            .action {
                args =>
                    @Expect(args.get<String>("title"), "")
                    @Expect(args.get<String>("message"), "")
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionWithSpacesInValues(): Unit {
        let command = Command("test")
            .arg(Arg("title").action(Set))
            .arg(Arg("description").action(Set))
            .noInputBuild("--title", "Hello World", "--description", "This is a test description")
            .action {
                args =>
                    @Expect(args.get<String>("title"), "Hello World")
                    @Expect(args.get<String>("description"), "This is a test description")
            }

        command.build([])
    }

    @TestCase
    func testNoArgsActionChaining(): Unit {
        let command = Command("test")
            .arg(Arg("verbose").action(SetTrue))
            .arg(Arg("debug").action(SetTrue))
            .noInputBuild("--verbose")
            .noInputBuild("--debug")
            .action {
                args =>
                    // The last noArgsAction should take precedence
                    @Expect(args.isEnabled("verbose"), false)
                    @Expect(args.isEnabled("debug"), true)
            }

        command.build([])
    }
}

@Test
class TargetCommandMatchTest {
    // Test basic subcommand extraction
    @TestCase
    func testBasicSubcommandExtraction(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "arg1", "arg2"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, ["arg1", "arg2"])
    }

    // Test nested subcommand extraction
    @TestCase
    func testNestedSubcommandExtraction(): Unit {
        let nestedCommand = Command("nested")
        let subcommand = Command("sub").subcommand(nestedCommand)
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "nested", "arg1", "arg2"])

        @Expect(targetCommand.name, "nested")
        @Expect(remainingArgs, ["arg1", "arg2"])
    }

    // Test stopping at options (arguments starting with -)
    @TestCase
    func testStopAtOptions(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "--option", "value", "arg1"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, ["--option", "value", "arg1"])
    }

    // Test no subcommands found
    @TestCase
    func testNoSubcommandsFound(): Unit {
        let rootCommand = Command("root")

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["arg1", "arg2", "arg3"])

        @Expect(targetCommand.name, "root")
        @Expect(remainingArgs, ["arg1", "arg2", "arg3"])
    }

    // Test partial subcommand matching
    @TestCase
    func testPartialSubcommandMatching(): Unit {
        let subcommand1 = Command("sub1")
        let subcommand2 = Command("sub2")
        let rootCommand = Command("root").subcommand(subcommand1).subcommand(subcommand2)

        // First argument matches sub1, second doesn't match any subcommand
        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub1", "unknown", "arg1"])

        @Expect(targetCommand.name, "sub1")
        @Expect(remainingArgs, ["unknown", "arg1"])
    }

    // Test with short options
    @TestCase
    func testStopAtShortOptions(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "-v", "arg1"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, ["-v", "arg1"])
    }

    // Test with composed short options
    @TestCase
    func testStopAtComposedShortOptions(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "-abc", "arg1"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, ["-abc", "arg1"])
    }

    // Test empty input arguments
    @TestCase
    func testEmptyInputArguments(): Unit {
        let rootCommand = Command("root")

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, [])

        @Expect(targetCommand.name, "root")
        @Expect(remainingArgs.isEmpty(), true)
    }

    // Test only subcommands without additional arguments
    @TestCase
    func testOnlySubcommands(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs.isEmpty(), true)
    }

    // Test deep nested subcommands
    @TestCase
    func testDeepNestedSubcommands(): Unit {
        let level3 = Command("level3")
        let level2 = Command("level2").subcommand(level3)
        let level1 = Command("level1").subcommand(level2)
        let rootCommand = Command("root").subcommand(level1)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["level1", "level2", "level3", "arg1"])

        @Expect(targetCommand.name, "level3")
        @Expect(remainingArgs, ["arg1"])
    }

    // Test mixed subcommands and positional arguments
    @TestCase
    func testMixedSubcommandsAndPositionalArgs(): Unit {
        let subcommand = Command("sub")
        let rootCommand = Command("root").subcommand(subcommand)

        let (targetCommand, remainingArgs) = targetCommandMatch(rootCommand, ["sub", "pos1", "--option", "value", "pos2"])

        @Expect(targetCommand.name, "sub")
        @Expect(remainingArgs, ["pos1", "--option", "value", "pos2"])
    }
}
