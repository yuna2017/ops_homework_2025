#!/bin/bash
# HPL运行脚本
# 使用方法: ./run_hpl.sh [矩阵大小] [进程数] [分块大小]

# 默认参数
N=${1:-2000}          # 矩阵大小，默认2000
NP=${2:-1}            # 进程数，默认1
NB=${3:-128}          # 分块大小，默认128

# HPL可执行文件路径（根据实际编译结果修改）
HPL_BIN="./bin/Linux_x86_64/xhpl"

# 检查可执行文件是否存在
if [ ! -f "$HPL_BIN" ]; then
    echo "错误: 找不到HPL可执行文件 $HPL_BIN"
    echo "请先编译HPL: make arch=Linux_x86_64"
    exit 1
fi

# 生成HPL.dat配置文件
cat > HPL.dat << EOF
HPLinpack benchmark input file
Innovative Computing Laboratory, University of Tennessee
HPL.out      output file name (if any)
6            device out (6=stdout,7=stderr,file)
1            # of problems sizes (N)
${N}         Ns
1            # of NBs
${NB}        NBs
0            PMAP process mapping (0=Row-,1=Column-major)
1            # of process grids (P x Q)
1            Ps
1            Qs
16.0         threshold
1            # of panel fact
0 1 2        PFACTs (0=left, 1=Crout, 2=Right)
1            # of recursive stopping criterium
4 2          NBMINs (>= 1)
1            # of panels in recursion
2            NDIVs
1            # of recursive panel fact.
0 1 2        RFACTs (0=left, 1=Crout, 2=Right)
1            # of broadcast
0            BCASTs (0=1rg,1=1rM,2=2rg,3=2rM,4=Lng,5=LnM)
1            # of lookahead depth
0            DEPTHs (>=0)
2            SWAP (0=bin-exch,1=long,2=mix)
64           swapping threshold
0            L1 in (0=transposed,1=no-transposed) form
0            U  in (0=transposed,1=no-transposed) form
1            Equilibration (0=no,1=yes)
8            memory alignment in double (> 0)
EOF

echo "=========================================="
echo "HPL运行配置:"
echo "  矩阵大小 N = $N"
echo "  进程数   = $NP"
echo "  分块大小 NB = $NB"
echo "=========================================="
echo ""

# 运行HPL
if [ $NP -eq 1 ]; then
    echo "单进程运行..."
    $HPL_BIN
else
    echo "多进程运行 (mpirun -np $NP)..."
    mpirun -np $NP $HPL_BIN
fi

# 保存结果
if [ -f "HPL.out" ]; then
    echo ""
    echo "结果已保存到 HPL.out"
fi

