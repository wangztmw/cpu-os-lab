# tools — 工具链（只用华科版 + 必备汇编器）

| 文件 | 说明 | 大小 |
|---|---|---|
| `Logisim-hust.jar` | **华科改良版 Logisim 2.15.0.2**（意大利版 Logisim-ITA 的华科再分支），课程 `.circ` 与头歌 Educoder 评测都认它 | 4.1 MB |
| `Mars.jar` | **MARS 4.5.1**（MIPS 汇编器 + 运行时模拟器），课程工作流必备：写 `.asm` → 导机器码 `.txt`/`.hex` → 塞进 Logisim ROM | 4.0 MB |
| `../run.sh` | 统一启动器（自动探测 Java），见下 | — |

> 没有引入任何其它 Logisim 分支（evolution / 2.7 原版等）。
> 原因：课程 `.circ` 和头歌评测只认 hust 版，换分支会出现"电路看着一样、评测不过"的玄学问题。

## 下载来源（唯一可信）

```bash
# Logisim-hust 2.15.0.2
https://github.com/colinaaa/homebrew-hust/releases/download/v2.15.0.2/Logisim-hust.jar

# MARS 4.5.1（官方 GitHub 仓库，Missouri State University 作者维护）
https://github.com/dpetersanderson/MARS/releases/download/v.4.5.1/Mars4_5.jar
```

**Logisim 校验依据**：jar 内 `com/cburch/logisim/gui/start/AboutCredits.class` 含字符串
`HUST Tiger`，且含 `www.logisim.altervista.org` → 确认是 ITA 分支的华科魔改版，2020-02-21 构建。

**MARS 校验依据**：`META-INF/MANIFEST.MF` 的 `Main-Class: Mars`。

## 启动方式

```bash
./run.sh                                  # 打开 Logisim-hust
./run.sh circuits/01_logic/decoder.circ   # 用 Logisim 直接开某个电路
./run.sh mars                             # 打开 MARS GUI
./run.sh mars asm/test/sort.asm           # 用 MARS 打开某个汇编文件
./run.sh asm  asm/test/sort.asm           # ★ 无界面汇编：出 sort.hex
./run.sh help
```

`./run.sh asm` 内部调的是 MARS 的批处理模式：

```
java -jar Mars.jar nc a ae1 dump .text HexText out.hex in.asm
                   │  │  │   │     │        │       │
                   │  │  │   │     │        │       └ 源文件
                   │  │  │   │     │        └ 输出文件
                   │  │  │   │     └ 段名 .text
                   │  │  │   └ 导出格式 HexText（每行 8 位 hex，Logisim ROM 直接吃）
                   │  │  └ 汇编后若出错则打印错误并退出非 0
                   │  └ 汇编
                   └ 不弹 GUI
```

**注意**：`.text` 段起始地址是 `0x00400000`（MARS 默认），但 Logisim 里的 IM 起点是 `0x00000000`
（或课程约定的 `0x3000`）。**导出的 hex 只含指令本身，不含地址**，所以只要保证
"ROM 第 0 行 = 程序第一条指令"，地址就对得上。若程序里有 `la`/`j label` 这类依赖绝对地址
的伪指令，要么把 Logisim 的 IM 基址设成 `0x00400000`，要么在 MARS 里设
`Settings → Memory Configuration` 把 text 段改到 `0x00000000`。

## 一条完整的最小闭环（已验证）

```bash
$ ./run.sh asm asm/test/smoke.asm
✅ 已生成 asm/test/smoke.hex
   行数与字数: 5 行 / 5 条
$ cat asm/test/smoke.hex
24080005        # addi $t0, $zero, 5
24090007        # addi $t1, $zero, 7
01095020        # add  $t2, $t0, $t1
2402000a        # li   $v0, 10
0000000c        # syscall
```

然后在 Logisim 里：双击 IM 的 ROM → `Contents → Load Image` → 选 `smoke.hex` → 开时钟。

## Java 运行时

本机**无需额外安装**：PyCharm CE 自带完整的 JetBrains Runtime 21，
`run.sh` 已自动探测并优先使用：

```
/Applications/PyCharm CE.app/Contents/jbr/Contents/Home/bin/java   # JBR 21.0.5
```

已实测：Logisim-hust 和 MARS 4.5.1（2014 年的老 jar）在 JBR 21 上**都能正常启动**，
MARS 的批处理汇编也正常。

若以后 PyCharm 被卸载，任选其一补装：
1. 官网 pkg（最省事）：https://adoptium.net/temurin/releases/?os=mac&arch=aarch64&version=21
2. 免 sudo 解压版：
   ```bash
   curl -L "https://api.adoptium.net/v3/binary/latest/21/ga/mac/aarch64/jdk/hotspot/normal/eclipse" -o /tmp/jdk21.tar.gz
   tar -xzf /tmp/jdk21.tar.gz -C tools/
   export JAVA_HOME="$PWD/tools/$(ls -d tools/jdk-* | head -1 | xargs basename)"
   ```

## 已知无害提示

启动时终端可能打印：
```
Although an Internet connection should be available, the system couldn't connect to the URL requested
```
这是 Logisim 想联网拉在线帮助失败，**不影响任何功能**（`run.sh` 已用 `2>/dev/null` 屏蔽）。

## 好看化设置（hust 版内即可做到，不需要换分支）

`File → Preferences`：
- 勾 **Anti-aliasing**（抗锯齿，线条立刻变干净）
- 字体调到 14 以上
- `Window → Toolbar Location` 选 `Hidden`，画布更大

绘图约定（后面所有电路统一遵守）：
- 数据总线：粗线 + 蓝色
- 控制信号：细线 + 绿色
- 时钟：红色
- 子电路一律封装成方块，顶层只放方块
