# 安全策略

**[English](SECURITY.md)** · 简体中文

Rosetta 是两种语言的教学实现。它的 Scheme 解释器会求值任何交给它的内容，C 前端会
解析任何交给它的内容。两者都不用于运行不可信输入，也不提供沙箱。

## 报告漏洞

请到 <https://github.com/turlamai-labs/rosetta/security/advisories/new> 创建私密安全
公告，附上输入、所属阶段和 Racket 版本。

## 范围

欢迎报告：任何阶段对畸形输入的崩溃（每个阶段必须抛出带位置的错误，不能让宿主异常
泄漏出去）；小输入导致的资源耗尽。不在范围内：任何需要运行不可信程序的场景，Rosetta
不是为此设计的。
