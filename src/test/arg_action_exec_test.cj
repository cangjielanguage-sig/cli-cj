internal package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect, ExpectThrows}
import std.collection.{HashMap, ArrayList}
import std.argopt.ArgumentParseException
import cli.{argActionExec, Command, Arg, ArgAction, InputArg, MissingArgumentValueException}

@Test
class ArgActionCheckTest {
    let command = Command("test")
        .arg(Arg("verbose").action(SetTrue)) // 无值参数
        .arg(Arg("silent").action(SetFalse)) // 无值参数
        .arg(Arg("output").action(Set)) // 需要值的参数
        .arg(Arg("file").action(Append)) // 需要值的参数

    // SetTrue 参数正常情况
    @TestCase
    func testSetTrueAction(): Unit {
        // 多个无值参数
        let InputArgs = HashMap([("--verbose", ArrayList<Option<InputArg>>([None, None]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--verbose"].size, 2)
        @Expect(result["--verbose"].iterator().all { i => i.name == "true" })
    }

    // SetTrue 参数跟随数值情况
    @TestCase
    func testSetTrueWithValuesAction(): Unit {
        let InputArgs = HashMap(
            // 同时包含多个有值和无值参数
            [("--verbose", ArrayList<Option<InputArg>>([None, None, InputArg("a", 3), InputArg("b", 4)]))])

        let (result, positionArgs) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--verbose"].size, 2)
        @Expect(result["--verbose"].iterator().all { i => i.name == "true" })

        @Expect(positionArgs.size, 2)
        @Expect(positionArgs, [InputArg("a", 3), InputArg("b", 4)])
    }

    // SetFalse 参数正常情况
    @TestCase
    func testSetFalseAction(): Unit {
        let InputArgs = HashMap([("--silent", ArrayList<Option<InputArg>>([None]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--silent"].size, 1)
        @Expect(result["--silent"].iterator().all { i => i.name == "false" })
    }

    // SetFalse 参数跟随情况
    @TestCase
    func testSetFalseWithValuesAction(): Unit {
        let InputArgs = HashMap([("--silent", ArrayList<Option<InputArg>>([None, InputArg("a", 2)]))])

        let (result, positionArgs) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--silent"].size, 1)
        @Expect(result["--silent"].iterator().all { i => i.name == "false" })

        @Expect(positionArgs.size, 1)
        @Expect(positionArgs, [InputArg("a", 2)])
    }

    // Set 参数正常情况
    @TestCase
    func testSetAction(): Unit {
        let InputArgs = HashMap([("--output", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--output"].size, 1)
        @Expect(result["--output"][0], InputArg("file.txt", 1))
    }

    // Append 参数正常情况
    @TestCase
    func testAppendAction(): Unit {
        let InputArgs = HashMap(
            [("--file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 1), InputArg("file2.txt", 2)]))])

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 1)
        @Expect(result["--file"].size, 2)
        @Expect(result["--file"][0], InputArg("file1.txt", 1))
        @Expect(result["--file"][1], InputArg("file2.txt", 2))
    }

    // Set 参数有空值异常情况
    @TestCase
    func testSetWithoutValueThrows(): Unit {
        let InputArgs = HashMap([("--output", ArrayList<Option<InputArg>>([None, InputArg("out1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(command, InputArgs)
        )
    }

    // Append 参数有空值异常情况
    @TestCase
    func testAppendWithoutValueThrows(): Unit {
        let InputArgs = HashMap([("--file", ArrayList<Option<InputArg>>([None, InputArg("file1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(command, InputArgs)
        )
    }

    // 混合多种参数类型
    @TestCase
    func testMixedArgActions(): Unit {
        let InputArgs = HashMap(
            [
                ("--verbose", ArrayList<Option<InputArg>>([None])),
                ("--output", ArrayList<Option<InputArg>>([InputArg("out.txt", 1)])),
                ("--silent", ArrayList<Option<InputArg>>([None, None])),
                ("--file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 3), InputArg("file2.txt", 5)]))
            ]
        )

        let (result, _) = argActionExec(command, InputArgs)

        @Expect(result.size, 4)

        @Expect(result["--verbose"].size, 1)
        @Expect(result["--verbose"].iterator().all { i => i.name == "true" })

        @Expect(result["--output"].size, 1)
        @Expect(result["--output"][0], InputArg("out.txt", 1))

        @Expect(result["--silent"].size, 2)
        @Expect(result["--silent"].iterator().all { i => i.name == "false" })

        @Expect(result["--file"].size, 2)
        @Expect(result["--file"][0], InputArg("file1.txt", 3))
        @Expect(result["--file"][1], InputArg("file2.txt", 5))
    }
}
