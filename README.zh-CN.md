# Rosetta

**[English](README.md)** · 简体中文

用 Racket 分别实现 C 语言与 Scheme 语言：一个是 C 子集的参考词法/语法分析器，一个是
Scheme 的参考解释器。写法以可读为第一目标：每一个阶段都是一个普通函数，没有任何
生成的代码。

**状态：骨架。** Scheme 解释器已能运行含闭包、命名 `let`、尾调用和算术的程序。C 前端
已完成词法分析；语法分析、类型检查、代码生成是后续里程碑。

## 安装与运行

```
raco pkg install --auto --link
racket -i -e '(require rosetta/main)'
```

```
> (scheme-run "(let loop ((i 0) (acc 0))
                (if (= i 10) acc (loop (+ i 1) (+ acc i))))")
'(45)
> (map token-text (tokenize "int main(void) { return 0; }"))
'("int" "main" "(" "void" ")" "{" "return" "0" ";" "}" "")
```

## 两种语言，同一种写法

| 前端 | 流水线 | 状态 |
|---|---|---|
| Scheme | 读入 → 求值 | 带闭包、尾调用的解释器 |
| C | 词法 → 语法 → 类型 → 生成 | 词法已完成；语法分析下一步 |

```
rosetta/scheme/   基于不可变环境的解释器
rosetta/c/        词法（已完成）、语法、类型、代码生成
rosetta-test/     每个阶段的 rackunit 测试
rosetta-doc/scribblings  Scribble 手册
docs/             路线图、ADR、HISTORY
```

## 范围与边界

| 领域 | 当前证据 | 边界 |
|---|---|---|
| Scheme | 闭包、命名 let、常量栈的尾调用 | 无 `define`、`letrec*`、字符串、向量、续延 |
| C | 带位置和注释的 token | 尚无语法分析、类型、代码生成 |
| 构建 | `raco test -p rosetta` | CI 在 Linux 与 Windows 上运行同一套测试 |

## 方向

两种语言用同一种风格实现：不可变数据、每个阶段一个函数、公共入口带合约、每个阶段
按自己的不变量测试。C 子集就是编译器在预处理之后看到的样子，所以不需要绕开一个
预处理器去学习。见[路线图](docs/ROADMAP.md)和[刻意不做的事](docs/HISTORY.md)。

Rosetta 是 [Anvil](https://github.com/turlamai-labs/anvil) 的伴生项目：它讲解的正是
Anvil 内核所用的语言。

## 参与

见 [CONTRIBUTING](CONTRIBUTING.md) 与 [SECURITY](SECURITY.md)。

[MIT](LICENSE)。
