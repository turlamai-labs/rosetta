# Contributing

**[English](CONTRIBUTING.md)** · 简体中文

## 基本规则

- 添加任何东西之前先读 `docs/adr/` 与 `docs/HISTORY.md`。决策改变时写新 ADR，不要
  改写历史。
- 每个阶段都是处理不可变数据的函数，并带合约。唯一允许的修改是命名 `let` 的自
  引用打结处，并且要写注释。
- 代码注释用英文，注释在维护不变量的代码旁边重述该不变量。
- 修改公共函数时，同一改动里更新合约、手册章节和测试。
- 错误带位置。新增错误路径要有测试断言该位置。

## 流程

1. 先开 issue，写明 `docs/ROADMAP.md` 中的里程碑。
2. 从 `main` 拉分支，加入该阶段、其测试与手册章节。
3. 运行 `raco test -p rosetta` 与 `racket scripts/fmt-check.rkt`。
4. 提 PR，CI 通过后合并。

## 报告问题

附上 Racket 版本、触发问题的输入和带位置的完整错误信息。
