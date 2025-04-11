package cli

import std.collection.{ArrayList, HashMap, collectArray, collectArrayList, all}
import std.argopt.ArgumentParseException
import std.env.{getCommandLine, exit}
import std.sort.sort

func inputMatch(command: Command): Unit {
    // Note: 0是命令名
    let inputArgs = getCommandLine()[1..]

    let argsParser = inputArgsParser(inputArgs)

    let (targetCommand, args) = try {
        inputArgsAnalyze(command, argsParser)
    } catch (e: CliException) {
        handleCliException(e)
    }

    commandExec(targetCommand, args)
}

func inputArgsParser(inputArgs: Array<String>): ArgsParser {
    let iter = inputArgs.iterator().enumerate().peekable()
    let subcommands = ArrayList<InputArg>()
    let positionalArgs = ArrayList<InputArg>()
    let args = HashMap<String, ArrayList<Option<InputArg>>>()
    var isArg = false

    while (let Some((index, _inputArg)) <- iter.next()) {
        let inputArg = match (_inputArg.startsWith("-")) {
            case true where _inputArg.startsWith("--") =>
                // Note, 忽略"--"
                if (_inputArg.size == 2) {
                    continue
                } else {
                    _inputArg
                }
            case true where _inputArg.size > 2 =>
                let shortRunes = _inputArg.toRuneArray()[1..]

                for (v in shortRunes[..shortRunes.size - 1]) {
                    let argName = "-" + v.toString()

                    match (args.get(argName)) {
                        case None => args.add(argName, ArrayList([None<InputArg>]))
                        case Some(t) => t.add(None)
                    }
                }

                "-" + (shortRunes.last?.toString() ?? "")
            case true =>
                isArg = true
                _inputArg
            case false =>
                if (isArg == true) {
                    positionalArgs.add(InputArg(_inputArg, index))
                } else {
                    subcommands.add(InputArg(_inputArg, index))
                }

                continue
        }

        let value = match (iter.peek()) {
            case Some((i, v)) where !v.startsWith("-") =>
                iter.next()
                InputArg(v, i)
            case _ => None<InputArg>
        }

        match (args.get(inputArg)) {
            case None => args.add(inputArg, ArrayList([value]))
            case Some(v) => v.add(value)
        }
    }

    ArgsParser(subcommands.toArray(), positionalArgs.toArray(), args)
}

class Peekable<T> <: Iterator<T> {
    private var peeked = None<T>

    Peekable(private let iter: Iterator<T>) {}

    func peek() {
        if (this.peeked.isNone()) {
            this.peeked = this.iter.next()
        }

        this.peeked
    }

    public func next() {
        match (peeked) {
            case Some(t) =>
                this.peeked = this.iter.next()
                t
            case None => this.iter.next()
        }
    }
}

extend<T> Iterator<T> {
    func peekable() {
        Peekable(this)
    }
}

func inputArgsAnalyze(command: Command, argsParser: ArgsParser) {
    let (targetCommand, positionalArgs) = match (argsParser.subcommands.isEmpty()) {
        case true => (command, Array<InputArg>())
        case false => targetCommandMatch(command, argsParser.subcommands)
    }

    let args = getArgs(targetCommand, argsParser.args, positionalArgs.concat(argsParser.positionalArgs))

    (targetCommand, args)
}

func targetCommandMatch(command: Command, userCommands: Array<InputArg>): (Command, Array<InputArg>) {
    if (userCommands.size > 0) {
        match (command.subcommands.get(userCommands[0].name)) {
            case None => (command, userCommands.toArray())
            case Some(t) => targetCommandMatch(t, userCommands[1..])
        }
    } else {
        (command, userCommands.toArray())
    }
}

// 异常: MissingRequiredArgumentException
func getArgs(command: Command, _args: HashMap<String, ArrayList<Option<InputArg>>>, positionalArgs: Array<InputArg>) {
    let fullArgs = argLongShortCombine(command, _args)

    let checkedArgs = argActionCheck(command, fullArgs)

    let resultArgs = setPositionalArgs(command, checkedArgs, positionalArgs)

    if (!command.requireArgs.isEmpty()) {
        if (!resultArgs.keys().contains(all: command.requireArgs)) {
            throw MissingRequiredArgumentException(resultArgs.keys().toArray(), command.requireArgs.toArray())
        }
    }

    resultArgs
}

// 异常: InvalidArgumentException
func argLongShortCombine(command: Command, _args: HashMap<String, ArrayList<Option<InputArg>>>): HashMap<String,
    ArrayList<Option<InputArg>>> {
    let args = HashMap<String, ArrayList<Option<InputArg>>>()

    for (v in command.args.values()) {
        let longNameArgs = _args.remove(v.name)

        // 短选项已定义才从_args里面找
        let shortNameArgs = if (let Some(s) <- v._short) {
            _args.remove(s.toString())
        } else {
            None<ArrayList<Option<InputArg>>>
        }

        match ((longNameArgs, shortNameArgs)) {
            case (None, None) => () // 长短选项都不存在
            case (Some(long), None) => args.add(v.name, long) // 只存在长选项
            case (None, Some(short)) => args.add(v.name, short) // 只存在短选项
            case (Some(long), Some(short)) => // 同时存在
                args.add(v.name, long)
                args[v.name].add(all: short)
        }
    }

    if (!_args.isEmpty()) {
        throw InvalidArgumentException(_args.keys().toArray())
    }

    args
}

// 因为这一步就把SetTrue和SetFalse处理完了，所以Option<InputArg>就没有存在的必要了
// 异常: BoolArgumentAssignmentException, MissingArgumentValueException
func argActionCheck(command: Command, arg: HashMap<String, ArrayList<Option<InputArg>>>): HashMap<String, ArrayList<InputArg>> {
    let resultArgs = HashMap<String, ArrayList<InputArg>>()
    for ((name, value) in arg) {
        // Hack, 等编译器问题修复后, 更改实现方法
        if (name == "help") {
            helpPrint(command) |> println
            exit(0)
        }

        // Note: 因为在上个阶段已经验证过参数是否存在，实际上该函数一定进入
        if (let Some(t) <- command.args.get(name)) {
            match (t._action) {
                // SetTrue SetFalse 需要全为无参数
                case ArgAction.SetTrue | ArgAction.SetFalse =>
                    if (value.iterator().filterMap {i => i}.count() != 0) {
                        throw BoolArgumentAssignmentException(name)
                    }

                    if (let ArgAction.SetTrue <- t._action) {
                        resultArgs.add(name, ArrayList(Array<InputArg>(value.size, repeat: InputArg("true", 0))))
                    } else {
                        resultArgs.add(name, ArrayList(Array<InputArg>(value.size, repeat: InputArg("false", 0))))
                    }
                // Bug, 编译器无法通过, 暂时禁用
                // case ArgAction.Terminate(f) =>
                //     if (name == "help") {
                //         currentCommand = Some(command)
                //     }

                //     f()
                //     exit(0)

                // 其他类型的参数需要全部有数值
                case _ =>
                    if (value.iterator().filterMap {i => i}.count() != value.size) {
                        throw MissingArgumentValueException(name)
                    }
                    resultArgs.add(name, value.iterator().filterMap {i => i} |> collectArrayList)
            }
        }
    }
    resultArgs
}

func setPositionalArgs(command: Command, args: HashMap<String, ArrayList<InputArg>>, positionalArgs: Array<InputArg>): HashMap<String,
    ArrayList<InputArg>> {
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
        sort(
            v[0..v.size],
            by: {
                k, v => if (k.index > v.index) {
                    Ordering.GT
                } else {
                    Ordering.LT
                }
            }
        )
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
            // Note, 能进setValueArgs说明一定设了默认值
            args.addIfAbsent(v, (command.args.get(v)?.value.toArray()).getOrThrow())
        }
    }

    command._action.getOrThrow {NoneValueException("Unexpected exception, please report!")}(ArgMatch(args))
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
