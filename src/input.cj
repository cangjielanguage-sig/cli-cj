package cli

import std.collection.{ArrayList, HashMap, collectArray, collectArrayList}
import std.env.getCommandLine
import std.deriving.*
import std.sort.sort

func inputMatch(command: Command, inputArgs!: Array<String> = getCommandLine()[1..]): Unit {
    // First extract subcommands from raw input to determine target command
    var (targetCommand, remainingArgs) = targetCommandMatch(command, inputArgs)
    
    // Handle noArgsAction case after finding target command
    if (remainingArgs.isEmpty() && let Some(action) <- targetCommand._noInputBuild) {
        (targetCommand, remainingArgs) = targetCommandMatch(targetCommand, action)
    }
    
    // Then parse the remaining arguments
    let (args, positionalArgs) = inputArgsParser(remainingArgs)

    let finalArgs = try {
        inputArgsAnalyze(targetCommand, args, positionalArgs)
    } catch (e: CliException) {
        handleCliException(e)
    }

    commandExec(targetCommand, finalArgs)
}

func inputArgsParser(inputArgs: Array<String>): (HashMap<String, ArrayList<?InputArg>>, Array<InputArg>) {
    let iter = inputArgs.iterator().enumerate().peekable()
    let positionalArgs = ArrayList<InputArg>()
    let args = HashMap<String, ArrayList<Option<InputArg>>>()

    while (let Some((index, _inputArg)) <- iter.next()) {
        let inputArg = match (_inputArg.startsWith("-")) {
            case true where _inputArg.startsWith("--") =>
                // 忽略单独只有"--"的输入
                if (_inputArg.size == 2) {
                    continue
                } else {
                    _inputArg
                }
            // 合并短选项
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
            case true => _inputArg
            case false =>
                positionalArgs.add(InputArg(_inputArg, index))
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

    (args, positionalArgs.toArray())
}

class Peekable<T> <: Iterator<T> {
    private var peeked = None<T>

    Peekable(private let iter: Iterator<T>) {}

    func peek(): Option<T> {
        if (this.peeked.isNone()) {
            this.peeked = this.iter.next()
        }

        this.peeked
    }

    public func next(): Option<T> {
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

func inputArgsAnalyze(command: Command, argsParser: ArgsParser): HashMap<String, ArrayList<InputArg>> {
    let args = getArgs(command, argsParser.args, argsParser.positionalArgs)

func inputArgsAnalyze(command: Command, args: HashMap<String, ArrayList<?InputArg>>, positionalArgs: Array<InputArg>): HashMap<String,
    ArrayList<InputArg>> {
}

func targetCommandMatch(command: Command, inputArgs: Array<String>): (Command, Array<String>) {
    var remainingArgs = ArrayList<String>()
    var currentCommand = command
    var processedCount = 0
    
    for (arg in inputArgs) {
        // Stop extracting subcommands when we encounter an option (starts with -)
        if (arg.startsWith("-")) {
            break
        }
        
        // Try to match subcommand
        match (currentCommand._subcommands.get(arg)) {
            case Some(subcommand) => 
                currentCommand = subcommand
                processedCount++
            case None => 
                // Not a subcommand, stop subcommand matching
                break
        }
    }
    
    // Add all remaining arguments (including the ones we didn't process as subcommands)
    remainingArgs.add(all: inputArgs[processedCount..])
    
    (currentCommand, remainingArgs.toArray())
}

// 异常: MissingRequiredArgumentException
func getArgs(command: Command, _args: HashMap<String, ArrayList<Option<InputArg>>>, positionalArgs: Array<InputArg>) {
    let fullArgs = argLongShortCombine(command, _args)

    let (checkedArgs, _positionalArgs) = argActionExec(command, fullArgs)

    let finalArgs = setPositionalArgs(command, checkedArgs, positionalArgs.concat(_positionalArgs))

    if (!finalArgs.keys().contains(all: command.requireArgs)) {
        throw MissingRequiredArgumentException(finalArgs.keys().toArray(), command.requireArgs.toArray())
    }

    finalArgs
}

// 通过该函数后, args只留下无前缀长参数名
// 异常: InvalidArgumentException
func argLongShortCombine(command: Command, _args: HashMap<String, ArrayList<Option<InputArg>>>): HashMap<String,
    ArrayList<Option<InputArg>>> {
    let hitArgs = ArrayList<String>()
    let args = HashMap<String, ArrayList<Option<InputArg>>>()

    // 到该步时, args里只剩下长短选项, 下面代码只需处理这两种情况
    for ((name, value) in _args) {
        if (name.startsWith("--") && command._args.get(name[2..]).isSome()) {
            match (args.get(name[2..])) {
                case Some(t) => t.add(all: value)
                case None => args.add(name[2..], value)
            }

            hitArgs.add(name)
        }

        if (let Some(t) <- command.shortArgNames.get(name[1..])) {
            match (args.get(t)) {
                case Some(x) => x.add(all: value)
                case None => args.add(t, value)
            }

            hitArgs.add(name)
        }
    }

    hitArgs.removeIf {
        i => match (command._args.get(i[2..])?.positionalArgsSetting?.onlyPositionalArgs) {
            case Some(true) => true
            case _ => false
        }
    }

    _args.remove(all: hitArgs)

    if (!_args.isEmpty()) {
        throw InvalidArgumentException(_args.keys().toArray())
    }

    args
}

// 因为这一步就把SetTrue和SetFalse处理完了，所以Option<InputArg>就没有存在的必要了
// 异常: MissingArgumentValueException, TerminationException
func argActionExec(command: Command, arg: HashMap<String, ArrayList<Option<InputArg>>>): (HashMap<String, ArrayList<InputArg>>, 
    Array<InputArg>) {
    let resultArgs = HashMap<String, ArrayList<InputArg>>()
    let positionalArgs = ArrayList<InputArg>()

    for ((name, value) in arg) {
        // 因为在上个阶段已经验证过参数是否存在，实际上该函数一定进入
        if (let Some(t) <- command._args.get(name)) {
            match (t._action) {
                case ArgAction.SetTrue | ArgAction.SetFalse =>
                    for (v in value) {
                        if (let Some(i) <- v) {
                            i |> positionalArgs.add
                        }
                    }

                    let data = if (let ArgAction.SetTrue <- t._action) {
                        "true"
                    } else {
                        "false"
                    }

                    resultArgs.add(name, ArrayList(Array<InputArg>(value.size, repeat: InputArg(data, 0))))
                // Terminate 直接通过异常中断
                case ArgAction.Terminate(f) => throw TerminationException(f)
                // 其他类型的参数需要全部有数值
                case _ =>
                    if (value.iterator().any {i => i.isNone()}) {
                        throw MissingArgumentValueException(name)
                    }

                    resultArgs.add(name, value.iterator().filterMap {i => i} |> collectArrayList)
            }
        }
    }

    (resultArgs, positionalArgs.toArray())
}

// 异常: IllegalArgumentException, InvalidArgumentException
func setPositionalArgs(command: Command, args: HashMap<String, ArrayList<InputArg>>, _positionalArgs: Array<InputArg>): HashMap<String,
    ArrayList<InputArg>> {
    let positionalArgs = _positionalArgs.iterator().peekable()
    // 用于标识处理了多少位置参数，由于普通的iterator不能同时出现读和写操作，专门用并发安全库又没太大必要
    var callCount = 0

    for (positionalArgsReceiver in command.positionalArgsReceivers.values()) {
        var inputCount = 0u64
        let (inputCountRangeMin, inputCountRangeMax) = match (command
            ._args
            .get(positionalArgsReceiver)?
            .positionalArgsSetting?
            .inputCountRange) {
            case Some(t) => (t.min, t.max)
            // 能进这个循环的一定会有位置参数的设置，实际上一定会为Some
            case None => (0u64, 0u64)
        }

        for (_ in 0..inputCountRangeMax) {
            if (let Some(positionalArg) <- positionalArgs.next()) {
                match (args.get(positionalArgsReceiver)) {
                    case Some(t) => t.add(positionalArg)
                    case None => args.add(positionalArgsReceiver, ArrayList<InputArg>([positionalArg]))
                }

                inputCount++
                callCount++

                match (positionalArgs.peek()) {
                    case Some(nextPositionalArg) where positionalArg.index == nextPositionalArg.index - 1 => ()
                    case _ => break
                }
            }
        }

        if (inputCount < inputCountRangeMin) {
            throw IllegalArgumentException("${positionalArgsReceiver}的位置参数未达最低数量要求")
        }
    }

    if (!positionalArgs.isEmpty()) {
        throw InvalidArgumentException(_positionalArgs[callCount..].iterator().filterMap {i => i.name} |> collectArray)
    }

    for (v in args.values()) {
        sort(v, key: ({i => i.index}))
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
            // 能进setValueArgs说明一定设了默认值
            args.addIfAbsent(v, (command._args.get(v)?.value.toArray()).getOrThrow())
        }
    }

    command._action.getOrThrow {NoneValueException("Unexpected exception, please report!")}(ArgMatch(args))
}


// 派生的ToString, Equatable是给测试代码使用
@Derive[ToString, Equatable]
struct InputArg {
    InputArg(let name: String, let index: Int64) {}
}
