package cli

import std.collection.{HashMap, ArrayList}

// Note, 该变量是为了help方面使用

public class Command {
    var _group = "Commands"
    var _about = Option<String>.None
    var _usage = Option<String>.None
    var _help = Option<String>.None
    var _action = Option<(ArgMatch) -> Unit>.None
    var subcommands = Option<HashMap<String, Command>>.None
    var requireArgs = Option<ArrayList<String>>.None
    var setValueArgs = Option<ArrayList<String>>.None
    // Note: i64方便output转换为空格数量
    var _ident = 2i64
    var _helpIdent = 6i64
    // Hack, 当前版本使用Terminate(func)编译器报错, 暂时通过input开洞实现
    let args = HashMap<String, Arg>([("help", Arg("help"))])

    public Command(let name: String) {}

    // 异常: IllegalArgumentException
    public func arg(arg: Arg): This {
        match (this.args.get(arg.name)) {
            case Some(_) => throw IllegalArgumentException("重复定义: ${arg.name}")
            case None =>
                this.args.add(arg.name, arg)

                if (arg._isRequire) {
                    this.requireArgs = this.requireArgs.getOrDefault {ArrayList()}
                    this.requireArgs?.add(arg.name)
                }

                if (arg.value.isSome()) {
                    this.setValueArgs = this.setValueArgs.getOrDefault {ArrayList()}
                    this.setValueArgs?.add(arg.name)
                }
        }

        this
    }

    // 异常: IllegalArgumentException
    public func subcommand(subcommand: Command): This {
        match ((this.subcommands?.get(subcommand.name)).flatten()) {
            case Some(t) => throw IllegalArgumentException("重复定义: ${subcommand.name}")
            case None =>
                this.subcommands = this.subcommands.getOrDefault {HashMap()}
                this.subcommands?.add(subcommand.name, subcommand)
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

    public func helpIdent(helpIdent: Int64): This {
        this._helpIdent = helpIdent

        this
    }

    // 开始获取终端输入
    public func build(): Unit {
        this |> inputMatch
    }
}
