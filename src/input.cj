package cli

import std.collection.{ArrayList, HashMap, collectArray, collectArrayList, all}
import std.argopt.ArgumentParseException
import std.env.getCommandLine
import std.env.exit

func inputMatch(command: Command) {
    // Note: 0是命令名
    let inputArgs = getCommandLine()[1..]

    let argsParser = inputArgsParser(inputArgs)
    let (targetCommand, args) = inputArgsAnalyze(command, argsParser)
    commandExec(targetCommand, args)
}

func inputArgsParser(inputArgs: Array<String>): ArgsParser {
    let subcommands = ArrayList<InputArgs>()
    let positionalArgs = ArrayList<InputArgs>()
    let args = HashMap<String, ArrayList<InputArgs>>()
    var isArgs = false
    var i = 0

    while (i < inputArgs.size) { // cjlint-ignore !G.FUN.01
        let value = inputArgs[i]

        if (value.startsWith("-")) {
            isArgs = true
            
            let flag = if (value.startsWith("--")) {
                value[2..]
            } else {
                value[1..]
            }
            
            // 检查下一个元素是否存在且不是flag
            if (i + 1 < inputArgs.size && !inputArgs[i + 1].startsWith("-")) {
                // 有参数值
                let nextValue = inputArgs[i + 1]
                match (args.get(flag)) {
                    case Some(t) => t.add(InputArgs(nextValue, i + 1))
                    case None => args.add(flag, ArrayList([InputArgs(nextValue, i + 1)]))
                }
                i += 2  // 跳过已处理的参数值
            } else {
                // 没有参数值
                match (args.get(flag)) {
                    case Some(t) => t.add(InputArgs("", i))
                    case None => args.add(flag, ArrayList([InputArgs("", i)]))
                }
                i += 1
            }
        } else {
            if (!isArgs) {
                subcommands.add(InputArgs(value, i))
            } else {
                positionalArgs.add(InputArgs(value, i))
            }
            i += 1
        }
    }

    ArgsParser(subcommands.toArray(), positionalArgs.toArray(), args)
}

func inputArgsAnalyze(command: Command, argsParser: ArgsParser) {
    let (targetCommand, positionalArgs) = match (argsParser.subcommands.isEmpty()) {
        case true => (command, Array<InputArgs>())
        case false => targetCommandMatch(command, argsParser.subcommands)
    }

    let args = getArgs(targetCommand, argsParser.args, positionalArgs)

    (targetCommand, args)
}

func targetCommandMatch(command: Command, userCommands: Array<InputArgs>): (Command, Array<InputArgs>) {
    match (command.subcommands.get(userCommands[0].name)) {
        case None => (command, userCommands.toArray())
        case Some(t) => targetCommandMatch(t, userCommands[1..])
    }
}

// 异常: IllegalArgumentException
func getArgs(command: Command, _args: HashMap<String, ArrayList<InputArgs>>, positionalArgs: Array<InputArgs>) {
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
func argLongShortCombine(command: Command, _args: HashMap<String, ArrayList<InputArgs>>): HashMap<String, ArrayList<InputArgs>> {
    let args = HashMap<String, ArrayList<InputArgs>>()

    for (v in command.args.values()) {
        let longNameArgs = match (_args.get(v.name)) {
            case Some(t) =>
                _args.remove(v.name)
                t.toArray()
            case None => Array<InputArgs>()
        }
        let shortNameArgs = match (v._short) {
            case Some(short) => match (_args.get(short.toString())) {
                case Some(t) =>
                    _args.remove(short.toString())
                    t.toArray()
                case None => Array<InputArgs>()
            }
            case None => Array<InputArgs>()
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
func argActionCheck(command: Command, arg: HashMap<String, ArrayList<InputArgs>>) {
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
                    if (!all {i: InputArgs => i.name.isEmpty()}(value)) {
                        throw ArgumentParseException("${name} 参数不需要数值")
                    }

                    if (let ArgAction.SetTrue <- t._action) {
                        arg.add(name, ArrayList(Array<InputArgs>(value.size, repeat: InputArgs("true", 0))))
                    } else {
                        arg.add(name, ArrayList(Array<InputArgs>(value.size, repeat: InputArgs("false", 0))))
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

func setPositionalArgs(command: Command, args: HashMap<String, ArrayList<InputArgs>>, positionalArgs: Array<InputArgs>) {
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
            case None => args.add(argName, ArrayList<InputArgs>([v]))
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

func commandExec(command: Command, _args: HashMap<String, ArrayList<InputArgs>>) {
    let args = HashMap<String, Array<String>>()

    for ((name, value) in _args) {
        args.add(name, value.toArray().map {i: InputArgs => i.name})
    }

    if (!command.setValueArgs.isEmpty()) {
        for (v in command.setValueArgs) {
            args.add(v,
                (command.args.get(v)?.value.toArray().concat(args.get(v).getOrDefault {Array<String>()})).getOrThrow())
        }
    }

    command._action.getOrThrow {NoneValueException("${command.name} 参数没有设置对应行为")}(ArgMatch(args))
}

struct ArgsParser <: ToString {
    ArgsParser(let subcommands: Array<InputArgs>, let positionalArgs: Array<InputArgs>,
        let args: HashMap<String, ArrayList<InputArgs>>) {}

    public func toString(): String {
        "ArgsParser{subcommands=${subcommands}, positionalArgs=${positionalArgs}, args=${args}}"
    }
}

struct InputArgs <: ToString & Equatable<InputArgs> {
    InputArgs(let name: String, let index: Int64) {}

    public func toString(): String {
        "InputArgs{name=${name}, index=${index}}"
    }

    public operator func ==(that: InputArgs): Bool {
        name == that.name && index == that.index
    }
}
