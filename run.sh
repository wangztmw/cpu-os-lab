#!/bin/bash
# 华科 CPU 实验室 · 统一启动器
#
# 用法:
#   ./run.sh                          打开 Logisim-hust
#   ./run.sh xxx.circ                 用 Logisim 打开某个电路
#   ./run.sh mars                     打开 MARS（MIPS 汇编器/模拟器 GUI）
#   ./run.sh mars xxx.asm             用 MARS 打开某个汇编文件
#   ./run.sh asm xxx.asm [out.hex]    无界面模式：汇编 → 导出机器码 hex
#                                     （默认输出到 同名.hex，用来导入 Logisim ROM）

set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
LOGISIM="$HERE/tools/Logisim-hust.jar"
MARS="$HERE/tools/Mars.jar"

# ---------- 探测 Java ----------
CANDIDATES=(
  "/Applications/PyCharm CE.app/Contents/jbr/Contents/Home/bin/java"
  "$JAVA_HOME/bin/java"
  "/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home/bin/java"
  "/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home/bin/java"
  "/opt/homebrew/opt/openjdk/bin/java"
  "/usr/bin/java"
)
JAVA_BIN=""
for c in "${CANDIDATES[@]}"; do
  if [ -x "$c" ] && "$c" -version >/dev/null 2>&1; then JAVA_BIN="$c"; break; fi
done
if [ -z "$JAVA_BIN" ]; then
  echo "❌ 没找到可用的 Java 运行时。" >&2
  echo "   装一个: https://adoptium.net/temurin/releases/?os=mac&arch=aarch64&version=21" >&2
  exit 1
fi

die() { echo "❌ $*" >&2; exit 1; }
[ -f "$LOGISIM" ] || die "找不到 $LOGISIM"
[ -f "$MARS" ]    || die "找不到 $MARS"

# ---------- 子命令分派 ----------
CMD="${1:-logisim}"

case "$CMD" in
  mars)
    shift
    exec "$JAVA_BIN" -Xmx2g -Dapple.awt.application.name="MARS" -jar "$MARS" "$@" 2>/dev/null
    ;;

  asm)
    shift
    SRC="$1"
    [ -n "$SRC" ] || die "用法: ./run.sh asm xxx.asm [out.hex]"
    [ -f "$SRC" ] || die "找不到源文件 $SRC"
    OUT="${2:-${SRC%.asm}.hex}"
    # MARS 无界面模式：nc=不弹窗  a=汇编  ae1=报告错误 dump .text 为 HexText
    # 生成的 hex 每行 8 位十六进制，可直接被 Logisim ROM 的 "Load Image" 读入
    "$JAVA_BIN" -jar "$MARS" nc a ae1 dump .text HexText "$OUT" "$SRC" \
      || die "汇编失败，看上面的报错"
    echo "✅ 已生成 $OUT"
    echo "   行数与字数: $(wc -l < "$OUT") 行 / $(grep -c . "$OUT") 条"
    echo "   在 Logisim: 右键 ROM → Load Image → 选这个文件"
    ;;

  logisim)
    shift
    exec "$JAVA_BIN" -Xmx2g -Dapple.awt.application.name="Logisim-hust" -jar "$LOGISIM" "$@" 2>/dev/null
    ;;

  *.circ)
    exec "$JAVA_BIN" -Xmx2g -Dapple.awt.application.name="Logisim-hust" -jar "$LOGISIM" "$CMD" 2>/dev/null
    ;;

  *.asm)
    exec "$JAVA_BIN" -Xmx2g -Dapple.awt.application.name="MARS" -jar "$MARS" "$CMD" 2>/dev/null
    ;;

  -h|--help|help)
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
    ;;

  *)
    die "未知参数: $CMD（用 ./run.sh help 看用法）"
    ;;
esac
