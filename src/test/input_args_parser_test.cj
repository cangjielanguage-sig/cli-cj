protected package cli.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.{ArrayList, HashMap}
import cli.{inputArgsParser, InputArgs}

@Test
class InputArgsParserTest {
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

}
