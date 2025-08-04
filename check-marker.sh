#!/bin/bash

# 该脚本改编自
# https://jakemccrary.com/blog/2015/05/31/use-git-pre-commit-hooks-to-stop-unwanted-commits/
# [freewilll/pre-commit-marker-hook: Marker Text pre-commit hook](https://github.com/freewilll/pre-commit-marker-hook)

# 检查HEAD是否存在（即仓库是否有提交）
if git rev-parse --verify HEAD >/dev/null 2>&1
then
    # 如果HEAD存在，设置基准点为HEAD（最近一次提交）
    against=HEAD
else
    # 初始提交：与空树对象比较
    against=$(git hash-object -t tree /dev/null)
fi

# 创建临时文件存储未暂存的修改（用于后续恢复）
patch_filename=$(mktemp -t commit_hook_changes.XXXXXXX)
# 将当前未暂存的修改保存到临时文件
git diff --exit-code --binary --ignore-submodules --no-color > "$patch_filename"
has_unstaged_changes=$?  # 保存命令的退出状态

# 如果检测到未暂存的修改
if [ $has_unstaged_changes -ne 0 ]; then
    # 检查临时文件是否创建成功
    if [ ! -f "$patch_filename" ]; then
        echo "Failed to create a patch file"
        exit 1
    else
        echo "Stashing unstaged changes in $patch_filename."
        # 清除工作区未暂存的修改（暂时恢复干净的工作区）
        git checkout -- .
    fi
fi

# 定义退出函数（用于恢复未暂存的修改）
quit() {
    # 如果之前保存了未暂存修改
    if [ $has_unstaged_changes -ne 0 ]; then
        # 尝试应用之前保存的补丁
        git apply "$patch_filename"
        if [ $? -ne 0 ]; then
            # 如果应用失败，先清除工作区
            git checkout -- .
            # 再次尝试应用（忽略空格变化）
            git apply --whitespace=nowarm --ignore-whitespace "$patch_filename"
        fi
    fi
    
    # 以传入的退出码退出
    exit $1
}

# 将所有输出重定向到stderr（标准错误输出）
exec 1>&2

# 设置要检查的标记
MARKER=__marker__

# 查找暂存区中包含标记的文件
files_with_marker=$(git diff --cached --name-only --diff-filter=ACM $against | xargs -I{} grep -i "$MARKER" -l {} | tr '\n' ' ')

# 如果找到包含标记的文件
if [ "x${files_with_marker}x" != "xx" ]; then
    # 设置终端文本颜色为红色
    tput setaf 1
    echo "File being committed with '$MARKER' in it:"
    # 设置内部字段分隔符为换行符
    IFS=$'\n'
    # 遍历并打印所有包含标记的文件
    for f in $(git diff --cached --name-only --diff-filter=ACM $against | xargs -I{} grep -i "$MARKER" -l {}); do
        echo $f
    done
    # 重置终端文本属性
    tput sgr0

    # 【新增】创建标记文件，供commit-msg钩子检查
    echo "MARKER_FOUND" > .git/hooks/.marker_flag
    # 【修改】不再退出，而是继续到commit-msg检查
    quit 0
fi

# 【新增】如果没有找到标记，清除标记文件
rm -f .git/hooks/.marker_flag

# 正常退出（允许提交）
quit 0
