package cli_cj

import std.process.Process
import std.collection.{ArrayList, HashMap}

const ARG_NAME_INDEX = 0

func inputMatch(command: Command) {
    let (userCommand, userArgs) = inputArgumentsParser()
}

func inputArgumentsParser() {
    let arguments = Process.current.arguments
    let arg = StringBuilder()
    var subcommands = Option<String>.None
    var args = Option<ArrayList<String>>.None
    var argsStartIndex = 0
    var argEnd = false

    let subcommand = StringBuilder()
    for ((index, value) in arguments.iterator().enumerate()) {
        if (!value.contains("-")) {
            argsStartIndex = index
            subcommands = Some(subcommand.toString().trimAsciiEnd())
            break
        }

        subcommand.append(value)
        subcommand.append(" ")
    }

    for ((index, value) in arguments[argsStartIndex..].iterator().enumerate()) {
        var _value = value

        if (_value.contains("-")) {
            _value = _value.trimStart({x => x == r'-'})

            if (!argEnd) {
                argEnd = true
            } else {
                argEnd = false
                args = args.getOrDefault({=> ArrayList()})
                // Note: 这里getOrThrow()安全,上方已确保一定有值
                args.getOrThrow().add(arg.toString()) // cjlint-ignore !G.ERR.03 description
                arg.reset()
            }
        }

        arg.append(_value)
        arg.append(" ")
        // Note: 可能最后一个是Set True类型参数
        // Note: 这里getOrThrow()安全，因为如果为空，最开始都不会进入迭代器
        // cjlint-ignore -start !G.ERR.03 description
        if (_value == arguments.last.getOrThrow().trimStart({x => x == r'-'})) {
            args = args.getOrDefault({=> ArrayList()})
            // Note: 这里getOrThrow()安全,上方已确保一定有值
            args.getOrThrow().add(arg.toString())
        }
        // cjlint-ignore -end description
    }

    (subcommands, args)
}
