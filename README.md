# k-distributed-snapshot

K0798 · 状态快照传输 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

分块状态快照原子安装器，校验快照任期/索引单调递增、块序号连续及完整性校验和，末块验证通过后才安装生效。

## 架构与安装

根门面 [`distributed_snapshot.k`](distributed_snapshot.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import distributed_snapshot;`：

```sh
k add kense-labs/k-distributed-snapshot --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](distributed_snapshot.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：任期单调 0..1、块序连续 0..1、校验和有效 0..1 与总块数 1..2 共 24 组快照加载。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
