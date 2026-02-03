#!/bin/bash
# HPL性能基准测试脚本
# 测试不同配置下的性能

HPL_BIN="./bin/Linux_x86_64/xhpl"
OUTPUT_FILE="benchmark_results.txt"

# 检查可执行文件
if [ ! -f "$HPL_BIN" ]; then
    echo "错误: 找不到HPL可执行文件"
    exit 1
fi

echo "HPL性能基准测试" > $OUTPUT_FILE
echo "测试时间: $(date)" >> $OUTPUT_FILE
echo "========================================" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# 测试配置
declare -a N_VALUES=(2000 5000)
declare -a NB_VALUES=(64 128 256 512)
declare -a NP_VALUES=(1 4 8)

for N in "${N_VALUES[@]}"; do
    for NB in "${NB_VALUES[@]}"; do
        for NP in "${NP_VALUES[@]}"; do
            echo "测试: N=$N, NB=$NB, NP=$NP"
            echo "----------------------------------------" >> $OUTPUT_FILE
            echo "配置: N=$N, NB=$NB, 进程数=$NP" >> $OUTPUT_FILE
            echo "----------------------------------------" >> $OUTPUT_FILE
            
            # 生成配置文件
            cat > HPL.dat << EOF
HPLinpack benchmark input file
HPL.out
6
1
${N}
1
${NB}
0
1
1
1
16.0
1
0 1 2
1
4 2
1
2
1
0 1 2
1
0
1
0
2
64
0
0
1
8
EOF
            
            # 运行测试并提取Gflops
            if [ $NP -eq 1 ]; then
                $HPL_BIN 2>&1 | tee temp_output.txt
            else
                mpirun -np $NP $HPL_BIN 2>&1 | tee temp_output.txt
            fi
            
            # 提取Gflops值
            GFLOPS=$(grep -E "^WR.*[0-9]+\.[0-9]+.*[0-9]+\.[0-9]+" temp_output.txt | awk '{print $7}')
            
            if [ -n "$GFLOPS" ]; then
                echo "性能: $GFLOPS Gflops" >> $OUTPUT_FILE
                echo "结果: $GFLOPS Gflops"
            else
                echo "性能: 测试失败" >> $OUTPUT_FILE
                echo "结果: 测试失败"
            fi
            echo "" >> $OUTPUT_FILE
            echo ""
            
            # 清理临时文件
            rm -f temp_output.txt
        done
    done
done

echo "测试完成！结果已保存到 $OUTPUT_FILE"

