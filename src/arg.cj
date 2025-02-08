package cli_cj

public class Arg {
    var _group = Option<String>.None
    var _help = Option<String>.None
    var _short = Option<Rune>.None

    // ID同时作为长参数, 长参数默认启用
    public Arg(let name: String) {
    }

    public func short(short: Rune) {
        this._short = Some(short)

        this
    }

    public func group(group: String) {
        this._group = Some(group)

        this
    }

    public func help(help: String) {
        this._help = Some(help)

        this
    }
}
