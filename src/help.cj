package cli

import std.collection.{ArrayList, fold, HashMap}

func helpPrint(command: Command) {
    let helpPrinter = ArrayList<String>()

    getCommandAbout(command, helpPrinter)
    getCommandUsage(command, helpPrinter)
    getCommandSubcommands(command, helpPrinter)
    getCommandArgs(command, helpPrinter)

    fold(StringBuilder()) {
        i: StringBuilder, t: String =>
        i.append(t + "\n\n")
        i
    }(helpPrinter) |> print
}

func getCommandAbout(command: Command, helpPrinter: ArrayList<String>) {
    if (let Some(t) <- command._about) {
        helpPrinter.add(t)
    }
}

func getCommandUsage(command: Command, helpPrinter: ArrayList<String>) {
    if (let Some(t) <- command._usage) {
        helpPrinter.add(t)
    }
}

// todo, 子命令和参数的输出需要更好的格式化方式重写
func getCommandSubcommands(command: Command, helpPrinter: ArrayList<String>) {
    if (!command.subcommands.isEmpty()) {
        let data = StringBuilder()
        var maxCommandNameLength = 0
        let groups = HashMap<String, ArrayList<Command>>()

        for ((_, i) in command.subcommands) {
            if (i.name.size > maxCommandNameLength) {
                maxCommandNameLength = i.name.size
            }

            match (groups.get(i._group)) {
                case Some(x) => x.add(i)
                case None => groups.addIfAbsent(i._group, ArrayList([i]))
            }
        }

        for ((k, v) in groups) {
            "${k}:\n" |> data.append

            for ((n, i) in v.iterator().enumerate()) {
                Array(command._ident, repeat: " ") |> data.append
                i.name.padEnd(maxCommandNameLength) |> data.append
                Array(command._helpIdent, repeat: " ") |> data.append
                i._help.getOrDefault({=> ""}) |> data.append

                if (n != v.size - 1) {
                    "\n" |> data.append
                }
            }
        }

        data.toString() |> helpPrinter.add
    }
}

func getCommandArgs(command: Command, helpPrinter: ArrayList<String>) {
    if (!command.args.isEmpty()) {
        let data = StringBuilder()
        var maxArgNameLength = 0
        let groups = HashMap<String, ArrayList<Arg>>()

        for ((_, i) in command.args) {
            if (i.name.size > maxArgNameLength) {
                maxArgNameLength = i.name.size
            }

            match (groups.get(i._group)) {
                case Some(x) => x.add(i)
                case None => groups.addIfAbsent(i._group, ArrayList([i]))
            }
        }

        for ((k, v) in groups) {
            if (k != "") {
                "${k}:\n" |> data.append
            }

            for ((n, i) in v.iterator().enumerate()) {
                Array(command._ident, repeat: " ") |> data.append

                if (let Some(x) <- i._short) {
                    "-${x}, " |> data.append
                    maxArgNameLength++
                }

                // Note, 和上面一起把-, --,逗号和空格的长度算进去
                maxArgNameLength += 4
                // Note: 实现上下帮助信息对齐
                "--${i.name.padEnd(maxArgNameLength)} " |> data.append

                Array(command._helpIdent, repeat: " ") |> data.append
                i._help.getOrDefault({=> ""}) |> data.append

                if (n != v.size - 1) {
                    "\n" |> data.append
                }
            }
        }

        data.toString() |> helpPrinter.add
    }
}
