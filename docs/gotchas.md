# 踩坑记录

> 规则：**每卡住一次，记一条**。格式固定三段：现象 → 根因 → 解法。
> 这条记录的价值会随时间指数增长——三个月后你会感谢现在的自己。

---

## 模板

```
### [日期] 一句话标题
- **现象**：看到什么（报错原文、错误结果、截图描述）
- **根因**：为什么
- **解法**：具体怎么改
- **适用范围**：这个坑会在哪几个 Phase 复现
```

---

## 已收录

### Logisim 启动时终端报 "couldn't connect to the URL requested"
- **现象**：启动后 stderr 打印两行 `Although an Internet connection should be available, the system couldn't connect to the URL requested` / `Please contact the software maintainer`
- **根因**：Logisim-hust 启动时尝试联网拉在线帮助/检查更新，被墙或网络受限
- **解法**：忽略，不影响任何功能。`run.sh` 已用 `2>/dev/null` 屏蔽
- **适用范围**：所有 Phase

### MARS 汇编出来的程序在 Logisim 里跳转到奇怪地址
- **现象**：`j label` / `la $t0, msg` 之后 CPU 跳到 `0x004xxxxx` 这种地址，IM 里是空的
- **根因**：MARS 的 `.text` 段默认基址 `0x00400000`，Logisim IM 基址 `0x00000000`；相对跳转没事，绝对地址全错
- **解法**：MARS → `Settings → Memory Configuration` 把 `.text` 改到 `0x00000000`；或避免使用绝对地址伪指令
- **适用范围**：Phase 2 起，每次从汇编到 ROM 都要注意

### MARS 里 `li $v0,10 / syscall` 在自制 CPU 上停不下来
- **现象**：程序跑完后 PC 继续往下取指，执行 ROM 里的空白变成随机指令
- **根因**：`syscall 10` 是 MARS 模拟器的约定，不是硬件行为；自制 CPU 没有 MARS 的 syscall 处理
- **解法**：定义一条 `halt` 编码（建议 `0xFC000000`），控制器识别后拉高 `Halt` 信号冻结 PC。MARS 里用 `.word 0xFC000000` 手工插入
- **适用范围**：Phase 2 起所有测试程序

### macOS 上 `brew install --cask temurin` 卡死 / 需要 sudo 密码
- **现象**：下载进度极慢，最后 `Error: SIGTERM`；或提示输入管理员密码
- **根因**：pkg 安装器要 root 权限，且 Adoptium 下载源在国内很慢
- **解法**：**别装**。直接用 PyCharm CE 自带的 JBR 21：`/Applications/PyCharm CE.app/Contents/jbr/Contents/Home`，`run.sh` 已自动探测
- **适用范围**：Phase 0（已解决）
