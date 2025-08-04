# Marker Text pre-commit hook

A git pre-commit hook preventing files from being committed that have a marker text in there. If an exiting pre-commit hook is found such as [pre-commit](https://pre-commit.com/#install), it is kept in place and will be run as well.

一个 Git 预提交钩子，用于防止包含标记文本的文件被提交。如果发现已有的预提交钩子（例如 [pre-commit](https://pre-commit.com/#install)），它将被保留并继续运行。

## Usage: ## 使用方法:

In the root of a git repository, run: 在 Git 仓库的根目录下运行以下命令：

```bash
path/to/install.py TODO
```

## Example ## 示例

```
$ echo "TODO" > example
$ git add example
$ git ci -am 'example'
```

output: 输出:

```
File being committed with '' in it:
example
pre-commit.d/.git/hooks/pre-commit.d/wwip.sh returned non-zero: 1, aborting commit
```

```
文件中包含“wwix”，无法提交：example
pre-commit.d/.git/hooks/pre-commit.d/wwip.sh 返回非零值：1，提交中止
```

