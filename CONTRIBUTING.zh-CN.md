# Contributing

**[English](CONTRIBUTING.md)** · 简体中文

## 基本规则

- 添加任何东西之前先读 `docs/adr/` 与 `docs/HISTORY.md`。决策改变时写新 ADR，不要
  改写历史。
- 一层不读取上层的文件格式。
- 每个落盘结构都带校验和；测试要翻转一位来证明校验和能发现错误。
- 代码注释用英文，注释在维护不变量的代码旁边重述该不变量。
- 修改公共函数时，同一改动里更新合约、手册章节和测试。

## 流程

1. 先开 issue，写明 `docs/ROADMAP.md` 中的里程碑。
2. 从 `main` 拉分支，加入该层、其测试与手册章节。
3. 运行 `raco test -p ledger` 与 `racket scripts/fmt-check.rkt`。
4. 提 PR，CI 通过后合并。

## 报告问题

附上 Racket 版本、执行的操作、涉及的页或日志字节，以及完整错误信息。
