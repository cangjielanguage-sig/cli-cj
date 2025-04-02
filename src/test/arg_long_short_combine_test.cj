protected package cli.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import cli.{argLongShortCombine, InputArg, Command, Arg, InvalidArgumentException}

@Test
class ArgLongShortCombineTest {
    @TestCase
    func testOnlyLongArgs(): Unit {
        let command = Command("").arg(Arg("output"))
        let inputArgs = HashMap([
            ("output", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
        ])
        
        let result = argLongShortCombine(command, inputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["output"].size, 1)
        @Expect(result["output"], ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
    }

    @TestCase
    func testOnlyShortArgs(): Unit {
        let command = Command("").arg(Arg("output").short(r'o'))
        let inputArgs = HashMap([
            ("o", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
        ])
        
        let result = argLongShortCombine(command, inputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["output"], ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
    }

    @TestCase
    func testLongAndShortArgsCombined(): Unit {
        let command = Command("").arg(Arg("verbose").short(r'v'))
        let inputArgs = HashMap([
            ("verbose", ArrayList<Option<InputArg>>([None])),
            ("v", ArrayList<Option<InputArg>>([None]))
        ])
        
        let result = argLongShortCombine(command, inputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["verbose"], ArrayList<Option<InputArg>>([None, None]))
    }

    @TestCase
    func testUndefinedArgsThrowsException(): Unit {
        let command = Command("").arg(Arg("version").short(r'v'))
        let inputArgs = HashMap([
            ("unknown", ArrayList<Option<InputArg>>([None])),
            ("v", ArrayList<Option<InputArg>>([None, None])),
            ("version", ArrayList<Option<InputArg>>([None]))
        ])
        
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
        let inputArgs = HashMap([
            ("level", ArrayList<Option<InputArg>>([
                InputArg("1", 1),
                InputArg("2", 3)
            ])),
            ("l", ArrayList<Option<InputArg>>([InputArg("3", 5)]))
        ])
        
        let result = argLongShortCombine(command, inputArgs)
        
        @Expect(result["level"], ArrayList<Option<InputArg>>([
            InputArg("1", 1),
            InputArg("2", 3),
            InputArg("3", 5)
        ]))
    }
}