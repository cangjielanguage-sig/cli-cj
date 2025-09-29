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
    }(helpPrinter)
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

func getCommandSubcommands(command: Command, helpPrinter: ArrayList<String>) {
    if (!command._subcommands.isEmpty()) {
        let data = StringBuilder()
        let groups = HashMap<String, ArrayList<Command>>()

        for ((_, i) in command._subcommands) {
            match (groups.get(i._group)) {
                case Some(x) => x.add(i)
                case None => groups.addIfAbsent(i._group, ArrayList([i]))
            }
        }

        for ((k, v) in groups) {
            "${k}:\n" |> data.append

            for ((n, i) in v.iterator().enumerate()) {
                Array(command._ident, repeat: " ") |> data.append

                // 实现上下帮助信息对齐, 下方args同理
                i.name.padEnd(command.maxSubcommandOrArgSize) |> data.append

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
    if (!command._args.isEmpty()) {
        let data = StringBuilder()
        let groups = HashMap<String, ArrayList<Arg>>()

        for ((_, i) in command._args) {
            if (let Some(t) <- i.positionalArgsSetting?.onlyPositionalArgs && t) {
                continue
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

                let shortAndLong = StringBuilder()
                if (let Some(x) <- i._short) {
                    "-${x}, " |> shortAndLong.append
                }
                if (!i.shortOnly) {
                    "--${i.name}" |> shortAndLong.append
                }
                shortAndLong.toString().padEnd(command.maxSubcommandOrArgSize) |> data.append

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
