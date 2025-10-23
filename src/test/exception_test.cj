internal package cli.test

import std.collection.{HashMap, ArrayList}
import std.unittest.testmacro.{Test, TestCase, ExpectThrows}
import cli.{Command, Arg, InputArg, argLongShortCombine, ArgAction, argActionExec, InvalidArgumentException, 
    MissingArgumentValueException, TerminationException}

@Test
class InvalidArgumentExceptionTest {
    @TestCase
    func testUndefinedArgs(): Unit {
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
}

@Test
class MissingArgumentValueExceptionTest {
    // Set 参数有空值异常情况
    @TestCase
    func testSetWithoutValue(): Unit {
        let InputArgs = HashMap([("output", ArrayList<Option<InputArg>>([None, InputArg("out1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(Command("").arg(Arg("output").action(Set)), InputArgs)
        )
    }

    // Append 参数有空值异常情况
    @TestCase
    func testAppendWithoutValue(): Unit {
        let inputArgs = HashMap([("file", ArrayList<Option<InputArg>>([None, InputArg("file1.txt", 2)]))])

        @ExpectThrows[MissingArgumentValueException](
            argActionExec(Command("").arg(Arg("file").action(Append)), inputArgs)
        )
    }
}

@Test
class TerminationExceptionTest {
    @TestCase
    func testTerminationException(): Unit {
        let command = Command("").arg(Arg("add").action(ArgAction.Terminate {}))
        let inputArgs = HashMap([("add", ArrayList<Option<InputArg>>([None]))])

        @ExpectThrows[TerminationException](
            argActionExec(command, inputArgs)
        )
    }
}
