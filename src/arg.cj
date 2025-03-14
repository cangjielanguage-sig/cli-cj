package cli

import std.collection.{ArrayList, HashMap}

public class Arg {
    var _group = Option<String>.None
    var _help = Option<String>.None
    var _short = Option<Rune>.None
    var value = Option<ArrayList<String>>.None
    var _action = ArgAction.Set
    var _isRequire = false

    /* ID同时作为长参数, 长参数默认启用
       默认参数调用行为: Set */
    public Arg(let name: String) {
    }

    public func short(short: Rune): This {
        this._short = Some(short)

        this
    }

    public func group(group: String): This {
        this._group = Some(group)

        this
    }

    public func defaultValue<T>(value: T): This where T <: ToString {
        this.value = Some(ArrayList([value.toString()]))

        this
    }

    public func defaultValue<T>(value: Array<T>): This where T <: ToString {
        let tmp = ArrayList<String>()
        for (_value in value) {
            tmp.add(_value.toString())
        }

        this.value = Some(tmp)

        this
    }

    public func help(help: String): This {
        this._help = Some(help)

        this
    }

    public func isRequire(isRequire: Bool): This {
        this._isRequire = isRequire

        this
    }

    public func action(action: ArgAction): This {
        this._action = action

        this
    }
}

public enum ArgAction {
    | Set
    | SetTrue
    | Append
}

public struct ArgMatch {
    public ArgMatch(let args: HashMap<String, Array<String>>) {}

    public func get(name: String): Option<String> {
        match ((this.args.get(name)?.last).flatten()) {
            case Some(t) where !t.isEmpty() => Some(t)
            case _ => None
        }
    }

    public func getArray(name: String): Option<Array<String>> {
        match (this.args.get(name)) {
            // Note: input部分已经阻止了空数据输入, 若这里取第一个数据仍未空, 就可以判为SetTrue类型, 即数据为None
            case Some(t) where !t[0].isEmpty() => Some(t)
            case _ => None
        }
    }

    public func isEnable(name: String): Option<Bool> {
        match (this.args.get(name)) {
            case Some(t) =>
                if (t.isEmpty()) {
                    Some(false)
                } else {
                    Some(true)
                }
            case None => Option<Bool>.None
        }
    }
}
