# Ledger

**[English](README.md)** · 简体中文

一个用 Racket 写的、以可读为第一目标的关系型数据库：槽式页、缓冲池、B+ 树、预写
日志和事务，每一层都是一个模块，不变量就写在维护它的代码旁边。查询接口的目标是
与 Racket 的 `db` 库兼容。

**状态：骨架。** 带 CRC-32 校验和的页已经实现并测试。缓冲池、B+ 树、WAL 和 SQL 层
是后续里程碑。

## 安装与运行

```
raco pkg install --auto --link
racket -e '(require ledger/main)'
```

```
> (define p (make-page 256))
> (page-insert! p #"customer-7")
0
> (page-ref p 0)
#"customer-7"
> (bytes->page (page->bytes p))
#(struct:page ...)
```

## 分层

| 层 | 职责 | 状态 |
|---|---|---|
| `ledger/page` | 槽式页、空闲空间核算、校验和 | 已完成 |
| `ledger/buffer` | 固定页与脏页、LRU 替换 | 下一步 |
| `ledger/btree` | 基于页的有序键值存储 | 规划中 |
| `ledger/wal` | 追加日志、恢复时重做 | 规划中 |
| `ledger/tx` | 可串行化事务、锁表 | 规划中 |
| `ledger/sql` | 解析、规划、`db` 兼容接口 | 规划中 |

## 范围与边界

| 领域 | 当前证据 | 边界 |
|---|---|---|
| 页 | 往返序列化、删除、校验和能发现翻转的位 | 尚无压实 |
| 校验和 | CRC-32 对照标准向量 | 尚未持久化到任何地方 |
| 并发 | 无 | 缓冲池出现之前为单线程 |

## 方向

每一层都写两遍：一遍是代码，一遍是它维护的不变量。手册会带着一行数据走完从插入、
持久化到崩溃恢复的全过程。见[路线图](docs/ROADMAP.md)和[刻意不做的事](docs/HISTORY.md)。

## 参与

见 [CONTRIBUTING](CONTRIBUTING.md) 与 [SECURITY](SECURITY.md)。

[MIT](LICENSE)。
