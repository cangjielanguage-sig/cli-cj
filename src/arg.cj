package cli_cj

public class Arg {
    var _group = Option<String>.None
    var _help = Option<String>.None
    var _short = Option<Rune>.None
    var _value = Option<String>.None
    var _action = ArgAction.Set
    var _isRequire = false

    /* ID同时作为长参数, 长参数默认启用
       默认参数调用行为: Set */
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

    public func defaultValue(value: String) {
        this._value = Some(value)

        this
    }

    public func help(help: String) {
        this._help = Some(help)

        this
    }

    public func action(action: ArgAction) {
        this._action = action

        this
    }

    public func isRequire(isRequire: Bool) {
        this._isRequire = isRequire

        this
    }
}

public enum ArgAction {
    | Set
    | SetTrue
    | Append
}
