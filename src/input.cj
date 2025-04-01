package cli

import std.collection.{ArrayList, HashMap, collectArray, collectArrayList, all}
import std.argopt.ArgumentParseException
import std.env.{getCommandLine, exit}

func inputMatch(command: Command) {
    // Note: 0是命令名
    let inputArgs = getCommandLine()[1..]

    let argsParser = inputArgsParser(inputArgs)
    let (targetCommand, args) = inputArgsAnalyze(command, argsParser)
    commandExec(targetCommand, args)
}

func inputArgsParser(inputArgs: Array<String>): ArgsParser {
    let subcommands = ArrayList<InputArg>()
    let positionalArgs = ArrayList<InputArg>()
    let args = HashMap<String, ArrayList<Option<InputArg>>>()
    var isArgs = false
    var i = 0

    while (i < inputArgs.size) { // cjlint-ignore !G.FUN.01
        let value = inputArgs[i]

        if (value.startsWith("-")) {
            isArgs = true

            let flag = if (value.startsWith("--")) {
                value[2..]
            } else {
                let shortRunes = value.toRuneArray()[1..]
                let shortCount = shortRunes.size
                for (j in 0..shortCount - 1) {
                    let str = shortRunes[j].toString()
                    match (args.get(str)) {
                        case None => args.add(str, ArrayList([None<InputArg>]))
                        case Some(v) => v.add(None)
                    }
                }
                shortRunes.last?.toString() ?? ""
            }

            // 检查下一个元素是否存在且不是flag
            if (i + 1 < inputArgs.size && !inputArgs[i + 1].startsWith("-")) {
                // 有参数值
                let nextValue = inputArgs[i + 1]
                match (args.get(flag)) {
                    case Some(t) => t.add(InputArg(nextValue, i + 1))
                    case None => args.add(flag, ArrayList([Some(InputArg(nextValue, i + 1))]))
                }
                i += 2 // 跳过已处理的参数值
            } else {
                // 没有参数值
                match (args.get(flag)) {
                    case None => args.add(flag, ArrayList([None<InputArg>]))
                    case Some(v) => v.add(None)
                }
                i += 1
            }
        } else {
            if (!isArgs) {
                subcommands.add(InputArg(value, i))
            } else {
                positionalArgs.add(InputArg(value, i))
            }
            i += 1
        }
    }

    ArgsParser(subcommands.toArray(), positionalArgs.toArray(), args)
}

func inputArgsAnalyze(command: Command, argsParser: ArgsParser) {
    let (targetCommand, positionalArgs) = match (argsParser.subcommands.isEmpty()) {
        case true => (command, Array<InputArg>())
        case false => targetCommandMatch(command, argsParser.subcommands)
    }

    let args = getArgs(targetCommand, argsParser.args, positionalArgs)

    (targetCommand, args)
}

func targetCommandMatch(command: Command, userCommands: Array<InputArg>): (Command, Array<InputArg>) {
    match (command.subcommands.get(userCommands[0].name)) {
        case None => (command, userCommands.toArray())
        case Some(t) => targetCommandMatch(t, userCommands[1..])
    }
}

// 异常: IllegalArgumentException
func getArgs(command: Command, _args: HashMap<String, ArrayList<InputArg>>, positionalArgs: Array<InputArg>) {
    let fullArgs = argLongShortCombine(command, _args)

    argActionCheck(command, fullArgs)

    if (!command.requireArgs.isEmpty()) {
        if (!fullArgs.keys().contains(all: command.requireArgs)) {
            throw IllegalArgumentException("没有输入必要参数, 请参考必要参数表: ${command.requireArgs}")
        }
    }

    let args = setPositionalArgs(command, fullArgs, positionalArgs)

    args
}

// 异常: IllegalArgumentException
func argLongShortCombine(command: Command, _args: HashMap<String, ArrayList<InputArg>>): HashMap<String, ArrayList<InputArg>> {
    let args = HashMap<String, ArrayList<InputArg>>()

    for (v in command.args.values()) {
        let longNameArgs = match (_args.get(v.name)) {
            case Some(t) =>
                _args.remove(v.name)
                t.toArray()
            case None => Array<InputArg>()
        }
        let shortNameArgs = match (v._short) {
            case Some(short) => match (_args.get(short.toString())) {
                case Some(t) =>
                    _args.remove(short.toString())
                    t.toArray()
                case None => Array<InputArg>()
            }
            case None => Array<InputArg>()
        }

        let fullArgs = longNameArgs.concat(shortNameArgs) |> collectArrayList
        if (!fullArgs.isEmpty()) {
            args.add(v.name, fullArgs)
        }
    }

    if (!_args.isEmpty()) {
        throw IllegalArgumentException("输入不存在参数: ${_args.keys().toArray()}")
    }

    args
}

// 异常: ArgumentParseException
func argActionCheck(command: Command, arg: HashMap<String, ArrayList<InputArg>>) {
    for ((name, value) in arg) {
        // Hack, 等编译器问题修复后, 更改实现方法
        if (name == "help") {
            helpPrint(command) |> println
            exit(0)
        }

        // Note: 因为在上个阶段已经验证过参数是否存在，实际上该函数一定进入
        if (let Some(t) <- command.args.get(name)) {
            match (t._action) {
                case ArgAction.SetTrue | ArgAction.SetFalse =>
                    if (!all {i: InputArg => i.name.isEmpty()}(value)) {
                        throw ArgumentParseException("${name} 参数不需要数值")
                    }

                    if (let ArgAction.SetTrue <- t._action) {
                        arg.add(name, ArrayList(Array<InputArg>(value.size, repeat: InputArg("true", 0))))
                    } else {
                        arg.add(name, ArrayList(Array<InputArg>(value.size, repeat: InputArg("false", 0))))
                    }
                // Bug, 编译器无法通过, 暂时禁用
                // case ArgAction.Terminate(f) =>
                //     if (name == "help") {
                //         currentCommand = Some(command)
                //     }

                //     f()
                //     exit(0)
                case _ => ()
            }
        }
    }
}

func setPositionalArgs(command: Command, args: HashMap<String, ArrayList<InputArg>>, positionalArgs: Array<InputArg>) {
    let argNames = command
        .args
        .values()
        .iterator()
        .filter {
            i: Arg => match (i._action) {
                case ArgAction.SetTrue | ArgAction.SetFalse => false
                case _ => true
            }
        }
        .map {i => i.name} |> collectArray

    for ((i, v) in positionalArgs.iterator().enumerate()) {
        let argName = argNames[i % argNames.size]
        match (args.get(argName)) {
            case Some(t) => t.add(v)
            case None => args.add(argName, ArrayList<InputArg>([v]))
        }
    }

    for (v in args.values()) {
        // Hack: 规避sort的按容量而不是实际大小排序的问题
        v.sortBy(comparator: {
            k, v => if (k.index > v.index) {
                Ordering.GT
            } else {
                Ordering.LT
            }
        })
        // sort(v, key: ({i => i.index}))
    }

    args
}

func commandExec(command: Command, _args: HashMap<String, ArrayList<InputArg>>) {
    let args = HashMap<String, Array<String>>()

    for ((name, value) in _args) {
        args.add(name, value.toArray().map {i: InputArg => i.name})
    }

    if (!command.setValueArgs.isEmpty()) {
        for (v in command.setValueArgs) {
            args.add(v,
                (command.args.get(v)?.value.toArray().concat(args.get(v).getOrDefault {Array<String>()})).getOrThrow())
        }
    }

    command._action.getOrThrow {NoneValueException("${command.name} 参数没有设置对应行为")}(ArgMatch(args))
}

struct ArgsParser {
    ArgsParser(let subcommands: Array<InputArg>, let positionalArgs: Array<InputArg>,
        let args: HashMap<String, ArrayList<Option<InputArg>>>) {}
}

struct InputArg <: ToString & Equatable<InputArg> {
    InputArg(let name: String, let index: Int64) {}

    public func toString(): String {
        "InputArgs{name=${name}, index=${index}}"
    }

    public operator func ==(that: InputArg): Bool {
        name == that.name && index == that.index
    }
}
