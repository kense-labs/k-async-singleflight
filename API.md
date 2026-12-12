# 合并相同请求接口草案

建议导入名为 `async_singleflight`。以下为讨论用伪签名，未承诺 K ABI。

```text
join_request(input, options) -> Result
singleflight_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 任务与调度事件，首个夹具使用「为合并相同请求构造最小有效任务与调度事件，调用 join_request。对照组覆盖一个已完成任务和两个等待任务」 |
| 成功 | 返回完成或取消结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。取消竞争后不得重复通知 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
