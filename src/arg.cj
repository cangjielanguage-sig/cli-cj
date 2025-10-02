package cli

import std.convert.Parsable
import std.collection.{ArrayList, HashMap}

public class Arg {
    var _group = "Options"
    var _help = None<String>
    var _short = None<String>
    var _action = ArgAction.Set
    var _isRequired = false
    var shortOnly: Bool = false
    var positionalArgsSetting = None<PositionalArgsSetting>
    let value = ArrayList<String>()

    /* ID同时作为长参数, 长参数默认启用
       默认参数调用行为: Set */
    public Arg(let name: String) {}

    public init(short: Rune) {
        this._short = short.toString()
        this.name = short.toString()
        this.shortOnly = true
    }

    // 异常: IllegalStateException
    public func short(short: Rune): This {
        if (this.shortOnly) {
            throw IllegalStateException("Short argument \"-${this.name}\" should not be set twice.")
        }
        this._short = Some(short.toString())

        this
    }

    public func group(group: String): This {
        this._group = group

        this
    }

    public func defaultValue<T>(value: T): This where T <: ToString {
        this.value.add(value.toString())

        this
    }

    public func defaultValue<T>(value: Array<T>): This where T <: ToString {
        for (_value in value) {
            this.value.add(_value.toString())
        }

        this
    }

    public func help(help: String): This {
        this._help = Some(help)

        this
    }

    public func required(required: Bool): This {
        this._isRequired = required

        this
    }

    public func action(action: ArgAction): This {
        match (action) {
            case ArgAction.SetTrue => this.value.add("false")
            case ArgAction.SetFalse => this.value.add("true")
            case _ => ()
        }

        this._action = action

        this
    }

    /**
     * @parma min 位置参数传入的最小次数要求
     * @parma max 位置参数传入的最大次数要求
     * @throws IllegalArgumentException 若传入次数的最小值＞最大值
     */
    public func positionalArgsSet(onlyPositionalArgs: Bool, priority: UInt64, min!: UInt64 = UInt64.Min,
        max!: UInt64 = UInt64.Max): This {
        match (this._action) {
            case ArgAction.SetTrue | ArgAction.SetFalse | ArgAction.Terminate(_) => throw IllegalArgumentException(
                "该参数的类型不接收位置参数: ${this.name}")
            case _ =>
                if (min > max) {
                    throw IllegalArgumentException("接收数量的最小值不能＞最大值")
                }
        }

        if (this.positionalArgsSetting.isNone()) {
            this.positionalArgsSetting = PositionalArgsSetting(onlyPositionalArgs, priority,
                InputCountRange(min, max))
        }

        this
    }

    /**
     * @throws IllegalArgumentException 若传入次数区间的起始值＞终止值
     */
    public func positionalArgsSet(onlyPositionalArgs: Bool, priority: UInt64, inputCountRange: Range<UInt64>): This {
        match (this._action) {
            case ArgAction.SetTrue | ArgAction.SetFalse | ArgAction.Terminate(_) => throw IllegalArgumentException(
                "该参数的类型不接收位置参数: ${this.name}")
            case _ =>
                if (inputCountRange.start > inputCountRange.end) {
                    throw IllegalArgumentException("接收数量的最小值不能＞最大值")
                }
        }

        this.positionalArgsSetting = PositionalArgsSetting(onlyPositionalArgs, priority,
            InputCountRange(inputCountRange.start, inputCountRange.end))

        this
    }
}

struct InputCountRange {
    InputCountRange(let min: UInt64, let max: UInt64) {}
}

struct PositionalArgsSetting {
    PositionalArgsSetting(let onlyPositionalArgs: Bool, let priority: UInt64, let inputCountRange: InputCountRange) {}
}

public enum ArgAction {
    | Set
    | SetTrue
    | SetFalse
    | Append
    | Terminate(() -> Unit)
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

    public func isEnabled(name: String): Bool {
        match (args.get(name)?.last) {
            case Some(t) where t == "true" => true
            case _ => false
        }
    }

    // Hack, 以下函数都是为了规避不能给String扩展Parsable的问题
    // 异常: NoneValueException
    public func getString(name: String): String {
        (this.args.get(name)?.last).flatten().getOrThrow()
    }

    public func tryGetString(name: String): Option<String> {
        (this.args.get(name)?.last).flatten()
    }

    // 异常: NoneValueException
    public func getStringArray(name: String): Array<String> {
        this.args.get(name).getOrThrow()
    }

    public func tryGetStringArray(name: String): Option<Array<String>> {
        this.args.get(name)
    }
}
