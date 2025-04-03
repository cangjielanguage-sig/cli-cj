package cli

import std.collection.{ArrayList}
import std.env.{getStdErr, exit}

func handleCliException(e: CliException): Nothing {
    getStdErr().writeln(e.diplayMessage)
    exit(1)
}

abstract class CliException <: Exception {
    public prop diplayMessage: String
}

// 非法参数异常
class InvalidArgumentException <: CliException {
    public let msg: String

    public prop diplayMessage: String {
        get() {
            this.msg
        }
    }

    public init(args: Array<String>) {
        super()
        let errMessage = StringBuilder("错误: 无效的选项:")
        for (arg in args) {
            if (arg.runes().count() == 1) {
                errMessage.append(" \"-${arg}\"")
            } else {
                errMessage.append(" \"--${arg}\"")
            }
        }
        this.msg = errMessage.toString()
    }

    public override func getClassName(): String {
        "InvalidArgumentException"
    }
}

// 缺少必选参数异常
class MissingRequiredArgumentException <: CliException {
    public let msg: String

    public prop diplayMessage: String {
        get() {
            this.msg
        }
    }

    public init(input: Array<String>, target: Array<String>) {
        super()
        let errMessage = StringBuilder("错误: 缺少必选参数: ")
        let missing = ArrayList<String>(target)
        missing.removeIf(input.contains)
        for (arg in missing) {
            if (arg.runes().count() == 1) {
                errMessage.append(" \"-${arg}\"")
            } else {
                errMessage.append(" \"--${arg}\"")
            }
        }
        this.msg = errMessage.toString()
    }
    public override func getClassName(): String {
        "MissingRequiredArgumentException"
    }
}

// 参数缺少值异常
class MissingArgumentValueException <: CliException {
    public let msg: String

    public prop diplayMessage: String {
        get() {
            this.msg
        }
    }

    public init(arg: String) {
        super()
        this.msg = if (arg.runes().count() == 1) {
            "错误: \"-${arg}\" 缺少参数值"
        } else {
            "错误: \"--${arg}\" 缺少参数值"
        }
    }
    public override func getClassName(): String {
        "MissingArgumentValueException"
    }
}

// 给SetTrue/SetFalse参数赋值异常
class BoolArgumentAssignmentException <: CliException {
    public let msg: String

    public prop diplayMessage: String {
        get() {
            this.msg
        }
    }

    public init(name: String) {
        super()
        this.msg = if (name.runes().count() == 1) {
            "错误: 无法给 \"-${name}\" 赋值"
        } else {
            "错误: 无法给 \"--${name}\" 赋值"
        }
    }
    public override func getClassName(): String {
        "BoolArgumentAssignmentException"
    }
}
