# 指令集手册（ISA）

> 这是**软硬件契约**。CPU 按这份文档实现，汇编程序按这份文档写。
> 每次加指令，先改这里，再改电路。

- 目标 ISA：**MIPS32 子集**（24 条），32 位定长指令，大端/小端：**大端（Big-Endian）**，本机先统一用大端，取指时 `mem[PC]` 取最高字节。
- 寄存器：32 个 32 位通用寄存器 `$0..$31`，`$0` 恒为 0（写口硬屏蔽）。
- PC：32 位，复位值 `0x00000000`，每条指令 +4。

---

## 1. 指令格式

### R 型（算术/逻辑/移位）

```
31      26 25   21 20   16 15   11 10    6 5      0
+---------+------+------+------+-------+--------+
| opcode  |  rs  |  rt  |  rd  |shamt  | funct  |
|  000000 |      |      |      |       |        |
+---------+------+------+------+-------+--------+
```

### I 型（立即数/访存/分支）

```
31      26 25   21 20   16 15                          0
+---------+------+------+------------------------------+
| opcode  |  rs  |  rt  |        immediate (16)        |
+---------+------+------+------------------------------+
```

### J 型（跳转）

```
31      26 25                                         0
+---------+--------------------------------------------+
| opcode  |            target (26)                     |
+---------+--------------------------------------------+
          PC+4 的高 4 位 || target || 00
```

---

## 2. 指令表（Phase 2 目标：24 条）

### 算术逻辑（R 型，opcode=0）

| 助记符 | funct | 语义 | 备注 |
|---|---|---|---|
| `add rd,rs,rt` | 0x20 | rd = rs + rt | 溢出忽略（不做陷阱，简化） |
| `addu rd,rs,rt` | 0x21 | rd = rs + rt | 与 add 同实现 |
| `sub rd,rs,rt` | 0x22 | rd = rs - rt | |
| `subu rd,rs,rt` | 0x23 | rd = rs - rt | |
| `and rd,rs,rt` | 0x24 | rd = rs & rt | |
| `or  rd,rs,rt` | 0x25 | rd = rs \| rt | |
| `xor rd,rs,rt` | 0x26 | rd = rs ^ rt | |
| `nor rd,rs,rt` | 0x27 | rd = ~(rs \| rt) | |
| `slt rd,rs,rt` | 0x2a | rd = (rs < rt) ? 1 : 0 | **有符号**比较 |
| `sltu rd,rs,rt` | 0x2b | rd = (rs < rt) ? 1 : 0 | **无符号**比较 |
| `sll rd,rt,shamt` | 0x00 | rd = rt << shamt | |
| `srl rd,rt,shamt` | 0x02 | rd = rt >> shamt | 逻辑右移 |
| `sra rd,rt,shamt` | 0x03 | rd = rt >>> shamt | 算术右移（符号扩展） |

### 立即数（I 型）

| 助记符 | opcode | 语义 | 备注 |
|---|---|---|---|
| `addi rt,rs,imm` | 0x08 | rt = rs + sign_ext(imm) | **符号扩展** |
| `andi rt,rs,imm` | 0x0c | rt = rs & zero_ext(imm) | **零扩展** |
| `ori  rt,rs,imm` | 0x0d | rt = rs \| zero_ext(imm) | **零扩展** |
| `xori rt,rs,imm` | 0x0e | rt = rs ^ zero_ext(imm) | **零扩展** |
| `lui  rt,imm` | 0x0f | rt = imm << 16 | 配合 ori 加载 32 位常数 |

### 访存（I 型）

| 助记符 | opcode | 语义 | 备注 |
|---|---|---|---|
| `lw  rt,offset(rs)` | 0x23 | rt = mem[rs + sign_ext(offset)] | 字对齐，(addr[1:0] 视为 0) |
| `sw  rt,offset(rs)` | 0x2b | mem[rs + sign_ext(offset)] = rt | 字对齐 |

### 分支跳转

| 助记符 | opcode | 语义 | 备注 |
|---|---|---|---|
| `beq rs,rt,label` | 0x04 | if (rs==rt) PC = PC+4 + (sign_ext(imm)<<2) | 相对偏移 |
| `bne rs,rt,label` | 0x05 | if (rs!=rt) PC = PC+4 + (sign_ext(imm)<<2) | 相对偏移 |
| `j   target` | 0x02 | PC = {PC+4[31:28], target, 2'b00} | 绝对 |
| `jal target` | 0x03 | `$31` = PC+4; PC = 同上 | 函数调用 |
| `jr  rs` | 0x00 / funct=0x08 | PC = rs | 函数返回 |

### Phase 5 新增（中断相关）

| 助记符 | 编码 | 语义 |
|---|---|---|
| `mfc0 rt,rd` | opcode=0x10, rs=0 | rt = CP0[rd]（读 SR/Cause/EPC） |
| `mtc0 rt,rd` | opcode=0x10, rs=4 | CP0[rd] = rt |
| `eret` | opcode=0x10, funct=0x18 | PC = EPC，恢复中断使能 |
| `syscall` | opcode=0x00, funct=0x0c | 触发系统调用异常（Phase 6 用） |

---

## 3. 控制信号定义（单周期 CPU）

| 信号 | 位宽 | 作用 |
|---|---|---|
| `RegDst` | 1 | 0: 写 `rt`；1: 写 `rd` |
| `RegWrite` | 1 | 1: 写寄存器堆（`rd==0` 时硬件屏蔽） |
| `ALUSrc` | 1 | 0: ALU B 口取 `rt`；1: 取立即数扩展值 |
| `MemRead` | 1 | DM 读使能 |
| `MemWrite` | 1 | DM 写使能 |
| `MemtoReg` | 1 | 0: 写回 ALU 结果；1: 写回 DM 读数据 |
| `Branch` | 1 | beq |
| `BranchNe` | 1 | bne |
| `Jump` | 1 | j / jal |
| `JumpReg` | 1 | jr（PC 取自 rs） |
| `Link` | 1 | jal（写 `$31`） |
| `ALUSrcA` | 1 | 0: rs；1: shamt（移位指令用） |
| `ALUOp` | 2 | 00=add, 01=sub, 10=按 funct, 11=按 opcode |
| `ExtOp` | 1 | 0: 零扩展; 1: 符号扩展 |
| `Halt` | 1 | 停机（halt 伪指令） |

### ALU 控制码

| 码 | 操作 | 码 | 操作 |
|---|---|---|---|
| 0000 | AND | 0101 | SRL（逻辑右移） |
| 0001 | OR | 0110 | SRA（算术右移） |
| 0010 | XOR | 0111 | SLT（有符号） |
| 0011 | NOR | 1000 | SLTU（无符号） |
| 0100 | ADD | 1001 | SLL |
| — | — | 1111 | SUB（默认 add 用 0100） |

> 具体编码可按自己实现微调，但**一旦定下就写在这里，别在电路里悄悄改**。

---

## 4. 汇编器约定（MARS）

- 汇编：`./run.sh asm asm/test/xxx.asm` → `xxx.hex`（每行 8 位 hex）
- **地址坑**：MARS `.text` 默认基址 `0x00400000`，Logisim IM 基址 `0x00000000`。
  → 解决办法：MARS 里 `Settings → Memory Configuration` 把 `.text` 改到 `0x00000000`，
  或者干脆只用 `beq/bne/j` 这类相对跳转，避免 `la` 产生的绝对地址。
- 停机：MARS 里用 `li $v0,10; syscall`。**在自制 CPU 上这条不成立**，
  要用自定义 `halt` 伪指令 → 汇编成一条 `Halt` 信号可识别的指令（建议 `0xFC000000` 保留编码）。
  → 在 MARS 里用 `.word 0xFC000000` 手工插入。
