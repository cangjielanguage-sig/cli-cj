package cli_cj

import std.collection.{ArrayList, HashMap}

/*
输出模板:
about

usage

group:
indent short, long help
 */
func cliOutput(command: Command) {
    let output = command |> aboutOutput |> usageOutput |> subcommandOutput |> argsOutput
    output.output |> print
}

func aboutOutput(command: Command): Command {
    if (let Some(x) <- command._about) {
        x + "\n\n" |> command.output.append
    }

    command
}

func usageOutput(command: Command): Command {
    if (let Some(x) <- command._usage) {
        x + "\n\n" |> command.output.append
    }

    command
}

// Todo: 需要补上各种信息缺失情况的处理
func subcommandOutput(command: Command): Command {
    if (!command.subcommands.isEmpty()) {
        var maxCommandNameLength = 0
        let groups = HashMap<String, ArrayList<Command>>()

        for ((_, i) in command.subcommands) {
            if (i.name.size > maxCommandNameLength) {
                maxCommandNameLength = i.name.size
            }

            match (groups.get(i._group.getOrDefault({=> ""}))) {
                case Some(x) => x.add(i)
                case None => groups.addIfAbsent(i._group.getOrDefault({=> ""}), ArrayList([i]))
            }
        }

        for ((k, v) in groups) {
            if (k != "") {
                "${k}:\n" |> command.output.append
            }

            for (i in v) {
                Array(command._ident, repeat: " ") |> command.output.append
                i.name.padEnd(maxCommandNameLength) |> command.output.append
                Array(command._helpIdent, repeat: " ") |> command.output.append
                i._help.getOrDefault({=> ""}) |> command.output.append
                "\n" |> command.output.append
            }
        }

        "\n" |> command.output.append
    }

    command
}

// Todo: 需要补上各种信息缺失情况的处理
func argsOutput(command: Command) {
    if (!command.args.isEmpty()) {
        var maxArgNameLength = 0
        let groups = HashMap<String, ArrayList<Arg>>()

        for ((_, i) in command.args) {
            if (i.name.size > maxArgNameLength) {
                maxArgNameLength = i.name.size
            }

            match (groups.get(i._group.getOrDefault({=> ""}))) {
                case Some(x) => x.add(i)
                case None => groups.addIfAbsent(i._group.getOrDefault({=> ""}), ArrayList([i]))
            }
        }

        for ((k, v) in groups) {
            if (k != "") {
                "${k}:\n" |> command.output.append
            }

            for (i in v) {
                Array(command._ident, repeat: " ") |> command.output.append

                if (let Some(x) <- i._short) {
                    "-${x}, " |> command.output.append
                }

                // Note: 实现上下帮助信息对齐
                "--${i.name.padEnd(maxArgNameLength)} " |> command.output.append

                Array(command._helpIdent, repeat: " ") |> command.output.append
                i._help.getOrDefault({=> ""}) |> command.output.append

                "\n" |> command.output.append
            }
        }
    }

    command
}
