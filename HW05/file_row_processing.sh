#!/usr/bin/env bash
# file_row_processing.sh
# 从 rows.txt 读取行号，从 mobydick.txt 中提取对应的行，
# 在屏幕上显示并写入 post_processing_file.txt，同时统计处理的行数。

# 1. 开启错误处理：任一命令返回非零退出码时脚本立即终止
set -euo pipefail

# 2. 定义并使用题目要求的变量
input_text=mobydick.txt
rows_file=rows.txt
output_file=post_processing_file.txt

# 检查输入文件是否存在（不存在则非零退出，脚本立即终止）
if [ ! -f "$input_text" ]; then
    echo "错误：找不到输入文件 $input_text" >&2
    exit 1
fi
if [ ! -f "$rows_file" ]; then
    echo "错误：找不到行号文件 $rows_file" >&2
    exit 1
fi

# 清空（或创建）结果文件，保证脚本重复执行时结果一致
: > "$output_file"

count=0

# 3. 逐行读取 rows.txt 中的行号
while IFS= read -r line_no || [ -n "$line_no" ]; do
    # 去掉空白字符；跳过空行
    line_no=$(printf '%s' "$line_no" | tr -d '[:space:]')
    if [ -z "$line_no" ]; then
        continue
    fi
    # 校验行号必须是正整数，否则报错并以非零退出码终止
    if ! [[ "$line_no" =~ ^[0-9]+$ ]]; then
        echo "错误：非法行号 '$line_no'" >&2
        exit 1
    fi
    # 用 sed 提取第 line_no 行并在屏幕上显示
    echo "Line $line_no:"
    sed -n "${line_no}p" "$input_text"
    # 将提取到的行追加写入结果文件
    sed -n "${line_no}p" "$input_text" >> "$output_file"
    # 统计已处理的行数
    count=$((count + 1))
done < "$rows_file"

# 4. 输出并记录处理行数
echo "----------------------------------------"
echo "Processed $count lines in total."
echo "Results written to $output_file"
