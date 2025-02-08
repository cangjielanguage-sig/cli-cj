# cli-cj

一个简单的cli库

示例:
```cangjie
import cli_cj.{Arg, Command}

main() {
    Command("")
        .usage("demo [Options] <Command>")
        .about("cli demo")
        .subcommand(
            Command("update")
                .group("Command")
                .help("test")
            )
        .arg(
            Arg("name")
                .short(r'n')
                .help("person")
                .group("Options")
            )
        .build()
}
```

```bash
$ demo
cli demo

demo [Options] <Command>

Command:
  update        test

Options:
  -n, --name         person
```

# 帮助信息模板

![](docs/images/帮助信息模板.png)