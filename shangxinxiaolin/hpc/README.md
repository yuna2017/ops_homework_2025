# HPC方向作业 - HPL (High Performance Linpack)

## 项目简介

本项目基于HPL (High Performance Linpack)基准测试程序，用于评估高性能计算系统的浮点运算性能。HPL是TOP500超级计算机排行榜使用的标准基准测试程序。

## 环境要求

- Linux操作系统（推荐Ubuntu 20.04+或CentOS 7+）
- GCC编译器（支持OpenMP）
- MPI实现（OpenMPI或Intel MPI）
- BLAS库（OpenBLAS、Intel MKL或ATLAS）
- LAPACK库

## 环境配置步骤

### 1. 安装基础依赖

#### Ubuntu/Debian系统
```bash
sudo apt-get update
sudo apt-get install -y build-essential gfortran libopenmpi-dev libopenblas-dev liblapack-dev
```

#### CentOS/RHEL系统
```bash
sudo yum install -y gcc gcc-gfortran openmpi-devel openblas-devel lapack-devel
```

### 2. 下载HPL源码

```bash
# 创建项目目录
mkdir -p ~/hpl
cd ~/hpl

# 下载HPL源码（以HPL 2.3为例）
wget http://www.netlib.org/benchmark/hpl/hpl-2.3.tar.gz
tar -xzf hpl-2.3.tar.gz
cd hpl-2.3
```

### 3. 配置编译环境

创建Makefile配置文件（以OpenMPI和OpenBLAS为例）：

```bash
# 复制模板Makefile
cp setup/Make.Linux_PII_CBLAS Make.Linux_x86_64

# 编辑Makefile，修改以下关键参数：
# - ARCH = Linux_x86_64
# - TOPdir = /path/to/hpl-2.3
# - MPdir = /usr/lib/x86_64-linux-gnu/openmpi
# - MPlib = -lmpi
# - LAdir = /usr/lib/x86_64-linux-gnu
# - LAlib = -lopenblas -llapack
```

### 4. 编译HPL

```bash
make arch=Linux_x86_64
```

编译成功后，可执行文件位于：`bin/Linux_x86_64/xhpl`

## 运行测试

### 1. 创建HPL输入文件

创建`HPL.dat`配置文件：

```
HPLinpack benchmark input file
Innovative Computing Laboratory, University of Tennessee
HPL.out      output file name (if any)
6            device out (6=stdout,7=stderr,file)
1            # of problems sizes (N)
1000         Ns
1            # of NBs
128          NBs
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
```

### 2. 单机运行

```bash
# 单进程运行
./bin/Linux_x86_64/xhpl

# 多进程运行（4个进程）
mpirun -np 4 ./bin/Linux_x86_64/xhpl
```

### 3. 集群运行

```bash
# 使用hostfile指定节点
mpirun -np 8 -hostfile hosts.txt ./bin/Linux_x86_64/xhpl
```

### 4. 运行结果示例

```
================================================================================
HPLinpack 2.3  --  High-Performance Linpack benchmark  --   December 2, 2018
Written by A. Petitet and R. Clint Whaley,  Innovative Computing Laboratory.
================================================================================

An explanation of the input/output parameters follows:
T/V    : Wall time / encoded variant.
N      : The order of the coefficient matrix A.
NB     : The partitioning blocking factor.
P      : The number of process rows.
Q      : The number of process columns.
Time   : Time in seconds to solve the linear system.
Gflops : Rate of execution for solving the linear system.

================================================================================
T/V                N    NB     P     Q               Time                 Gflops
--------------------------------------------------------------------------------
WR00C2R2        1000   128     1     1               0.05                13.33
================================================================================
```

## 性能调优参数

### 关键参数说明

- **N**: 矩阵大小，影响计算量和内存需求
- **NB**: 分块大小，影响缓存利用率和通信开销
- **P x Q**: 进程网格，P*Q应等于总进程数
- **BCAST**: 广播算法选择
- **SWAP**: 数据交换策略

### 推荐配置

- **小规模测试**：N=1000-5000, NB=128-256
- **中等规模**：N=5000-20000, NB=256-512
- **大规模测试**：N>20000, NB=512-1024

## 常见问题

### 1. 编译错误：找不到BLAS库
```bash
# 检查BLAS库位置
ldconfig -p | grep blas
# 在Makefile中正确设置LAdir和LAlib路径
```

### 2. MPI运行时错误
```bash
# 检查MPI安装
which mpirun
mpirun --version
```

### 3. 内存不足
减小矩阵大小N或增加系统内存。

## 参考资料

- HPL官方文档：http://www.netlib.org/benchmark/hpl/
- TOP500网站：https://www.top500.org/
- OpenMPI文档：https://www.open-mpi.org/

