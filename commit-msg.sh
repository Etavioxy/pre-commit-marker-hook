#!/bin/bash

# 如果存在标记文件，检查提交消息
if [ -f .git/hooks/.marker_flag ]; then
    commit_msg=$(head -n1 "$1")
    
    if [[ ! "$commit_msg" =~ ^[[:space:]]*\* ]]; then
        echo "ERROR: Files with marker found! Commit message must start with '*'"
        echo "Current: $commit_msg"
        rm -f .git/hooks/.marker_flag
        exit 1
    fi
    
    rm -f .git/hooks/.marker_flag
fi

exit 0
