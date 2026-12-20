# k-format-diff

K0360 · 统一差异解析 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unified Diff 区块 (@@ -old_s,old_c +new_s,new_c @@) 解析器，核验上下文/删除/新增行数与区块头声明精确一致，拒绝非法行前缀或计数漂移。

## 架构与安装

根门面 [`format_diff.k`](format_diff.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_diff;`：

```sh
k add kense-labs/k-format-diff --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_diff.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖不同增删改行数、声明计数不符、缺失 @@ 头与非法行前缀共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
