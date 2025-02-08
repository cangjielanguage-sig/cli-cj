package cli_cj

import std.collection.HashMap

public class Command {
    var _group = Option<String>.None
    var _about = Option<String>.None
    var _usage = Option<String>.None
    var _help = Option<String>.None
    // Note, i64方便output转换为空格数量
    var _ident = 2i64
    var _helpIdent = 8i64
    let args = HashMap<String, Arg>()
    var subcommands = HashMap<String, Command>()
    let output = StringBuilder()

    public Command(let name: String) {}

    public func arg(arg: Arg) {
        match (this.args.get(arg.name)) {
            case Some(_) => throw IllegalArgumentException("重复定义: ${arg.name}")
            case None => this.args.add(arg.name, arg)
        }

        this
    }

    public func subcommand(subcommand: Command) {
        match (this.subcommands.get(subcommand.name)) {
            case Some(_) => throw IllegalArgumentException("重复定义: ${subcommand.name}")
            case None => this.subcommands.add(subcommand.name, subcommand)
        }

        this
    }

    public func about(about: String) {
        this._about = Some(about)

        this
    }

    public func help(help: String) {
        this._help = Some(help)

        this
    }

    public func usage(usage: String) {
        this._usage = Some(usage)

        this
    }

    public func group(group: String) {
        this._group = Some(group)

        this
    }

    public func ident(ident: Int64) {
        this._ident = ident

        this
    }

    public func helpIdent(helpIdent: Int64) {
        this._helpIdent = helpIdent

        this
    }

    // 开始获取终端输入
    public func build() {
        cliOutput(this)
    }
}
