package cli

import std.convert.Parsable
import std.collection.{ArrayList, HashMap}

public class Arg {
    var _group = "Options"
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
        this._group = group

        this
    }

    public func defaultValue<T>(value: T): This where T <: ToString {
        this.value = Some(ArrayList([value.toString()]))

        this
    }

    public func defaultValue<T>(value: Iterable<T>): This where T <: ToString {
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
        match (action) {
            case ArgAction.SetTrue => this.value = Some(ArrayList(["false"]))
            case ArgAction.SetFalse => this.value = Some(ArrayList(["true"]))
            case _ => ()
        }

        this._action = action

        this
    }
}

public enum ArgAction {
    | Set
    | SetTrue
    | SetFalse
    | Append
    // Bug, 有问题, 暂时无法使用
    // | Terminate(() -> Unit)
    | ...
}

public struct ArgMatch {
    public ArgMatch(let args: HashMap<String, Array<String>>) {}

    /*  异常: 
        IllegalArgumentException
        NoneValueException */
    public func get<T>(name: String): T where T <: Parsable<T> {
        T.parse((this.args.get(name)?.last).flatten().getOrThrow())
    }

    public func tryGet<T>(name: String): Option<T> where T <: Parsable<T> {
        match ((this.args.get(name)?.last).flatten()) {
            case None => None
            case Some(t) => T.tryParse(t)
        }
    }

    /*  异常: 
        IllegalArgumentException
        NoneValueException */
    public func getArray<T>(name: String): Array<T> where T <: Parsable<T> {
        let data = ArrayList<T>()

        for (v in this.args.get(name).getOrThrow()) {
            data.add(T.parse(v))
        }

        data.toArray()
    }

    public func tryGetArray<T>(name: String): Option<Array<T>> where T <: Parsable<T> {
        match (this.args.get(name)) {
            case None => None
            case Some(t) =>
                let data = ArrayList<T>()

                for (v in t) {
                    match (T.tryParse(v)) {
                        case None => return None
                        case Some(k) => data.add(k)
                    }
                }

                Some(data.toArray())
        }
    }

    public func isEnable(name: String): Bool {
        match (args.get(name)?.last) {
            case Some(t) where t == "false" => false
            case Some(_) => true
            case None => false
        }
    }
}
