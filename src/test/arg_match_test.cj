protected package cli.test

import std.unittest.testmacro.{Test, TestCase, Expect, ExpectThrows}
import std.collection.HashMap
import cli.ArgMatch

@Test
class ArgMatchTest {
    @TestCase
    func testSingleGet(): Unit {
        let input = [
            ("--name", ["user1", "user2"]),
            ("--flag1", ["true"]),
            ("--flag2", ["false"]),
            ("--flag3", ["-1"]),
            ("--flag4", ["1"])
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
            ("--name", ["user1", "user2", "user3"]),
            ("--flag1", ["true", "false"]),
            ("--flag2", ["a", "b", "c"]),
            ("--flag3", ["-1", "0.3", "0"]),
            ("--flag4", ["1"])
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
