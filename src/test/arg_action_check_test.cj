protected package cli.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.{HashMap, ArrayList}
import std.argopt.ArgumentParseException

import cli.{argActionCheck, Command, Arg, ArgAction, InputArg, MissingArgumentValueException, BoolArgumentAssignmentException}

@Test
class ArgActionCheckTest {

    let command = Command("test")
        .arg(Arg("verbose").action(SetTrue))  // 无值参数
        .arg(Arg("silent").action(SetFalse))   // 无值参数
        .arg(Arg("output").action(Set))      // 需要值的参数
        .arg(Arg("file").action(Append))      // 需要值的参数

    // SetTrue 参数正常情况
    @TestCase
    func testSetTrueAction(): Unit {
        let InputArgs = HashMap([
            ("verbose", ArrayList<Option<InputArg>>([None, None])) // 多个无值参数
        ])
        
        let result = argActionCheck(command, InputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["verbose"].size, 2)
        @Expect(result["verbose"].iterator().all { i => i.name == "true" })
    }

    // SetFalse 参数正常情况
    @TestCase
    func testSetFalseAction(): Unit {
        let InputArgs = HashMap([
            ("silent", ArrayList<Option<InputArg>>([None]))
        ])
        
        let result = argActionCheck(command, InputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["silent"].size, 1)
        @Expect(result["silent"].iterator().all { i => i.name == "false" })
    }

    // Set 参数正常情况
    @TestCase
    func testSetAction(): Unit {
        let InputArgs = HashMap([
            ("output", ArrayList<Option<InputArg>>([InputArg("file.txt", 1)]))
        ])
        
        let result = argActionCheck(command, InputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["output"].size, 1)
        @Expect(result["output"][0], InputArg("file.txt", 1))
    }

    // Append 参数正常情况
    @TestCase
    func testAppendAction(): Unit {
        let InputArgs = HashMap([
            ("file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 1), InputArg("file2.txt", 2)]))
        ])

        let result = argActionCheck(command, InputArgs)
        
        @Expect(result.size, 1)
        @Expect(result["file"].size, 2)
        @Expect(result["file"][0], InputArg("file1.txt", 1))
        @Expect(result["file"][1], InputArg("file2.txt", 2))
    }

    //SetTrue 参数带值异常情况
    @TestCase
    func testSetTrueWithValueThrows(): Unit {
        let InputArgs = HashMap([
            ("verbose", ArrayList<Option<InputArg>>([InputArg("bad", 1)]))
        ])
        
        @ExpectThrows[BoolArgumentAssignmentException] (
            argActionCheck(command, InputArgs)
        )
    }

    //SetFalse 参数带值异常情况
    @TestCase
    func testSetFalseWithValueThrows(): Unit {
        let InputArgs = HashMap([
            ("silent", ArrayList<Option<InputArg>>([InputArg("bad", 1)]))
        ])
        
        @ExpectThrows[BoolArgumentAssignmentException] (
            argActionCheck(command, InputArgs)
        )
    }

    // Set 参数有空值异常情况
    @TestCase
    func testSetWithoutValueThrows(): Unit {
        let InputArgs = HashMap([
            ("output", ArrayList<Option<InputArg>>([None, InputArg("out1.txt", 2)]))
        ])
        
        @ExpectThrows[MissingArgumentValueException] (
            argActionCheck(command, InputArgs)
        )
    }

    // Append 参数有空值异常情况
    @TestCase
    func testAppendWithoutValueThrows(): Unit {
        let InputArgs = HashMap([
            ("file", ArrayList<Option<InputArg>>([None, InputArg("file1.txt", 2)]))
        ])
        
        @ExpectThrows[MissingArgumentValueException] (
            argActionCheck(command, InputArgs)
        )
    } 

    // 混合多种参数类型
    @TestCase
    func testMixedArgActions(): Unit {
        let InputArgs = HashMap([
            ("verbose", ArrayList<Option<InputArg>>([None])),
            ("output", ArrayList<Option<InputArg>>([InputArg("out.txt", 1)])),
            ("silent", ArrayList<Option<InputArg>>([None, None])),
            ("file", ArrayList<Option<InputArg>>([InputArg("file1.txt", 3), InputArg("file2.txt", 5)]))
        ])
        
        let result = argActionCheck(command, InputArgs)
        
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

