# cpu-os-lab

> 从逻辑门开始，用 **华科改良版 Logisim** 画出一颗五级流水 CPU，再在上面跑自己写的 mini OS。

参照：华中科技大学 谭志虎《计算机硬件系统设计》/《硬件综合训练》课设体系。
目标：**自己画的 CPU → 自己写的 OS → 自己写的应用**，软硬全栈闭环。

---

## 快速开始

```bash
./run.sh                        # 打开 Logisim-hust（自动探测 Java，无需安装）
./run.sh mars                   # 打开 MARS（写 MIPS 汇编）
./run.sh asm asm/test/x.asm     # 汇编 → x.hex（可直接 Load 进 Logisim ROM）
./run.sh help                   # 看全部用法
```

环境要求：**只要有 Java 17+ 就行**。本机已利用 PyCharm CE 自带的 JBR 21，零额外安装。

---

## 路线图（8 个 Phase · 约 20–26 周）

| Phase | 内容 | 周期 | 状态 |
|---|---|---|---|
| **0** | 环境（Logisim-hust + MARS + run.sh） | 1 周 | ✅ 完成 |
| **1** | 数字逻辑与部件（译码器/MUX/ALU/RegFile/存储器） | 3 周 | 🟢 下一步 |
| **2** | 单周期 MIPS CPU（24 条指令） | 3 周 | ⬜ |
| **3** | 多周期 CPU + 微程序控制器 | 2 周 | ⬜ |
| **4** | 五级流水 CPU（转发/阻塞/分支预测） | 4 周 | ⬜ |
| **5** | CP0 + 中断与异常 | 2 周 | ⬜ |
| **6** | **mini OS**（调度器 + syscall + shell） | 5 周 | ⬜ |
| **7** | 选做（Cache / VGA / 上板） | — | ⬜ |

详细任务清单、验收标准、坑位预警 → **[docs/roadmap.md](docs/roadmap.md)**

---

## 文档

| 文件 | 内容 |
|---|---|
| [docs/roadmap.md](docs/roadmap.md) | ★ 总路线图：8 个 Phase、每周任务、验收程序、常见坑 |
| [docs/isa.md](docs/isa.md) | 指令集手册：24 条 MIPS 指令编码、控制信号表、ALU 控制码 |
| [docs/memmap.md](docs/memmap.md) | 内存/MMIO 映射、PCB 结构、上下文切换流程 |
| [docs/gotchas.md](docs/gotchas.md) | 踩坑记录（现象 → 根因 → 解法） |
| [tools/README.md](tools/README.md) | 工具来源、校验依据、MARS 地址坑位 |

---

## 目录

```
cpu-os-lab/
├─ run.sh                  # 统一启动器（Logisim / MARS / 汇编）
├─ tools/
│  ├─ Logisim-hust.jar     # 华科改良版 Logisim 2.15.0.2（唯一使用）
│  └─ Mars.jar             # MARS 4.5.1
├─ docs/                   # roadmap / isa / memmap / gotchas
├─ circuits/
│  ├─ 01_logic/            # 组合/时序基础
│  ├─ 02_alu/              # 运算器
│  ├─ 03_single/           # 单周期 CPU
│  ├─ 04_multi/            # 多周期 CPU
│  ├─ 05_pipeline/         # 五级流水 CPU
│  └─ 06_os/               # CPU + 外设 + OS 整机
├─ asm/
│  ├─ test/                # 验证用汇编（排序、递归、字符串）
│  └─ os/                  # mini OS 及应用程序
└─ ref/                    # Python 参考模拟器（对拍用）
```

---

## 为什么只用华科版 Logisim

课程 `.circ` 和头歌 Educoder 自动评测只认 **Logisim-hust**（意大利版 Logisim-ITA 的华科再分支，v2.15.0.2）。

混用其它分支（evolution / 原版 2.7）会出现"电路看着一模一样、评测就是不过"的玄学问题，
排查成本远超收益。所以本仓库把工具链钉死在一个版本上。

校验方法（确认不是山寨 jar）：

```bash
python3 -c "
import zipfile,re
z=zipfile.ZipFile('tools/Logisim-hust.jar')
d=z.read('com/cburch/logisim/gui/start/AboutCredits.class')
print([m.group().decode() for m in re.finditer(rb'[ -~]{4,}',d) if 'HUST' in m.group().decode()])
"
# → ['HUST Tiger']
```

---

## 最小可跑闭环（已验证）

```bash
$ ./run.sh asm asm/test/smoke.asm
✅ 已生成 asm/test/smoke.hex

$ cat asm/test/smoke.hex
24080005     # addi $t0, $zero, 5
24090007     # addi $t1, $zero, 7
01095020     # add  $t2, $t0, $t1
2402000a     # li   $v0, 10
0000000c     # syscall
```

在 Logisim 里：双击 IM 的 ROM → `Contents → Load Image` → 选 `smoke.hex` → 开时钟。

---

## License

学习用途。工具本身版权归各自作者（Logisim-hust / Carl Burch / Logisim-ITA / MARS）。
