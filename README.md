# k-async-singleflight

K0153 · 合并相同请求 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

同键并发请求合并器(singleflight)，首个请求者成为执行领导者，同键并发到达者自动合并为等待者，完成后释放槽位。

## 架构与安装

根门面 [`async_singleflight.k`](async_singleflight.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_singleflight;`：

```sh
k add kense-labs/k-async-singleflight --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_singleflight.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：容量 1..2 下对相同键与不同键发起并发加入，核对首槽(slot 0)合并、等待计数与满表拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
