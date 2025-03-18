# cli-cj

一个简单的cli库

输入示例:
```cangjie
import cli.*

main() {
    Command("")
        .arg(
            Arg("name")
                .short(r'n')
                .action(ArgAction.Set)
                .defaultValue(1)
            )
        .action({ args =>
            args.get<UInt8>("name") |> println
            args.getArray<UInt8>("name") |> println
            args.isEnable("name") |> println
        })
        .build()
}
```

```bash
$ main --name 2 -n 3
3
[1, 2, 3]
true
```