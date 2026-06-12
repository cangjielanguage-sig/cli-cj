package cli

import std.collection.{HashMap, TreeMap, ArrayList}
import std.env.getStdOut

public class Command {
    var _group = "Commands"
    var _about = None<String>
    var _usage = None<String>
    var _help = None<String>
    var _action = None<(ArgMatch) -> Unit>
    var _noInputBuild = None<Array<String>>
    var maxSubcommandOrArgSize = 0
    // i64方便output转换为空格数量
    var _ident = 2i64
    var _helpIdent = 6i64
    let _args = HashMap<String, Arg>()
    let _subcommands = HashMap<String, Command>()
    let _aliases = ArrayList<String>()
    let subcommandAlias = HashMap<String, Command>()
    let shortArgNames = HashMap<String, String>()
    let requireArgs = ArrayList<String>()
    let setValueArgs = ArrayList<String>()
    let positionalArgsReceivers = TreeMap<UInt64, String>()

    public Command(let name: String) {}

    // 异常: IllegalArgumentException
    public func arg(arg: Arg): This {
        match (this._args.get(arg.name)) {
            case Some(_) => throw IllegalArgumentException("重复定义: ${arg.name}")
            case None =>
                this._args.add(arg.name, arg)

                if (arg._isRequired) {
                    this.requireArgs.add(arg.name)
                }

                if (!arg.value.isEmpty()) {
                    this.setValueArgs.add(arg.name)
                }
        }

        if (let Some(t) <- arg._short) {
            match (shortArgNames.get(t)) {
                case Some(_) => throw IllegalArgumentException("短选项重复定义: ${t}")
                case None => shortArgNames.add(t, arg.name)
            }
        }

        let totalArgNameSize = arg.name.size + match (arg._short) {
            // 若有短选项, 则留6位空格长度给它, 没有则为2
            // 具体格式: -<short>, --<name>
            case Some(_) => 6
            case None => 2
        }

        if (this.maxSubcommandOrArgSize < totalArgNameSize) {
            this.maxSubcommandOrArgSize = totalArgNameSize
        }

        if (let Some(t) <- arg.positionalArgsSetting) {
            if (let Some(old) <- this.positionalArgsReceivers.add(t.priority, arg.name)) {
                throw IllegalArgumentException("位置参数优先级重复: ${old}, ${arg.name}")
            }
        }

        this
    }

    // 异常: IllegalArgumentException
    public func args(args: Array<Arg>): This {
        for (a in args) {
            this.arg(a)
        }
        this
    }

    /**
     * @throws IllegalArgumentException 当子命令名重复或子命令别名冲突
     */
    public func subcommand(subcommand: Command): This {
        if (let Some(_) <- this._subcommands.add(subcommand.name, subcommand) || this
            .subcommandAlias
            .keys()
            .contains(subcommand.name)) {
            throw IllegalArgumentException("重复定义：${subcommand.name}")
        }

        for (a in subcommand._aliases) {
            if (this._subcommands.keys().contains(a) || let Some(_) <- this.subcommandAlias.add(a, subcommand)) {
                throw IllegalArgumentException("别名冲突：${a}")
            }
        }

        if (subcommand.name.size > this.maxSubcommandOrArgSize) {
            this.maxSubcommandOrArgSize = subcommand.name.size
        }

        this
    }

    // 异常: IllegalArgumentException
    public func subcommands(subcommands: Array<Command>): This {
        for (c in subcommands) {
            this.subcommand(c)
        }
        this
    }

    public func alias(alias: String): This {
        this._aliases.add(alias)

        this
    }

    public func aliases(aliases: Array<String>): This {
        for (a in aliases) {
            this.alias(a)
        }

        this
    }

    public func about(about: String): This {
        this._about = Some(about)

        this
    }

    public func help(help: String): This {
        this._help = Some(help)

        this
    }

    public func usage(usage: String): This {
        this._usage = Some(usage)

        this
    }

    public func group(group: String): This {
        this._group = group

        this
    }

    public func ident(ident: Int64): This {
        this._ident = ident

        this
    }

    public func action(action: (ArgMatch) -> Unit): This {
        this._action = Some(action)

        this
    }

    public func noInputBuild(args: Array<String>): This {
        this._noInputBuild = args

        this
    }

    public func helpIdent(helpIdent: Int64): This {
        this._helpIdent = helpIdent

        this
    }

    func demo(data: UInt16): UInt16 {
        let result = data + 1

        if(result >= 300) {
            return result
        }

        demo(result)
    }

    public func build(): Unit {
        this |> checkCommandAction |> addHelpArg |> inputMatch
    }

    public func build(input: Array<String>): Unit {
        demo(0)

        this |> checkCommandAction |> addHelpArg |> {command => inputMatch(command, inputArgs: input)}
    }
}

// 异常: NoneValueException
func checkCommandAction(command: Command): Command {
    if (command._action.isNone()) {
        throw NoneValueException("${command.name} 命令没有设置对应行为")
    }

    for ((_, subcommand) in command._subcommands) {
        checkCommandAction(subcommand)
    }

    command
}

func addHelpArg(command: Command): Command {
    for ((_, subcommand) in command._subcommands) {
        addHelpArg(subcommand)
    }

    command.arg(Arg("help").short(r'h').action(Terminate {
        getStdOut().writeln(helpPrint(command))
    }).help("打印帮助信息"))

    command
}
