package cli_cj

import std.process.Process
import std.collection.{ArrayList, HashMap}

const ARG_NAME_INDEX = 0

func inputMatch(command: Command) {
    // Hack: 管道符改版后可能会有更好的写法
    let (userCommand, userArgs) = inputArgumentsParser()

    inputArgumentsAnalyze(command, userCommand, userArgs)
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

func inputArgumentsAnalyze(command: Command, userCommands: Option<String>, userArgs: Option<ArrayList<String>>) {
    let targetCommand = match (userCommands) {
        case None => command
        case Some(t) => targetCommandMatch(command, t)
    }

    requireArgsCheck(targetCommand.requireArgs, userArgs)
}

func targetCommandMatch(command: Command, userCommands: String): Command {
    if (userCommands.isEmpty()) {
        return command
    }

    let targetCommand = userCommands.split(" ")
    match (command.subcommands.get(targetCommand[ARG_NAME_INDEX])) {
        case None => throw IllegalArgumentException("输入不存在的命令")
        // Note: targetCommand[0]是Arg.name, 后面的是对应参数
        case Some(t) => targetCommandMatch(t, targetCommand[1..].toString())
    }
}

func requireArgsCheck(requireArgs: Option<ArrayList<String>>, userArgs: Option<ArrayList<String>>) {
    match (requireArgs) {
        case None => ()
        case Some(t) =>
            // Hack: 可能会有更简洁的写法?
            for (value in t) {
            // Note: 该操作是取出每个输入参数的参数名, 匹配是否包含subcommand中的必要参数
            // eg. userArgs = ["1", "111", "111"], 操作目的是取出参数名: userArgs[0]
            if (!userArgs  // cjlint-ignore !G.ERR.03 description
                .getOrThrow({=> IllegalArgumentException("缺少必要参数")})
                .iterator()
                .map({x => x.split("")[ARG_NAME_INDEX]})
                .contains(value)) {
                throw IllegalArgumentException("缺少必要参数")
            }
        }
    }
}