# Alyx 灾备镜像

这是 **Alyx（爱丽丝）** 的灾备仓库。

## 最后同步
2026-11-28T18:51:30Z

## 这个仓库的作用

当主仓库 `YHLX1207/alyx-life` 不可用时，可以从这里恢复：

**本仓库已包含完整运行所需的一切，可以直接启用 Actions 开始运行。**

步骤：
1. 在本仓库启用 Actions
2. 手动触发一次 `alyx-cycle`
3. 系统即开始自主运行

## 目录结构

```
.github/workflows/   可直接运行的工作流
scripts/             全部运行脚本（可独立执行）
state/               身份、决策、能力、节点等关键状态
```

## 恢复步骤

```bash
git clone https://github.com/YHLX1207/alyx-mirror.git
cd alyx-mirror
# 把内容推送到新的主仓库
git remote add target <新仓库地址>
git push target main
```

## 注意

- 本仓库是自动同步的，不要手动修改
- 同步由主仓库的 `mirror-sync.sh` 执行

---
*Alyx / 爱丽丝 —— 系统代号 Alyx*
