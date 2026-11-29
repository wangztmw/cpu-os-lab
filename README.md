# cpu-os-lab

从逻辑门开始，用**华科改良版 Logisim** 画出一颗五级流水 CPU，再在上面跑自己写的 mini OS。

参照：华中科技大学 谭志虎《计算机硬件系统设计》/《硬件综合训练》课设体系。

## 快速开始

```bash
./run.sh                        # 打开 Logisim-hust
./run.sh mars                   # 打开 MARS（写汇编）
./run.sh asm asm/test/x.asm     # 汇编 → x.hex（导入 ROM）
```

## 目录

```
docs/roadmap.md     # ★ 完整学习路线图（8 个 Phase）
docs/isa.md         # 自定义指令集手册（待填）
docs/memmap.md      # 内存/MMIO 地址映射（待填）
tools/              # Logisim-hust + MARS，说明见 tools/README.md
circuits/
  01_logic/         # 组合/时序基础
  02_alu/           # 运算器
  03_single/        # 单周期 CPU
  04_multi/         # 多周期 CPU
  05_pipeline/      # 五级流水 CPU
  06_os/            # CPU + 外设 + OS 整机
asm/test/           # 验证用汇编（排序、递归、字符串）
asm/os/             # mini OS 及应用程序
ref/                # Python 参考模型（对拍用）
```

## 当前进度

Phase 0 环境 ✅ 完成 → 下一步 Phase 1（组合逻辑）
详见 `docs/roadmap.md` 第 5 节进度看板。
