package cli

import std.process.Process
import std.collection.{ArrayList, HashMap}

const ARG_NAME_INDEX = 0

func inputMatch(command: Command) {
    // Hack: 管道符改版后可能会有更好的写法
    let (_userCommand, _userArgs) = inputArgumentsParser()

    let (userCommand, userArgs) = inputArgumentsAnalyze(command, _userCommand, _userArgs)

    commandExec(userCommand, userArgs)
}

func inputArgumentsParser() {
    let arguments = Process.current.arguments
    let arg = ArrayList<String>()
    var subcommands = Option<ArrayList<String>>.None
    var args = Option<ArrayList<Array<String>>>.None
    var argsStartIndex = 0

    for (value in arguments) {
        if (!value.contains("-")) {
            subcommands = subcommands.getOrDefault {ArrayList<String>()}
            subcommands?.add(value)
            argsStartIndex += 1
        } else {
            break
        }
    }

    for ((index, value) in arguments[argsStartIndex..].iterator().enumerate()) {
        if (value.contains("-")) {
            // Note: 应对第一次处理arg的情况，防止还没收集完对应参数就推进args
            if (index > 0) {
                args = args.getOrDefault {ArrayList<Array<String>>()}
                // Note: 该参数的值已经收集完成，可以转化为定长的Array，下方操作同理
                args?.add(arg.toArray())

                arg.clear()
            }
        }

        arg.add(value)
        // Note: 处理最后一个数值的情况
        if (index == arguments[argsStartIndex..].size - 1) {
            args = args.getOrDefault {ArrayList<Array<String>>()}
            args?.add(arg.toArray())
        }
    }

    (subcommands?.toArray(), args?.toArray())
}

func inputArgumentsAnalyze(command: Command, userCommands: Option<Array<String>>, userArgs: Option<Array<Array<String>>>) {
    let targetCommand = match (userCommands) {
        case None => command
        case Some(t) => targetCommandMatch(command, t)
    }

    requireArgsCheck(targetCommand.requireArgs, userArgs)

    (targetCommand, userArgs?.map {
            i =>
            i[0] = i[0].trimStart("-")
            i
        })
}

func targetCommandMatch(command: Command, userCommands: Option<Array<String>>): Command {
    match (userCommands) {
        case None => command
        case Some(t) => match ((command.subcommands?.get(t[0])).flatten()) {
            case None => throw IllegalArgumentException("输入不存在的命令")
            case Some(t) =>
                // Hack: 可能有更简洁的写法?
                if (userCommands?.size == 1) {
                    targetCommandMatch(t, None)
                } else {
                    targetCommandMatch(t, userCommands?[1..])
                }
        }
    }
}

func requireArgsCheck(requireArgs: Option<ArrayList<String>>, userArgs: Option<Array<Array<String>>>) {
    if (let Some(t) <- requireArgs) {
        // Hack: 可能有更简洁的写法?
        // Note: 获取每个参数的名字
        let userArgsName = userArgs
            .getOrThrow {IllegalArgumentException("缺少必要参数")}
            .map {x => x[0].trimStart("-")}

        for (value in t) {
            if (!userArgsName.contains(value)) {
                throw IllegalArgumentException("缺少必要参数")
            }
        }
    }
}

func commandExec(command: Command, userArgs: Option<Array<Array<String>>>) {
    // Note: 以下是为了把有默认值的所有参数和输入的参数进行合并，默认参数在前，保证Append类型参数的顺序
    let args = match (command.setValueArgs) {
        case None => userArgs
        case Some(t) => Some(
            // Note: 能进入Some意味者command.args一定有值，因此可以安全getOrThrow
            Array<Array<String>>(t.size, {i => (command.args.get(t[i])?.value?.toArray()).getOrThrow()}).concat(
                userArgs.getOrDefault {Array<Array<String>>()}))
    }

    match (args) {
        case None => command._action.getOrThrow {NoneValueException("${command.name} 命令没有对应行为")}(None)
        case Some(t) =>
            let args = HashMap<String, Array<String>>()

            for (value in t) {
                match (args.get(value[0])) {
                    case None => args.add(value[0], value[1..])
                    case Some(t) => args.add(value[0], t.concat(value[1..]))
                }
            }

            command._action.getOrThrow {NoneValueException("${command.name} 命令没有对应行为")}(Some(args))
    }
}
