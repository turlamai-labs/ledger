# 安全策略

**[English](SECURITY.md)** · 简体中文

Ledger 是一个为教学而写的存储引擎。它没有网络接口，也没有访问控制：能调用它的代码
就能读取它打开的文件。

## 报告漏洞

请到 <https://github.com/turlamai-labs/ledger/security/advisories/new> 创建私密安全
公告，附上执行的操作、涉及的字节和 Racket 版本。

## 范围

欢迎报告：校验和不匹配的页或日志帧被静默接受；路线图声称能 survive 的崩溃后发生数据
丢失；小输入导致无界内存占用。不在范围内：数据库文件的机密性，这由调用方负责。
