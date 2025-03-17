package cli

import std.env.getCommandLine
import std.argopt.{ArgumentSpec, ArgumentParseException, parseArguments, ArgumentMode}
import std.collection.{ArrayList, HashMap}

// 异常: IllegalArgumentException
func inputMatch(command: Command) {
    // Hack: 管道符改版后可能会有更好的写法
    let (_userCommand, _userArgs) = inputArsParser()

    let (userCommand, userArgs) = inputArgsAnalyze(command, _userCommand, _userArgs)

    commandExec(userCommand, userArgs)
}

func inputArsParser() {
    // Note: 0是命令名
    let inputArgs = getCommandLine()[1..]
    var subcommands = Option<ArrayList<String>>.None
    var argsStartIndex = 0

    for (value in inputArgs) {
        if (!value.contains("-")) {
            subcommands = subcommands.getOrDefault {ArrayList<String>()}
            subcommands?.add(value)
            argsStartIndex += 1
        } else {
            break
        }
    }

    if (inputArgs[argsStartIndex..].isEmpty()) {
        (subcommands?.toArray(), Option<Array<String>>.None)
    } else {
        (subcommands?.toArray(), Some(inputArgs[argsStartIndex..]))
    }
}

// 异常: ArgumentParseException
func inputArgsAnalyze(command: Command, userCommands: Option<Array<String>>, userArgs: Option<Array<String>>) {
    let targetCommand = match (userCommands) {
        case None => command
        case Some(t) => targetCommandMatch(command, t)
    }

    var args = Option<HashMap<String, ArrayList<String>>>.None
    if (let Some(t) <- userArgs) {
        args = getArgs(targetCommand, t)
    }

    // Note: 检查输入参数是否包含所有的必须参数
    if (let Some(t) <- targetCommand.requireArgs) {
        match (args?.keys().contains(all: t)) {
            case Some(t) where t == true => () // cjlint-ignore !G.EXP.06 description

            // Todo, 之后改成指出具体缺失参数
            case _ => throw ArgumentParseException("缺少必要参数, 请对照必要参数表:\n${t.toString()}")
        }
    }

    (targetCommand, args)
}

// 异常: IllegalArgumentException
func targetCommandMatch(command: Command, userCommands: Option<Array<String>>): Command {
    match (userCommands) {
        case None => command
        case Some(value) => match ((command.subcommands?.get(value[0])).flatten()) {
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

func getArgs(command: Command, userArgs: Array<String>) {
    let argSpecs = Array<ArgumentSpec>(command.args.size) {_ => ArgumentSpec.NonOptions {_ =>}}
    let args = HashMap<String, ArrayList<String>>()

    for ((index, arg) in command.args.values().iterator().enumerate()) {
        // Hack, 似乎有更简洁的写法
        let (argMode, argAction) = match (arg._action) {
            case ArgAction.SetTrue => (ArgumentMode.NoValue, {
                    _: String =>
                    // Todo, 等核心库改进了再启用, 上面改成OptionalValue, 下方同理
                    // if (!i.isEmpty()) {
                    //     throw IllegalArgumentException("${arg.name} 参数不接受输入")
                    // }

                    // Note: 方便后续接入计算出现次数的Action等, 下方同理
                    match (args.get(arg.name)) {
                        case None => args.add(arg.name, ArrayList<String>(["true"]))
                        case Some(t) => t.add("true")
                    }

                    return
                })
            case ArgAction.SetFalse => (ArgumentMode.NoValue, {
                    _: String =>
                    // if (!i.isEmpty()) {
                    //     throw IllegalArgumentException("${arg.name} 参数不接受输入")
                    // }

                    // Note: 方便后续接入计算出现次数的Action等, 下方同理
                    match (args.get(arg.name)) {
                        case None => args.add(arg.name, ArrayList<String>(["false"]))
                        case Some(t) => t.add("false")
                    }

                    return
                })
            case _ => (ArgumentMode.RequiredValue, {
                    i: String =>
                    match (args.get(arg.name)) {
                        case None => args.add(arg.name, ArrayList<String>([i]))
                        case Some(t) => t.add(i)
                    }

                    return
                })
        }

        match (arg._short) {
            case Some(t) => argSpecs[index] = ArgumentSpec.Full(arg.name, t, argMode, argAction)
            case None => argSpecs[index] = ArgumentSpec.Long(arg.name, argMode, argAction)
        }
    }

    parseArguments(userArgs, argSpecs)

    args
}

func commandExec(userCommand: Command, userArgs: Option<HashMap<String, ArrayList<String>>>) {
    let args = HashMap<String, Array<String>>()

    // Note: 检查每个arg是否有默认值
    for ((argName, arg) in userCommand.args) {
        if (let Some(t) <- arg.value) {
            args.add(argName, t.toArray())
        }
    }

    if (let Some(t) <- userArgs) {
        for ((argName, argValues) in t) {
            match (args.get(argName)) {
                case None => args.add(argName, argValues.toArray())
                case Some(t) => args.add(argName, t.concat(argValues.toArray()))
            }
        }
    }

    userCommand._action.getOrThrow {IllegalArgumentException("${userCommand.name} 命令没有设置action")}(ArgMatch(args)) // cjlint-ignore !G.ERR.03 description
}
