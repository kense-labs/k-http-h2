# k-http-h2

K0434 · 多路传输 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 9113 HTTP/2 流复用与流控状态机：校验客户端奇数/服务端偶数递增流 ID、并发流上限及发送窗口溢出防护。

## 架构与安装

根门面 [`http_h2.k`](http_h2.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_h2;`：

```sh
k add kense-labs/k-http-h2 --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_h2.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：客户端/服务端奇偶校验、流 ID 单调递增、并发上限与 WINDOW_UPDATE 2^31-1 溢出边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
