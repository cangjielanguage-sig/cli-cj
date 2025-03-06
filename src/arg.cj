package cli

import std.collection.ArrayList

public class Arg {
    var _group = Option<String>.None
    var _help = Option<String>.None
    var _short = Option<Rune>.None
    var value = Option<ArrayList<String>>.None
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

    public func defaultValue(value: ToString) {
        this.value = Some(ArrayList([value.toString()]))

        this
    }

    public func defaultValue(value: Array<ToString>) {
        let tmp = ArrayList<String>()
        for (_value in value) {
            tmp.add(_value.toString())
        }

        this.value = Some(tmp)

        this
    }

    public func help(help: String) {
        this._help = Some(help)

        this
    }

    public func isRequire(isRequire: Bool) {
        this._isRequire = isRequire

        this
    }
}
