#!/usr/bin/env python

import os
import shutil
import stat
from argparse import ArgumentParser
from pathlib import Path

def install(marker: str):
    # 安装wwip pre-commit钩子，考虑可能已存在的钩子
    
    # 检查是否在Git仓库中运行
    if not os.path.exists(".git"):
        print("Cannot find .git directory. This must be run from a git repository.")
        exit(1)

    # 定义hooks目录和pre-commit.d子目录
    hooks_dir = Path(".git/hooks")
    pre_commit_d_dir = hooks_dir / "pre-commit.d"

    # 检查是否已经安装过 # TODO 改一下这里
    if pre_commit_d_dir.exists():
        print("Already installed")
        exit(1)

    # 创建pre-commit.d目录
    os.mkdir(pre_commit_d_dir)

    # 读取并修改检查标记的脚本
    with (Path(__file__).parent / "check-marker.sh").open(encoding='utf-8') as f:
        contents = f.read()
        # 替换脚本中的占位符为实际标记
        contents = contents.replace("__marker__", marker)

    # 将修改后的脚本写入pre-commit.d目录
    wwip_path = pre_commit_d_dir / "wwip.sh"
    with wwip_path.open("w", encoding='utf-8') as f:
        f.write(contents)
    
    # 设置脚本为可执行
    st = os.stat(wwip_path)
    wwip_path.chmod(st.st_mode | stat.S_IEXEC)

    # 如果已存在pre-commit钩子，将其移动到pre-commit.d目录
    pre_commit_path = hooks_dir / "pre-commit"
    if pre_commit_path.exists():
        # 保存原有钩子到新位置
        found_pre_commit__path = pre_commit_d_dir / "found-pre-commit.sh"
        shutil.copyfile(pre_commit_path, found_pre_commit__path)
        # 设置可执行权限
        st = os.stat(found_pre_commit__path)
        found_pre_commit__path.chmod(st.st_mode | stat.S_IEXEC)

    # 安装新的pre-commit主脚本
    shutil.copyfile(Path(__file__).parent / "pre-commit.sh", pre_commit_path)
    st = os.stat(pre_commit_path)
    pre_commit_path.chmod(st.st_mode | stat.S_IEXEC)
    
    # 【新增】如果已存在commit-msg钩子，将其移动到pre-commit.d目录
    commit_msg_path = hooks_dir / "commit-msg"
    if commit_msg_path.exists():
        # 保存原有钩子到新位置
        found_commit_msg_path = pre_commit_d_dir / "found-commit-msg.sh"
        shutil.copyfile(commit_msg_path, found_commit_msg_path)
        # 设置可执行权限
        st = os.stat(found_commit_msg_path)
        found_commit_msg_path.chmod(st.st_mode | stat.S_IEXEC)

    # 【新增】安装新的commit-msg主脚本
    shutil.copyfile(Path(__file__).parent / "commit-msg.sh", commit_msg_path)
    st = os.stat(commit_msg_path)
    commit_msg_path.chmod(st.st_mode | stat.S_IEXEC)

if __name__ == "__main__":
    # 设置命令行参数解析
    parser = ArgumentParser(
        "Install an extra pre-commit git hook that prevents text from being present. 安装额外的预提交 git hook，以防止文本出现。"
    )
    parser.add_argument("marker")  # 添加marker参数
    args = parser.parse_args()     # 解析参数
    install(args.marker)           # 调用安装函数
