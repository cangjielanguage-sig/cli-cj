# v0.4.1

## 修复

- **帮助命令输出对齐**: 修复 help 输出信息没有左对齐的问题

# v0.4.0

## 新增功能

- **getCallCount 方法**: 为 `Arg` 类添加 `getCallCount()` 方法，用于获取参数被调用的次数

## 修复

- **文件名修正**: 更正文件名 `conver_from_string.cj` 为 `convert_from_string.cj`

# v0.3.0

## BREAKING CHANGE

- **ConvertFromString 接口**: 新增 `ConvertFromString<T>` 接口，统一类型转换逻辑
- **移除 String 专用 API**: 移除了 `getString`, `tryGetString`, `getStringArray`, `tryGetStringArray` 方法, 替代方案: 使用 `get<String>()`, `tryGet<String>()`, `getArray<String>()`, `tryGetArray<String>()`

# 重要说明(2026-01-07)

项目将上传到中心仓，但之前的版本号未按语义化版本规范管理，因此当前需要对CHANGELOG和版本号进行更改，特此说明。

# v0.2.0

## 新增功能

- **noInputBuild 支持**: 为无输入参数命令添加默认行为支持
  - 新增 `noInputBuild(args: Array<String>): This` 方法
  - 允许为无输入参数命令定义默认输入参数
  - 改进子命令提取机制
  - 添加全面的测试覆盖

- **自定义命令行参数**: 添加接受自定义命令行输入参数的方法
- **批量操作方法**: 添加批量添加参数和子命令的方法
- **短参数独占模式**: 添加短参数独占模式支持
- **帮助命令短参数**: 添加短参数名 `-h` 给 `--help` 参数

## 修复

- **帮助命令退出码**: 帮助命令现在以状态码 0 正常退出

# v0.1.0

基本实现cli输入解析、帮助信息打印